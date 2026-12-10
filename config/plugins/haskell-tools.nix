{
  pkgs,
  config,
  lib,
  ...
}: let
  inherit (config) k;
  inherit (lib.nixvim) mkRaw;
in {
  plugins.haskell-tools = {
    enable = true;
    hlsPackageFallback = true;
    hlsPackage = pkgs.callPackage ../pkgs/slim-hls.nix {
      inherit (pkgs.haskellPackages) ghc;
    };
    settings = {
      tools.repl.prefer = "cabal";
      hls.default_settings.haskell.plugin = {
        importLens.codeLensOn = false;
        class.codeLensOn = false;
        # Off by default in HLS.
        semanticTokens.globalOn = true;
      };
    };
  };

  my.which-keys."<leader>h".group = "Haskell";
  my.which-keys."<leader>hd".group = "Debug (GHCi)";

  performance.byteCompileLua.excludedPlugins = ["haskell-tools.nvim"];

  my.keymaps.normal = let
    ht = "require('haskell-tools')";
    ghci = cmd:
      mkRaw ''
        function()
          local repl = vim.iter(vim.api.nvim_list_bufs()):find(function(b)
            local name = vim.api.nvim_buf_get_name(b)
            return vim.bo[b].buftype == "terminal" and (name:match("ghci") or name:match("cabal repl"))
          end)
          if not repl or vim.fn.bufwinid(repl) == -1 then ${ht}.repl.toggle(vim.api.nvim_buf_get_name(0)) end
          local saved = vim.fn.getreginfo("z")
          vim.fn.setreg("z", ${cmd})
          ${ht}.repl.paste("z")
          vim.fn.setreg("z", saved)
        end
      '';
    breakAtCursor = ''
      (function()
        local mod = "Main"
        for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
          local m = line:match("^module%s+([%w_.']+)")
          if m then mod = m break end
        end
        local pos = vim.api.nvim_win_get_cursor(0)
        return (":break %s %d %d"):format(mod, pos[1], pos[2] + 1)
      end)()
    '';
  in {
    "<leader>hdb" = k (ghci breakAtCursor) "Breakpoint at cursor";
    "<leader>hds" = k (ghci "':step'") "Step";
    "<leader>hdn" = k (ghci "':steplocal'") "Step within the function";
    "<leader>hdc" = k (ghci "':continue'") "Continue";
    "<leader>hdp" = k (ghci "':print ' .. vim.fn.expand('<cword>')") "Print value under cursor";
    "<leader>hdx" = k (ghci "':delete *'") "Delete all breakpoints";
    "<leader>hda" = k (ghci "':abandon'") "Abandon evaluation";
    "<leader>hs" = k (mkRaw "function() require('lz.n').trigger_load('telescope.nvim'); ${ht}.hoogle.hoogle_signature() end") "Search signature";
    "<leader>he" = k (mkRaw "function() ${ht}.lsp.buf_eval_all() end") "Eval snippets";
    "<leader>hr" = k (mkRaw "function() ${ht}.repl.toggle(vim.api.nvim_buf_get_name(0)) end") "Toggle repl";
  };
}
