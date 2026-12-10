{
  config,
  lib,
  ...
}: let
  inherit (config) k kns;
  inherit (lib.nixvim) mkRaw;
in {
  imports = [
    ./lib/keymaps.nix

    ./neovide.nix
    ./theme.nix
    ./performance.nix

    ./plugins/quickfix
    ./plugins/trivial

    ./plugins/oil.nix
    ./plugins/mini.nix
    ./plugins/flash.nix
    ./plugins/spider.nix
    ./plugins/cutlass.nix
    ./plugins/rainbow.nix
    ./plugins/which-key.nix
    ./plugins/colorizer.nix
    ./plugins/gitsigns.nix
    ./plugins/colorful-winsep.nix
    ./plugins/telescope.nix
    ./plugins/nvim-tree.nix
    ./plugins/treesitter.nix
    ./plugins/haskell-tools.nix
    ./plugins/vimVisualMulti.nix

    ./plugins/ide/lsp.nix
    ./plugins/ide/linting.nix
    ./plugins/ide/formatting.nix
    ./plugins/ide/autocomplete.nix
  ];

  enablePrintInit = false;

  withRuby = false;
  withNodeJs = false;
  withPerl = false;
  withPython3 = false;

  opts = {
    # Indents.
    tabstop = 2;
    shiftwidth = 2;
    softtabstop = 2;
    expandtab = true;
    breakindent = true; # Indent when wrapping

    # Wrapping.
    linebreak = true;

    # Center it all.
    scrolloff = 999;
    sidescrolloff = 999;

    synmaxcol = 300;

    # Delay on switching to normal mode.
    ttimeoutlen = 0;

    # g in substitute implicit
    gdefault = true;

    updatetime = 250;

    # Relative numberline on the left.
    number = true;
    relativenumber = true;

    # Color current line number.
    cursorline = true;
    cursorlineopt = "number";

    # Smartcase search and ripgrep.
    smartcase = true;
    ignorecase = true;
    grepprg = "rg --vimgrep";

    foldenable = false;

    winborder = "single";

    # Puts error messages on the number line.
    signcolumn = "number";

    # Show some whitespace.
    list = true;
    listchars = "tab:▸ ,trail:·,nbsp:␣";

    # (https://neovim.io/doc/user/options.html#'laststatus')
    laststatus = 3;
    # Diagnostics, file, git branch and diff (gitsigns), position.
    statusline = let
      diff = hl: key: sign: "%#${hl}#%{exists('b:gitsigns_status_dict') && get(b:gitsigns_status_dict, '${key}', 0) ? '${sign}' .. b:gitsigns_status_dict.${key} .. ' ' : ''}";
    in
      lib.concatStrings [
        "%{% luaeval('(next(vim.diagnostic.count(0)) and vim.diagnostic.status() .. '' '') or ''''') %}"
        "%t "
        "%#GruvboxGreen#%{get(b:, 'gitsigns_head', '')} "
        (diff "GruvboxGreen" "added" "+")
        (diff "GruvboxOrange" "changed" "~")
        (diff "GruvboxRed" "removed" "-")
        "%*%=%P"
      ];
  };

  globals = {
    mapleader = " ";
    maplocalleader = ",";
    python_recommended_style = 0; # Otherwise python sets itself to indent 4
  };

  extraConfigLua = "vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)";

  # Neovim 0.12's new message and cmdline UI.
  extraConfigLuaPre = ''
    require('vim._core.ui2').enable()
  '';

  my.keymaps = {
    terminal = {
      "<Esc>" = k "<C-\\><C-n>" "Escape terminal mode";

      # Splits, escapes out of terminal mode.
      "<S-M-h>" = k "<C-\\><C-n><cmd>wincmd h<CR>" "Move to the split on the left side";
      "<S-M-l>" = k "<C-\\><C-n><cmd>wincmd l<CR>" "Move to the split on the right side";
      "<S-M-k>" = k "<C-\\><C-n><cmd>wincmd k<CR>" "Move to the split above";
      "<S-M-j>" = k "<C-\\><C-n><cmd>wincmd j<CR>" "Move to the split below";
    };
    normal = {
      "<S-l>" = k "<C-6>" "Previous buffer";

      # Splits
      "<S-M-h>" = k "<cmd>wincmd h<CR>" "Move to the split on the left side";
      "<S-M-l>" = k "<cmd>wincmd l<CR>" "Move to the split on the right side";
      "<S-M-k>" = k "<cmd>wincmd k<CR>" "Move to the split above";
      "<S-M-j>" = k "<cmd>wincmd j<CR>" "Move to the split below";

      # Tabs
      "<leader>1" = k "1gt" "Go to tab 1";
      "<leader>2" = k "2gt" "Go to tab 2";
      "<leader>3" = k "3gt" "Go to tab 3";
      "<leader>4" = k "4gt" "Go to tab 4";
      "<leader>5" = k "5gt" "Go to tab 5";
      "<leader>6" = k "6gt" "Go to tab 6";
      "<leader>7" = k "7gt" "Go to tab 7";
      "<leader>8" = k "8gt" "Go to tab 8";
      "<leader>9" = k "9gt" "Go to tab 9";

      # Center
      "G" = k "Gzz" "Center bottom";
      "gg" = k "ggzz" "Center top";
      "n" = k "nzz" "Next search result and center";
      "N" = k "Nzz" "Previous search result and center";
      "*" = k "*zz" "Search word under cursor and center";
      "#" = k "#zz" "Search word under cursor (reverse) and center";
      "g*" = k "g*zz" "Search partial word under cursor and center";
      "g#" = k "g#zz" "Search partial word under cursor (reverse) and center";

      # Rebind increment to not conflict with tmux
      "<C-s>" = k "<C-a>" "Increment number under cursor";

      # Paste
      "<leader>yy" = k "^y$" "Copy line without newline and whitespace";
      "<c-v>" = k ''"+p'' "Raw paste";

      # Misc
      ";" = kns ":" "Command mode with or without shift";

      "<Esc>" = k (mkRaw "function() vim.fn.setreg('/', {}) end") "Clear search";
      "<leader>q" = k (mkRaw "vim.cmd.only") "Quit other windows";
    };
    visual = {
      # Keep selection when indenting.
      ">" = k ">gv" "Keep selection when indenting";
      "<" = k "<gv" "Keep selection when indenting";

      # Misc
      "v" = k "<Esc>^vg_" "Select line without newline and whitespace";
      "L" = kns ":norm yss" "Surround each line";
      "." = k ":normal .<CR>" "Dot commands over visual blocks";
      "<Leader>S" = k '':!awk '{ print length(), $0 | "sort -n | cut -d\\  -f2-" }'<CR><CR>'' "[S]ort lines by length";
    };

    insertAndCommand = {
      "<C-V>" = k "<C-r>+" "Proper paste";
    };
  };

  autoCmd = [
    {
      event = "BufEnter";
      desc = "cd to the git root of the current file";
      callback = mkRaw ''
        function(ev)
          local root = vim.bo[ev.buf].buftype == "" and vim.fs.root(ev.buf, ".git")
          if root and vim.fs.dirname(root) ~= vim.fs.normalize("~/nixos/resources/haskell") then
            vim.fn.chdir(root)
          end
        end
      '';
    }
    {
      event = "User";
      pattern = "GitSignsUpdate";
      command = "redrawstatus";
      desc = "Show gitsigns' branch and diff in the statusline";
    }
    {
      event = ["FileType"];
      pattern = ["*"];
      command = "setlocal formatoptions-=c formatoptions-=r formatoptions-=o";
      desc = "Dont insert comments on newline";
    }
  ];
}
