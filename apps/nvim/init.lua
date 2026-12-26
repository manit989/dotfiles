-- relative numbering
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.relativenumber = true

-- keybinds
vim.keymap.set("n", "<leader>r", vim.diagnostic.open_float)
vim.keymap.set("n", "<leader>a", ":NvimTreeToggle<CR>")
vim.keymap.set("n", "<leader>s", ":NvimTreeFocus<CR>")

-- Enable system clipboard sync (optional, makes standard y/p use system clipboard)
vim.opt.clipboard = "unnamedplus"

-- Send deletions and changes to the black hole register so they don't overwrite the clipboard
vim.keymap.set({ "n", "v" }, "d", '"_d', { noremap = true, desc = "Delete without yanking" })
vim.keymap.set("n", "dd", '"_dd', { noremap = true, desc = "Delete line without yanking" })
vim.keymap.set({ "n", "v" }, "D", '"_D', { noremap = true, desc = "Delete to EOL without yanking" })
vim.keymap.set({ "n", "v" }, "c", '"_c', { noremap = true, desc = "Change without yanking" })
vim.keymap.set("n", "cc", '"_cc', { noremap = true, desc = "Change line without yanking" })
vim.keymap.set({ "n", "v" }, "C", '"_C', { noremap = true, desc = "Change to EOL without yanking" })
vim.keymap.set({ "n", "v" }, "x", '"_x', { noremap = true, desc = "Delete char without yanking" })

-- Optional: Prevent pasting over selected text in visual mode from overwriting the clipboard
vim.keymap.set("x", "p", '"_dP', { noremap = true, desc = "Paste over selection without yanking" })

if vim.g.neovide then
  vim.g.neovide_opacity = 1.0          -- Keep text, cursor, and UI 100% opaque
  vim.g.neovide_normal_opacity = 0.85   -- Make only the background translucent

  -- Normal and Visual mode
  vim.keymap.set({'n', 'v'}, '<C-S-v>', '"+p', { desc = 'Paste from system clipboard' })
  -- Insert and Command mode
  vim.keymap.set({'i', 'c'}, '<C-S-v>', '<C-r>+', { desc = 'Paste from system clipboard' })
  -- Terminal mode
  vim.keymap.set('t', '<C-S-v>', [[<C-\><C-n>"+pa]], { desc = 'Paste in terminal' })
end

-- colorscheme
vim.cmd [[colorscheme moonfly]]
vim.opt.termguicolors = false

-- telescope
require('telescope').setup{
  defaults = {
    mappings = {
      i = {
        ["<C-h>"] = "which_key"
      }
    }
  },
  pickers = {},
  extensions = {}
}
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>pp', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })

-- harpoon
local mark = require("harpoon.mark")
local ui = require("harpoon.ui")

vim.keymap.set("n", "<leader>l", function() mark.add_file() end)
vim.keymap.set("n", "<leader>,", function() ui.toggle_quick_menu() end)
vim.keymap.set("n", "<leader>;", function() ui.nav_next() end)
vim.keymap.set("n", "<leader>'", function() ui.nav_prev() end)


-- indentation fix
vim.opt.expandtab = true
vim.opt.shiftwidth = 2 
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.clipboard = "unnamedplus"

-- lualine
require('lualine').setup()

-- nvim tree
require("nvim-tree").setup()

-- toogle term
require("toggleterm").setup({
  direction = "horizontal",
  size = 15,
  open_mapping = [[<C-`>]]
})


-- autoclose
require("autoclose").setup({})

-- prettier 
require("conform").setup({
  formatters_by_ft = {
    javascript = { "prettier" },
    typescript = { "prettier" },
    javascriptreact = { "prettier" },
    typescriptreact = { "prettier" },
    css = { "prettier" },
    html = { "prettier" },
    json = { "prettier" },
  },
      
  format_on_save = {
    timeout_ms = 500,
    lsp_format = "fallback",
  },
})

-- iron
local iron = require("iron.core")
local view = require("iron.view")
local common = require("iron.fts.common")

iron.setup {
  config = {
    scratch_repl = true,
    repl_definition = {
      sh = { command = {"zsh"} },
      python = {
        command = { "ipython" },
        format = common.bracketed_paste_python,
        block_dividers = { "# %%", "#%%" },
        env = {PYTHON_BASIC_REPL = "1"}
      }
    },
    repl_filetype = function(bufnr, ft) return ft end,
    dap_integration = true,
    repl_open_cmd = view.bottom(40),
  },
  keymaps = {
    toggle_repl = "<space>rr",
    restart_repl = "<space>rR",
    send_motion = "<space>sc",
    visual_send = "<space>sc",
    send_file = "<space>sf",
    send_line = "<space>sl",
    send_paragraph = "<space>sp",
    send_until_cursor = "<space>su",
    send_mark = "<space>sm",
    send_code_block = "<space>sb",
    send_code_block_and_move = "<space>sn",
    mark_motion = "<space>mc",
    mark_visual = "<space>mc",
    remove_mark = "<space>md",
    cr = "<space>s<cr>",
    interrupt = "<space>s<space>",
    exit = "<space>sq",
    clear = "<space>cl",
  },
  highlight = { italic = true },
  ignore_blank_lines = true,
}

vim.keymap.set('n', '<space>rf', '<cmd>IronFocus<cr>')
vim.keymap.set('n', '<space>rh', '<cmd>IronHide<cr>')

-- orgmode
require('orgmode').setup({})
require('org-bullets').setup()

-- flutter-tools
require("flutter-tools").setup {}

-- mason
require("mason").setup()

-- Native LSP environments
vim.lsp.enable('clangd')
vim.lsp.config.clangd = {
	init_options = { fallbackFlags = { "-std=c++23" } },
}
vim.lsp.enable('nixd')
vim.lsp.enable('pyright')
vim.lsp.enable('texlab')
vim.lsp.enable('ts_ls')
vim.lsp.enable('gopls')


-- blink.cmp setup
require('blink.cmp').setup({
  keymap = {
    preset = 'default',
    ['<Tab>'] = {
      function(cmp)
        if vim.bo.filetype == 'org' and require('orgmode').action('org_table_next_field') then
          return true
        end
      end,
      'select_next', 'snippet_forward', 'fallback'
    },
    ['<S-Tab>'] = {
      function(cmp)
        if vim.bo.filetype == 'org' and require('orgmode').action('org_table_previous_field') then
          return true
        end
      end,
      'select_prev', 'snippet_backward', 'fallback'
    },
    ['<CR>'] = { 'accept', 'fallback' },
  },
  appearance = {
    use_nvim_cmp_as_default = true,
    nerd_font_variant = 'mono'
  },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
    providers = {
      snippets = {
        opts = {
          search_paths = { vim.fn.stdpath('config') .. '/snippets' }
        }
      }
    },
  },
})
