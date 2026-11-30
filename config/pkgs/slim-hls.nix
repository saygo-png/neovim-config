# A small, dynamically linked haskell-language-server, repackaged from the
# cached nixpkgs build without recompiling it.
#
# The nixpkgs build keeps GHC, docs and static and profiling libraries alive
# through references to whole library outputs. This copies just the shared
# libraries HLS loads and cuts those references. GHC's own libraries are left
# out: the launcher script loads them from the GHC on PATH.
{
  lib,
  runCommand,
  stdenv,
  patchelf,
  removeReferencesTo,
  haskell-language-server,
  # The GHC that haskell-language-server is built with.
  ghc,
}:
runCommand "haskell-language-server-slim-${haskell-language-server.version}" {
  nativeBuildInputs = [patchelf removeReferencesTo];

  # Fails the build if a nixpkgs change lets the bulk back in: Haskell library
  # and doc outputs all lead to GHC.
  disallowedRequisites = [ghc];
} ''
  src=$(dirname "$(readlink -f ${lib.getExe' haskell-language-server "haskell-language-server-wrapper"})")
  exe=$(basename "$src"/.haskell-language-server-*-unwrapped)
  mkdir -p $out/bin $out/lib
  cp "$src/$exe" "$src/haskell-language-server" $out/bin/

  # The real wrapper needs GHC's libraries before it has located a GHC, so its
  # name points at the launcher script too.
  ln -s haskell-language-server $out/bin/haskell-language-server-wrapper

  # Copy every Haskell library the executable loads, except GHC's.
  "$(< ${stdenv.cc}/nix-support/dynamic-linker)" --list "$src/$exe" \
    | awk '$3 ~ "/lib/ghc-" && index($3, "${ghc}/") != 1 { print $3 }' \
    | xargs cp -t $out/lib
  chmod -R u+w $out

  # Search the copies first, and keep only the non-Haskell directories.
  for file in "$out/bin/$exe" $out/lib/*; do
    rpath=$(patchelf --print-rpath "$file" | tr : '\n' | sed '\|/lib/ghc-|d' | paste -sd:)
    patchelf --set-rpath "$out/lib:$rpath" "$file"
  done

  substituteInPlace $out/bin/haskell-language-server --replace-fail "$src" $out/bin

  # Blank the remaining mentions of Haskell packages and docs.
  find $out -type f | while read -r file; do
    for ref in $(grep -aoE "$NIX_STORE/[a-z0-9]{32}-[A-Za-z0-9+._?=-]+" "$file" | sort -u); do
      if [[ $ref != "$out" ]] && [[ -d $ref/lib/ghc-${ghc.version} || $ref == *-doc ]]; then
        remove-references-to -t "$ref" "$file"
      fi
    done
  done

  # Check that it starts, with all its libraries, next to a matching GHC.
  HOME=$TMPDIR PATH=${ghc}/bin:$PATH $out/bin/haskell-language-server-wrapper --version
''
