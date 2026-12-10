{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (config) k toLazyKeys;
  inherit (lib.nixvim) mkRaw;
in {
  # Use conform-nvim for gq where the filetype has a formatter, else gq wraps text.
  opts.formatexpr = let
    fts = builtins.attrNames (removeAttrs config.plugins.conform-nvim.settings.formatters_by_ft ["*"]);
    hasFormatter = "{ ${lib.concatMapStringsSep ", " (ft: "${ft} = true") fts} }";
  in ''luaeval("(${hasFormatter})[vim.bo.filetype] and require('lz.n').trigger_load('conform.nvim') and require('conform').formatexpr() or 1")'';

  performance.byteCompileLua.excludedPlugins = ["conform.nvim"];

  my.which-keys = {
    "<leader>c".icon = " ";
    "<leader>n".group = "Nix";
    "<leader>nt".icon = " ";
    "<leader>nn".icon = " ";
  };

  plugins = {
    conform-nvim = {
      enable = true;
      autoInstall = {
        enable = true;
        overrides = {
          treefmt = null; # I want treefmt provided by devshells
          fourmolu = null;
        };
      };

      lazyLoad.settings = {
        keys = toLazyKeys {
          "<leader>c" = k (mkRaw "function() require('conform').format({ timeout_ms = 5000}) end") "[c]onform";
          "<leader>nt" = k (mkRaw "function() require('conform').format({ timeout_ms = 5000, formatters = { 'my-treefmt' } }) end") "[t]reefmt";
          "<leader>nn" = k (mkRaw "function() require('conform').format({ timeout_ms = 20000, formatters = { 'flakeformat' } }) end") "[n]ix fmt";
        };
      };

      settings = {
        default_format_opts.lsp_format = "never";
        formatters_by_ft = {
          "*" = ["squeeze_blanks" "trim_whitespace" "trim_newlines"];
          json = ["jq"];
          sh = ["shfmt"];
          lua = ["stylua"];
          python = ["yapf"];
          css = ["biome"];
          nix = ["alejandra"];
          html = ["biome"];
          scss = ["biome"];
          jsonc = ["biome"];
          cabal = ["my-cabal-gild"];
          haskell = ["fourmolu"];
          graphql = ["biome"];
          markdown = ["biome"];
          javascript = ["biome"];
          typescript = ["biome"];
          javascriptreact = ["biome"];
          typescriptreact = ["biome"];
        };
        formatters = {
          shfmt.args = lib.mkOptionDefault ["-i" "2"];
          squeeze_blanks.command = pkgs.lib.getExe' pkgs.coreutils "cat";
          my-treefmt = {
            command = "treefmt";
            args = ["$FILENAME"];
            stdin = false;
          };
          my-cabal-gild = {
            command = "cabal-gild";
            args = ["--stdin=$FILENAME"];
            stdin = true;
          };
          flakeformat = {
            command = "nix";
            args = ["fmt" "$FILENAME"];
            stdin = false;
          };
        };
      };
    };
  };

  extraPackages = [
    pkgs.cabal-gild
  ];

  userCommands.Conform = {
    command.__raw = "function() require('lz.n').trigger_load('conform.nvim'); require('conform').format({ timeout_ms = 5000 }) end";
    desc = "Format using Conform with a 5s timeout";
  };
}
