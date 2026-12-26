{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;

    # Maps all your vim-plug definitions directly to Nix packages
    plugins = with pkgs.vimPlugins; [
      mason-nvim
      nvim-lspconfig
      blink-cmp
      
      # Generates a bulletproof pre-compiled Treesitter syntax parser environment
      (nvim-treesitter.withPlugins (p: with p; [ lua javascript python go cpp javascript typescript html css rust]))
      
      plenary-nvim
      dressing-nvim
      flutter-tools-nvim
      lualine-nvim
      nvim-tree-lua
      nvim-web-devicons
      timerly
      toggleterm-nvim
      telescope-nvim
      harpoon
      tokyonight-nvim
      catppuccin-nvim
      moonlight-nvim
      rose-pine
      vim-moonfly-colors
      autoclose-nvim
      toggleterm-nvim
      iron-nvim
      conform-nvim
      orgmode
      vim-table-mode
      render-markdown-nvim
      rustaceanvim

      (pkgs.vimUtils.buildVimPlugin {
        name = "org-bullets.nvim";
        src = pkgs.fetchFromGitHub {
          owner = "nvim-orgmode";
          repo = "org-bullets.nvim";
          rev = "main";
          hash = "sha256-Tgeqr/Zd1hJXXaln4XWGS5aZqypnpfNxgO/+pQVk7jg";
        };
      })

      vim-table-mode
      nvim-web-devicons
    ];

    # Under-the-hood systems required by your tools and language architectures
    extraPackages = with pkgs; [
      gcc            # Global fallback engine for parsers
      ripgrep        # Fast content grepping for Telescope
      fd             # Fast file paths finder for Telescope
      unzip          # Package extractor
      wget           # Data retriever
      wl-clipboard   # Syncs internal registers directly with your Niri clipboard
      
      # Explicit binaries for your declared LSPs
      clang-tools    # For clangd
      pyright        # For python
      texlab         # For LaTeX environments
      typescript
      vtsls
    ];

    # Seamlessly pulls in your localized init.lua configuration
    initLua = builtins.readFile ./init.lua;
  };

  # Deploys your snippet templates straight into your runtime configuration environment
  xdg.configFile."nvim/snippets/cpp.json".source = ./snippets/cpp.json;
}
