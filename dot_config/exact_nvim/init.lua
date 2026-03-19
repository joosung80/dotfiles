-- 기본 옵션 설정
vim.opt.number = true          -- 줄 번호 표시
vim.opt.tabstop = 4            -- 탭 너비 4
vim.opt.shiftwidth = 4         -- 들여쓰기 4
vim.opt.expandtab = true       -- 탭을 스페이스로 변환
vim.opt.smartindent = true     -- 스마트 들여쓰기
vim.opt.wrap = false           -- 긴 줄 자동 줄바꿈 off
vim.opt.swapfile = false       -- 스왑 파일 off
vim.opt.backup = false         -- 백업 off
vim.opt.hlsearch = false       -- 검색 하이라이트 off
vim.opt.incsearch = true       -- 검색 즉시 표시
vim.opt.termguicolors = true   -- 터미널 색상 지원
vim.opt.scrolloff = 8          -- 스크롤 여백
vim.opt.signcolumn = "yes"     -- 사인 컬럼 항상 표시
vim.opt.updatetime = 50        -- 업데이트 시간 짧게

-- 리더 키 설정 (스페이스바)
vim.g.mapleader = " "

-- 기본 키맵 (예: <leader>pv로 파일 탐색기 열기)
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

-- lazy.nvim 부트스트랩
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- lua/plugins/ 디렉토리의 플러그인 스펙 자동 로드
  { import = "plugins" },

  -- Treesitter: 구문 강조
  {
    "nvim-treesitter/nvim-treesitter",
    version = false,
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("nvim-treesitter.config").setup({
        ensure_installed = {
          "python", "javascript", "typescript", "tsx", "lua", "vim", "vimdoc", "query",
          "go", "rust", "c", "cpp", "java", "html", "css", "json", "yaml", "markdown",
          "bash", "dockerfile", "gitignore",
        },
        sync_install = false,
        auto_install = false,
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- LSP & Mason
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup({
        ui = {
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗"
          }
        }
      })
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
  },
  { "neovim/nvim-lspconfig" },

  -- 자동 완성 강화
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "rafamadriz/friendly-snippets",
      "onsails/lspkind.nvim",  -- 아이콘 UI
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      require("luasnip.loaders.from_vscode").lazy_load()
      cmp.setup({
        snippet = {
          expand = function(args) luasnip.lsp_expand(args.body) end,
        },
        sources = {
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "path" },
          { name = "buffer" },
        },
        formatting = {
          format = require("lspkind").cmp_format({
            mode = "symbol_text",
            maxwidth = 50,
            ellipsis_char = "...",
          }),
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump()
            else fallback() end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then luasnip.jump(-1)
            else fallback() end
          end, { "i", "s" }),
        }),
      })
    end,
  },

  -- Telescope
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- Nvim-tree
  { "nvim-tree/nvim-tree.lua" },

  -- Toggleterm
  {
    'akinsho/toggleterm.nvim',
    version = "*",
    config = function()
      require("toggleterm").setup({
        size = function(term)
          if term.direction == "horizontal" then return 15 end
          if term.direction == "vertical" then return vim.o.columns * 0.4 end
        end,
        open_mapping = nil,
        hide_numbers = true,
        shade_terminals = true,
        start_in_insert = true,
        insert_mappings = true,
        terminal_mappings = true,
        persist_size = true,
        direction = 'float',
        close_on_exit = true,
        shell = vim.o.shell,
        autochdir = true,
        float_opts = {
          border = 'curved',
          winblend = 10,
          width = 120,
          height = 35,
          row = 5,
          col = math.floor((vim.o.columns - 120) / 2),
          highlights = { border = "Normal", background = "Normal" },
        },
      })
      function _G.set_terminal_keymaps()
        local opts = { buffer = 0 }
        vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], opts)
        vim.keymap.set('t', '<C-h>', [[<Cmd>wincmd h<CR>]], opts)
        vim.keymap.set('t', '<C-l>', [[<Cmd>wincmd l<CR>]], opts)
      end
      vim.cmd('autocmd! TermOpen term://* lua set_terminal_keymaps()')
      vim.keymap.set({ 'n', 't' }, '<leader>T', function()
        require("toggleterm").toggle(1, nil, nil, 'float')
      end, { desc = "Toggle Floating Terminal", noremap = true, silent = true })
      vim.keymap.set({ 'n', 't' }, '<leader>H', function()
        require("toggleterm").toggle(1, nil, nil, 'horizontal')
      end, { desc = "Toggle Horizontal Terminal", noremap = true, silent = true })
    end,
  },

  -- Outline Sidebar
  {
    "stevearc/aerial.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-lspconfig" },
    config = function()
      require("aerial").setup({
        backends = { "lsp", "treesitter", "markdown" },
        layout = { placement = "edge", min_width = 30, max_width = { 40, 0.3 } },
        show_guides = true,
        filter_kind = false,
        highlight_on_hover = true,
        autojump = true,
      })
    end,
    keys = { { "<leader>o", "<cmd>AerialToggle!<CR>", desc = "Toggle Outline Sidebar" } },
  },

  -- Git Blame
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup({
        current_line_blame = true,
        current_line_blame_opts = { virt_text = true, virt_text_pos = "eol", delay = 300, ignore_whitespace = true },
        current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
          vim.keymap.set("n", "<leader>gb", gs.toggle_current_line_blame, { buffer = bufnr, desc = "Toggle Git Blame" })
        end,
      })
    end,
    event = { "BufReadPre", "BufNewFile" },
  },
})

-- Mason + LSP 설정
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "pyright", "ts_ls" },
  automatic_installation = true,
})

-- LSP 키맵
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf, noremap = true, silent = true }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
  end,
})

-- Telescope LSP 검색
vim.keymap.set("n", "<leader>fs", ":Telescope lsp_document_symbols<CR>", { desc = "Document Symbols" })
vim.keymap.set("n", "<leader>fw", ":Telescope lsp_workspace_symbols<CR>", { desc = "Workspace Symbols" })

-- JSX/TSX filetype
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*.jsx", "*.tsx" },
  callback = function()
    vim.bo.filetype = vim.fn.expand("%:e") == "tsx" and "typescriptreact" or "javascriptreact"
  end,
})

-- Telescope 키맵
local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files)
vim.keymap.set("n", "<leader>fg", builtin.live_grep)

-- Nvim-tree
require("nvim-tree").setup({
  update_focused_file = { enable = true, update_cwd = true },
})
vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>")