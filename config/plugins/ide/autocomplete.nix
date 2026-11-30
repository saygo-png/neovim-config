{lib, ...}: let
  inherit (lib) mapAttrs;
  inherit (lib.nixvim) mkRaw listToUnkeyedAttrs;
in {
  # Needed for blink to access friendly-snippets
  performance.combinePlugins.standalonePlugins = ["friendly-snippets"];

  plugins = {
    friendly-snippets.enable = true;

    blink-cmp = {
      enable = true;
      lazyLoad.settings.event = ["InsertEnter" "CmdlineEnter"];
      settings = {
        cmdline.keymap.preset = "inherit";
        sources.default = ["lsp" "snippets" "path" "buffer"];
        keymap =
          {
            preset = "super-tab";
            "<Tab>" = listToUnkeyedAttrs [
              (mkRaw ''
                function(cmp)
                  if cmp.snippet_active() then return cmp.accept() end
                  if cmp.is_menu_visible() then return cmp.select_and_accept() end
                  -- A literal tab after whitespace, only in the buffer: in the
                  -- command line it is never wanted.
                  if vim.api.nvim_get_mode().mode ~= "c" then
                    local col = vim.api.nvim_win_get_cursor(0)[2]
                    if col == 0 or vim.api.nvim_get_current_line():sub(col, col):match("%s") then return end
                  end
                  return cmp.show()
                end
              '')
              "fallback"
            ];
          }
          // mapAttrs (_: v: [v] ++ ["fallback"]) {
            "<C-j>" = "select_next";
            "<C-k>" = "select_prev";
            "<CR>" = "accept";
          };
        completion = {
          documentation.auto_show = true;
          menu = {
            auto_show = false;
            border = "none";
          };
        };
      };
    };
  };
}
