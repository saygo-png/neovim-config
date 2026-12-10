{
  config,
  lib,
  ...
}: let
  settings = {
    user_default_options.names = false;
    buftypes = ["*" "!prompt" "!popup"];

    filetypes = [
      "*"
      "!css"
      "!scss"
      "!less"
      "!sass"
      "!stylus"
      "!typst"
    ];
  };
in {
  plugins = {
    colorizer = {
      enable = true;
      inherit settings;
      lazyLoad.settings.keys = config.toLazyKeys {
        "<leader>C" = config.k (lib.nixvim.mkRaw ''
          function()
            vim.g.colorizer_on = not vim.g.colorizer_on
            local c = require("colorizer")
            if vim.g.colorizer_on then
              c.setup(${lib.nixvim.toLuaObject settings})
              for _, b in ipairs(vim.api.nvim_list_bufs()) do
                if vim.api.nvim_buf_is_loaded(b) then
                  vim.api.nvim_buf_call(b, function()
                    vim.api.nvim_exec_autocmds("FileType", { group = "ColorizerSetup", buffer = b, modeline = false })
                  end)
                end
              end
            else
              for _, b in ipairs(vim.api.nvim_list_bufs()) do
                if c.is_buffer_attached(b) then c.detach_from_buffer(b) end
              end
              vim.api.nvim_create_augroup("ColorizerSetup", { clear = true })
            end
            vim.notify("Colorizer " .. (vim.g.colorizer_on and "on" or "off"))
          end
        '') "Toggle [C]olorizer";
      };
    };
  };
}
