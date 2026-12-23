{
  pkgs,
  inputs,
  ...
}: {
  extraPackages = let
    inherit (inputs.nlint.lib.packagesFor pkgs) nlint;
  in [
    pkgs.deadnix # Nix linter
    pkgs.shellcheck
    nlint
  ];

  plugins = {
    lint = {
      enable = true;
      lazyLoad.settings.event = "DeferredUIEnter";
      customLinters = {
        nlint = {
          cmd = "nlint";
          args = ["--json"];
          stdin = false;
          ignore_exitcode = true;
          parser.__raw = builtins.readFile "${inputs.nlint}/editors/nvim-lint.lua";
        };
      };
      lintersByFt = {
        bash = ["shellcheck"];
        sh = ["shellcheck"];
        nix = ["nix" "nlint" "deadnix"];
      };
    };
  };
}
