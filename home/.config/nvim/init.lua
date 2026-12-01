local icons = {
  ui = require('icons').get 'ui',
  kind = require('icons').get 'kind',
  diagnostics = require('icons').get 'diagnostics',
  git = require('icons').get 'git',
  misc = require('icons').get 'misc',
  dap = require('icons').get 'dap',
  listchars = require('icons').get 'listchars',
}

local colors = require('colors').palette()

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

vim.scriptencoding = 'utf-8'

vim.opt.exrc = true

vim.o.winborder = 'rounded'

-- Editor behavior
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.confirm = true
vim.opt.timeout = true
vim.opt.timeoutlen = 500
vim.opt.updatetime = 250
vim.opt.undofile = true
vim.opt.backup = false
vim.opt.backupskip = { '/tmp/*', '/private/tmp/*' }
vim.opt.clipboard = 'unnamedplus'

-- Over SSH there's no local clipboard tool, so send yanks to the host terminal with OSC 52.
-- Paste comes from Neovim's own register: an OSC 52 read would make Ghostty ask permission
-- (or wait for a timeout) on every `p`. Paste from the Mac with Cmd+V.
if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
  local osc52 = require 'vim.ui.clipboard.osc52'
  local function paste()
    return { vim.fn.split(vim.fn.getreg '', '\n'), vim.fn.getregtype '' }
  end
  vim.g.clipboard = {
    name = 'OSC 52',
    copy = { ['+'] = osc52.copy '+', ['*'] = osc52.copy '*' },
    paste = { ['+'] = paste, ['*'] = paste },
  }
end
vim.opt.shell = 'bash'

-- Display
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.cursorcolumn = true
vim.opt.signcolumn = 'yes'
vim.opt.colorcolumn = '80'
vim.opt.title = true
vim.opt.showcmd = true
vim.opt.cmdheight = 1
vim.opt.laststatus = 2
vim.opt.termguicolors = true
vim.opt.background = 'dark'
vim.opt.winblend = 10
vim.opt.pumblend = 10

-- Search
vim.opt.hlsearch = false
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.inccommand = 'split'

-- Indentation
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.breakindent = true
vim.opt.expandtab = true
vim.opt.smarttab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2

-- Wrapping and scrolling
vim.opt.wrap = false
vim.opt.scrolloff = 15
vim.opt.foldenable = false

-- Splits
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Encoding
vim.opt.encoding = 'utf-8'
vim.opt.fileencoding = 'utf-8'

-- Completion and wildcards
vim.opt.wildmenu = true
vim.opt.wildoptions = 'pum'
vim.opt.path:append { '**' }
vim.opt.wildignore:append { '*/node_modules/*', '*/.git/*' }

-- Editing
vim.opt.backspace = { 'start', 'eol', 'indent' }
vim.opt.formatoptions:append { 'r' }

-- List characters
vim.opt.list = true
vim.opt.listchars = {
  tab = icons.listchars.Tab,
  trail = icons.listchars.Trail,
  nbsp = icons.listchars.Nbsp,
  space = icons.listchars.Space,
  extends = icons.listchars.Extends,
  precedes = icons.listchars.Precedes,
  eol = icons.listchars.Eol,
}

vim.opt.maxmempattern = 10000

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- Avoid bug in markdown-oxide
vim.lsp.config('markdown_oxide', {
  on_init = function(client)
    client.server_capabilities.semanticTokensProvider = nil
  end,
  root_dir = function(bufnr, on_dir)
    local ok, uri = pcall(vim.uri_from_bufnr, bufnr)
    if ok and not vim.startswith(uri, 'file://') then
      on_dir(nil) -- refuse to attach
      return
    end
    local root = vim.fs.root(bufnr, { '.git', 'mkdocs.yml', 'docs' })
    on_dir(root or vim.uv.cwd())
  end,
})

require('lazy').setup({
  -----------------------------------------------------------------------------
  -- Simple plugins (no config)
  -----------------------------------------------------------------------------
  -- Language support
  -- TODO: Is this actually needed or does ts_ls + code actions work? Maybe this is only useful for imports organizing?
  -- 'jose-elias-alvarez/typescript.nvim',

  -- Editing
  'tpope/vim-repeat',
  'tpope/vim-unimpaired',
  'tpope/vim-surround',
  'tpope/vim-sleuth',
  'unblevable/quick-scope',
  'christoomey/vim-tmux-navigator',

  -- Telescope extensions
  'nvim-telescope/telescope-fzf-native.nvim',
  'nvim-telescope/telescope-ui-select.nvim',
  'nvim-telescope/telescope-file-browser.nvim',
  'debugloop/telescope-undo.nvim',
  'benfowler/telescope-luasnip.nvim',

  -- Treesitter extensions
  'nvim-treesitter/nvim-treesitter-context',

  -- UI
  'norcalli/nvim-colorizer.lua',

  -----------------------------------------------------------------------------
  -- Language support
  -----------------------------------------------------------------------------
  {
    'towolf/vim-helm',
    lazy = false,
  },
  {
    'qvalentin/helm-ls.nvim',
    ft = 'helm',
    opts = {
      conceal_templates = {
        enabled = false, -- enable the replacement of templates with virtual text of their current values
      },
      indent_hints = {
        enabled = true, -- enable hints for indent and nindent functions
      },
    },
  },

  {
    'windwp/nvim-ts-autotag',
    opts = {},
  },

  {
    'rmagatti/alternate-toggler',
    keys = {
      {
        '<leader><space>',
        function()
          require('alternate-toggler').toggleAlternate()
        end,
        desc = 'Toggle boolean-like value',
      },
    },
  },

  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    opts = {
      disable_filetype = { 'TelescopePrompt', 'vim' },
    },
  },

  -----------------------------------------------------------------------------
  -- UI
  -----------------------------------------------------------------------------
  {
    'lukas-reineke/indent-blankline.nvim',
    main = 'ibl',
    config = function()
      local highlight = {
        'RainbowRed',
        'RainbowYellow',
        'RainbowBlue',
        'RainbowOrange',
        'RainbowGreen',
        'RainbowViolet',
        'RainbowCyan',
      }

      local hooks = require 'ibl.hooks'
      hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
        local hl = vim.api.nvim_set_hl
        hl(0, 'RainbowRed', { fg = colors.red })
        hl(0, 'RainbowYellow', { fg = colors.yellow })
        hl(0, 'RainbowBlue', { fg = colors.blue })
        hl(0, 'RainbowOrange', { fg = colors.peach })
        hl(0, 'RainbowGreen', { fg = colors.green })
        hl(0, 'RainbowViolet', { fg = colors.mauve })
        hl(0, 'RainbowCyan', { fg = colors.sky })
        hl(0, 'IblIndent', { fg = colors.surface1 })
      end)

      require('ibl').setup {
        indent = { highlight = 'IblIndent', char = '│', tab_char = '│' },
        whitespace = { highlight = { 'Whitespace' }, remove_blankline_trail = false },
        scope = { enabled = false, highlight = highlight },
      }
    end,
  },

  {
    'nvim-lualine/lualine.nvim',
    dependencies = {
      'catppuccin',
    },
    config = function()
      require('lualine').setup {
        options = {
          icons_enabled = true,
          theme = 'catppuccin-nvim',
          section_separators = { left = '', right = '' },
          component_separators = { left = icons.misc.Vbar, right = icons.misc.Vbar },
          disabled_filetypes = { 'packer', 'NvimTree', 'dbui' },
        },
        sections = {
          lualine_a = { 'mode' },
          lualine_b = { { 'branch', icon = icons.git.Branch }, 'diff' },
          lualine_c = {
            {
              'filename',
              file_status = true, -- displays file status (readonly status, modified status)
              path = 1, -- 0 = just filename, 1 = relative path, 2 = absolute path
            },
          },
          lualine_x = {
            {
              'diagnostics',
              sources = { 'nvim_diagnostic' },
              symbols = {
                error = icons.diagnostics.Error .. ' ',
                warn = icons.diagnostics.Warning .. ' ',
                info = icons.diagnostics.Information .. ' ',
                hint = icons.diagnostics.Hint .. ' ',
              },
            },
            'encoding',
            'filetype',
            function()
              if vim.env.HERDR_ENV ~= '1' then
                return ''
              end
              return require('herdr-context').statusline()
            end,
            require 'minuet.lualine',
          },
          lualine_y = { 'progress' },
          lualine_z = { 'location' },
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = {
            {
              'filename',
              file_status = true, -- displays file status (readonly status, modified status)
              path = 1, -- 0 = just filename, 1 = relative path, 2 = absolute path
            },
          },
          lualine_x = { 'location' },
          lualine_y = {},
          lualine_z = {},
        },
        tabline = {
          -- lualine_a = { 'buffers' },
          -- lualine_z = { 'tabs' }
        },
        extensions = {},
      }
    end,
  },

  {
    'hiphish/rainbow-delimiters.nvim',
    config = function()
      vim.g.rainbow_delimiters = {
        strategy = {
          [''] = require('rainbow-delimiters').strategy['global'],
          vim = require('rainbow-delimiters').strategy['local'],
        },
        query = {
          [''] = 'rainbow-delimiters',
          lua = 'rainbow-blocks',
          tsx = 'rainbow-delimiters-react',
        },
        highlight = {
          'RainbowDelimiterRed',
          'RainbowDelimiterYellow',
          'RainbowDelimiterBlue',
          'RainbowDelimiterOrange',
          'RainbowDelimiterGreen',
          'RainbowDelimiterViolet',
          'RainbowDelimiterCyan',
        },
        blacklist = { 'php' },
      }
    end,
  },

  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      delay = 1000,
      icons = {
        mappings = vim.g.have_nerd_font,
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },
      spec = {
        { '<leader>s', group = '[S]earch' },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
      },
    },
  },

  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false },
  },

  {
    'selimacerbas/markdown-preview.nvim',
    dependencies = { 'selimacerbas/live-server.nvim' },
    config = function()
      require('mdkite').setup {
        filetypes = { 'mdx' }, -- preview .mdx buffers as markdown
        -- all optional; sane defaults shown
        instance_mode = 'takeover', -- "takeover" (one tab) or "multi" (tab per instance)
        port = 0, -- 0 = auto (8421 for takeover, OS-assigned for multi)
        open_browser = true,
        debounce_ms = 300,
      }
    end,
  },

  -----------------------------------------------------------------------------
  -- Git
  -----------------------------------------------------------------------------
  {
    'pwntester/octo.nvim',
    cmd = 'Octo',
    opts = {
      -- or "fzf-lua" or "snacks" or "default"
      picker = 'telescope',
      -- bare Octo command opens picker of commands
      enable_builtin = true,
    },
    keys = {
      {
        '<leader>oi',
        '<CMD>Octo issue list<CR>',
        desc = 'List GitHub Issues',
      },
      {
        '<leader>op',
        '<CMD>Octo pr list<CR>',
        desc = 'List GitHub PullRequests',
      },
      {
        '<leader>od',
        '<CMD>Octo discussion list<CR>',
        desc = 'List GitHub Discussions',
      },
      {
        '<leader>on',
        '<CMD>Octo notification list<CR>',
        desc = 'List GitHub Notifications',
      },
      {
        '<leader>os',
        function()
          require('octo.utils').create_base_search_command { include_current_repo = true }
        end,
        desc = 'Search GitHub',
      },
    },
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-telescope/telescope.nvim',
      -- OR "ibhagwan/fzf-lua",
      -- OR "folke/snacks.nvim",
      'nvim-tree/nvim-web-devicons', -- optional if file_panel.icons is a function
    },
  },

  {
    'akinsho/git-conflict.nvim',
    opts = {
      -- default_mappings = false,
      highlights = {
        incoming = 'DiffAdd',
        current = 'DiffText',
      },
    },
    -- config = function()
    --   vim.keymap.set('n', 'co', '<Plug>(git-conflict-ours)', { desc = 'git-conflict choose ours' })
    --   vim.keymap.set('n', 'ct', '<Plug>(git-conflict-theirs)', { desc = 'git-conflict choose theirs' })
    --   vim.keymap.set('n', 'cb', '<Plug>(git-conflict-both)', { desc = 'git-conflict choose both' })
    --   vim.keymap.set('n', 'c0', '<Plug>(git-conflict-none)', { desc = 'git-conflict choose none' })
    --   vim.keymap.set('n', ']x', '<Plug>(git-conflict-next-conflict)', { desc = 'git-conflict next conflict' })
    --   vim.keymap.set('n', ']x', '<Plug>(git-conflict-prev-conflict)', { desc = 'git-conflict previous conflict' })
    -- end,
  },

  {
    'lewis6991/gitsigns.nvim',
    opts = {
      watch_gitdir = { enable = false, follow_files = false },
      signs = {
        add = { text = icons.git.Add },
        change = { text = icons.git.Mod_alt },
        delete = { text = icons.git.Remove },
        changedelete = { text = icons.git.ChangeDelete },
        untracked = { text = icons.git.Untracked },
        topdelete = { text = icons.git.TopDelete },
      },
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gitsigns.nav_hunk 'next'
          end
        end, { desc = 'Jump to next git [c]hange' })

        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gitsigns.nav_hunk 'prev'
          end
        end, { desc = 'Jump to previous git [c]hange' })

        -- Actions
        -- visual mode
        map('v', '<leader>hs', function()
          gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end, { desc = 'git [s]tage hunk' })
        map('v', '<leader>hr', function()
          gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end, { desc = 'git [r]eset hunk' })
        -- normal mode
        map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk' })
        map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk' })
        map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer' })
        map('n', '<leader>hu', gitsigns.stage_hunk, { desc = 'git [u]ndo stage hunk' })
        map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer' })
        map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk' })
        map('n', '<leader>hb', gitsigns.blame_line, { desc = 'git [b]lame line' })
        map('n', '<leader>hB', gitsigns.blame, { desc = 'git [b]lame all' })
        map('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index' })
        map('n', '<leader>hD', function()
          gitsigns.diffthis '@'
        end, { desc = 'git [D]iff against last commit' })
      end,
    },
  },

  -----------------------------------------------------------------------------
  -- Telescope
  -----------------------------------------------------------------------------
  {
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { -- If encountering errors, see telescope-fzf-native README for installation instructions
        'nvim-telescope/telescope-fzf-native.nvim',

        -- `build` is used to run some command when the plugin is installed/updated.
        -- This is only run then, not every time Neovim starts up.
        build = 'make',

        -- `cond` is a condition used to determine whether this plugin should be
        -- installed and loaded.
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },

      -- Useful for getting pretty icons, but requires a Nerd Font.
      {
        'nvim-tree/nvim-web-devicons',
        enabled = vim.g.have_nerd_font,
      },
    },
    config = function()
      local telescope = require 'telescope'

      local actions = require 'telescope.actions'
      local builtin = require 'telescope.builtin'
      local extensions = telescope.extensions
      local fb_actions = extensions.file_browser.actions

      telescope.load_extension 'file_browser'
      telescope.load_extension 'fzf'
      telescope.load_extension 'ui-select'
      telescope.load_extension 'undo'
      telescope.load_extension 'luasnip'

      telescope.setup {
        defaults = {
          mappings = { n = { ['q'] = actions.close } },
          prompt_prefix = ' ' .. icons.ui.Search .. ' ',
          selection_caret = ' ',
          entry_prefix = ' ',
          initial_mode = 'insert',
          selection_strategy = 'reset',
          sorting_strategy = 'ascending',
          layout_strategy = 'horizontal',
          layout_config = {
            horizontal = {
              prompt_position = 'top',
              preview_width = 0.5,
              results_width = 0.5,
            },
            vertical = {
              mirror = false,
            },
            width = 0.87,
            height = 0.85,
            preview_cutoff = 20,
          },
          set_env = { ['COLORTERM'] = 'truecolor' },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown {},
          },
          fzf = {
            fuzzy = true, -- false will only do exact matching
            override_generic_sorter = true, -- override the generic sorter
            override_file_sorter = true, -- override the file sorter
            case_mode = 'smart_case', -- or "ignore_case" or "respect_case" the default case_mode is "smart_case"
          },
          file_browser = {
            hijack_netrw = true,
            mappings = {
              ['i'] = {
                ['<C-w>'] = function()
                  vim.cmd 'normal vbd'
                end,
              },
              ['n'] = {
                -- your custom normal mode mappings
                ['N'] = fb_actions.create,
                ['h'] = fb_actions.goto_parent_dir,
                ['/'] = function()
                  vim.cmd 'startinsert'
                end,
              },
            },
          },
          undo = {},
        },
      }

      vim.keymap.set('n', '<leader>f', function()
        builtin.find_files {
          find_command = { 'rg', '--files', '--hidden', '-g', '!.git' },
          no_ignore = false,
          hidden = true,
        }
      end, { desc = 'Telescope: Find files' })

      vim.keymap.set('n', '<leader>r', function()
        builtin.live_grep()
      end, { desc = 'Telescope: Live grep' })

      vim.keymap.set('n', '<leader>\\', function()
        builtin.buffers {
          sort_lastused = true, --[[ ignore_current_buffer = true ]]
        }
      end, { desc = 'Telescope: Browse buffers' })

      vim.keymap.set('n', '<leader>t', function()
        builtin.help_tags()
      end, { desc = 'Telescope: Browse help tags' })

      vim.keymap.set('n', '<leader>;', function()
        builtin.resume()
      end, { desc = 'Telescope: Resume session' })

      vim.keymap.set('n', '<leader>e', function()
        builtin.diagnostics()
      end, { desc = 'Telescope: Browse file diagnostics' })

      vim.keymap.set('n', '<leader>b', function()
        extensions.file_browser.file_browser {
          respect_gitignore = false,
          hidden = true,
          grouped = true,
          previewer = false,
          initial_mode = 'insert',
        }
      end, { desc = 'Telescope: File browser' })

      vim.keymap.set('n', '<leader>m', function()
        builtin.marks()
      end, { desc = 'Telescope: Browse marks' })

      vim.keymap.set('n', '<leader>hc', function()
        builtin.git_bcommits()
      end, { desc = 'git browse [c]ommits' })

      vim.keymap.set('n', '<leader>/', function()
        builtin.current_buffer_fuzzy_find()
      end, { desc = 'Telescope: Fuzzy search current buffer' })

      vim.keymap.set('n', '<leader>u', '<cmd>Telescope undo<CR>', { desc = 'Telescope: Browse undo history' })

      vim.keymap.set('n', '<leader>k', '<cmd>Telescope keymaps<CR>', { desc = 'Telescope: Browse keymaps' })

      vim.keymap.set('n', '<leader>s', function()
        extensions.luasnip.luasnip()
      end, { desc = 'Telescope: Browse LuaSnip snippets' })
    end,
  },

  -----------------------------------------------------------------------------
  -- LSP
  -----------------------------------------------------------------------------
  {
    'mrcjkb/rustaceanvim',
    version = '^9',
    lazy = false,
    ft = { 'rust' },
    config = function()
      vim.g.rustaceanvim = {
        tools = {
          hover_actions = {
            auto_focus = false,
          },
        },
        server = {
          -- Inlay hints (inferred types, parameter names, chained-iterator types) on by
          -- default in Rust, where so much is inferred. <leader>i toggles them.
          on_attach = function(_, bufnr)
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
          end,
          -- Format on save is done by conform.nvim (its LSP fallback), not here.
          default_settings = {
            ['rust-analyzer'] = {
              check = {
                command = 'clippy',
              },
            },
          },
        },
      }
    end,
  },

  {
    -- Cargo.toml: crate name/version/feature completion, outdated and yanked versions
    -- inline, and code actions to upgrade. Runs as an in-process LSP, so completion
    -- comes through blink's LSP source, hover through gk and actions through ga.
    'saecki/crates.nvim',
    tag = 'stable',
    event = { 'BufRead Cargo.toml' },
    opts = {
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },

  {
    -- clangd's extra protocol: :ClangdAST, :ClangdSymbolInfo, :ClangdTypeHierarchy,
    -- :ClangdMemoryUsage and :ClangdSwitchSourceHeader. Inlay hints are Neovim's own.
    'p00f/clangd_extensions.nvim',
    ft = { 'c', 'cpp' },
    opts = {},
    keys = {
      { '<leader>o', '<Cmd>ClangdSwitchSourceHeader<CR>', ft = { 'c', 'cpp' }, desc = 'Switch source/header' },
    },
  },

  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },

  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      -- Mason must be loaded before its dependents so we need to set it up here.
      -- NOTE: `opts = {}` is the same as calling `require('mason').setup({})`
      { 'mason-org/mason.nvim', opts = {} },
      {
        'mason-org/mason-lspconfig.nvim',
        opts = {
          automatic_enable = { exclude = { 'ts_ls', 'eslint' } },
        },
      },
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      {
        'j-hui/fidget.nvim',
        opts = {
          notification = {
            window = {
              winblend = 10,
              normal_hl = 'NormalFloat',
              border_hl = 'FloatBorder',
            },
          },
        },
      },

      -- Allows extra capabilities provided by blink.cmp
      'saghen/blink.cmp',
    },
    config = function()
      local capabilities = vim.lsp.protocol.make_client_capabilities()

      vim.diagnostic.config {
        virtual_text = {
          spacing = 2,
          prefix = icons.ui.BigCircle,
        },
        update_in_insert = false,
        underline = false,
        severity_sort = true,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
            [vim.diagnostic.severity.WARN] = icons.diagnostics.Warning,
            [vim.diagnostic.severity.INFO] = icons.diagnostics.Information,
            [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
          },
        },
        float = {
          source = 'if_many',
          scope = 'cursor',
          format = function(d)
            return ('%s (%s) [%s]'):format(d.message, d.source, d.code or d.user_data.lsp.code)
          end,
        },
        jump = {
          on_jump = function(diagnostic, bufnr)
            if diagnostic then
              vim.diagnostic.open_float(bufnr, { scope = 'cursor', focus = false })
            end
          end,
        },
      }

      -- Major version of the project's own TypeScript (nearest node_modules/typescript), or nil.
      local function project_typescript_major(bufnr)
        local pkg = vim.fs.find('node_modules/typescript/package.json', {
          path = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)),
          upward = true,
        })[1]
        if not pkg then
          return nil
        end
        local ok, json = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg), '\n'))
        local version = ok and vim.version.parse(json.version or '')
        return version and version.major or nil
      end

      local servers = {
        -- Assembly. Instruction set and assembler come from the project's .asm-lsp.toml,
        -- else ~/.config/asm-lsp/.asm-lsp.toml (ARM64, GNU as).
        asm_lsp = {},
        -- Starts only in projects with an ESLint config (eslint.config.*, .eslintrc*,
        -- or eslintConfig in package.json), using the project's ESLint.
        eslint = {},
        -- TypeScript 6 and older. TypeScript 7+ projects use `tsc` instead (below).
        ts_ls = {
          root_dir = function(bufnr, on_dir)
            if (project_typescript_major(bufnr) or 0) >= 7 then
              return
            end
            local root = vim.fs.root(bufnr, { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' })
            on_dir(root or vim.uv.cwd())
          end,
        },
        bashls = {
          filetypes = { 'sh', 'shell', 'bash', 'zsh', 'fish', 'fsh' },
        },
        cssls = {},
        lua_ls = {
          settings = {
            Lua = {
              diagnostics = {
                -- Get the language server to recognize the `vim` global
                globals = { 'vim' },
              },

              workspace = {
                -- Make the server aware of Neovim runtime files
                library = vim.api.nvim_get_runtime_file('', true),
                checkThirdParty = false,
              },
            },
          },
        },
        ansiblels = {},
        cssmodules_ls = {},
        jsonls = {},
        docker_compose_language_service = {},
        html = {},
        dockerls = {},
        gopls = {
          settings = {
            gopls = {
              -- Plain gofmt, so saving gofmt'd files in existing projects changes
              -- nothing. (gopls v0.23 bundles gofumpt v0.10.0, whose controversial
              -- trailing-comma/closing-paren call rule became opt-in in v0.11.0.)
              gofumpt = false,
              ['ui.completion.usePlaceholders'] = true,
              ['ui.completion.completeFunctionCalls'] = true,
            },
          },
        },
        buf_ls = {},
        yamlls = {
          settings = {
            yaml = {
              schemas = {
                ['https://raw.githubusercontent.com/compose-spec/compose-spec/master/schema/compose-spec.json'] = {
                  'docker-compose*.yml',
                  'docker-compose*.yaml',
                  '*compose.yml',
                  '*compose.yaml',
                },
                kubernetes = {
                  -- Full resource names
                  '**/*-deployment.yaml',
                  '**/*-deployment.yml',
                  '**/*-service.yaml',
                  '**/*-service.yml',
                  '**/*-configmap.yaml',
                  '**/*-configmap.yml',
                  '**/*-secret.yaml',
                  '**/*-secret.yml',
                  '**/*-ingress.yaml',
                  '**/*-ingress.yml',
                  '**/*-pod.yaml',
                  '**/*-pod.yml',
                  '**/*-statefulset.yaml',
                  '**/*-statefulset.yml',
                  '**/*-daemonset.yaml',
                  '**/*-daemonset.yml',
                  '**/*-job.yaml',
                  '**/*-job.yml',
                  '**/*-cronjob.yaml',
                  '**/*-cronjob.yml',
                  '**/*-namespace.yaml',
                  '**/*-namespace.yml',
                  '**/*-persistentvolume.yaml',
                  '**/*-persistentvolume.yml',
                  '**/*-persistentvolumeclaim.yaml',
                  '**/*-persistentvolumeclaim.yml',
                  '**/*-serviceaccount.yaml',
                  '**/*-serviceaccount.yml',
                  '**/*-role.yaml',
                  '**/*-role.yml',
                  '**/*-rolebinding.yaml',
                  '**/*-rolebinding.yml',
                  '**/*-clusterrole.yaml',
                  '**/*-clusterrole.yml',
                  '**/*-clusterrolebinding.yaml',
                  '**/*-clusterrolebinding.yml',
                  '**/*-networkpolicy.yaml',
                  '**/*-networkpolicy.yml',
                  '**/*-hpa.yaml',
                  '**/*-hpa.yml',
                  '**/*-replicaset.yaml',
                  '**/*-replicaset.yml',
                  -- Short resource names
                  '**/*-deploy.yaml',
                  '**/*-deploy.yml',
                  '**/*-svc.yaml',
                  '**/*-svc.yml',
                  '**/*-cm.yaml',
                  '**/*-cm.yml',
                  '**/*-ing.yaml',
                  '**/*-ing.yml',
                  '**/*-sts.yaml',
                  '**/*-sts.yml',
                  '**/*-ds.yaml',
                  '**/*-ds.yml',
                  '**/*-cj.yaml',
                  '**/*-cj.yml',
                  '**/*-ns.yaml',
                  '**/*-ns.yml',
                  '**/*-pv.yaml',
                  '**/*-pv.yml',
                  '**/*-pvc.yaml',
                  '**/*-pvc.yml',
                  '**/*-sa.yaml',
                  '**/*-sa.yml',
                  '**/*-rb.yaml',
                  '**/*-rb.yml',
                  '**/*-crb.yaml',
                  '**/*-crb.yml',
                  '**/*-netpol.yaml',
                  '**/*-netpol.yml',
                  '**/*-rs.yaml',
                  '**/*-rs.yml',
                },
              },
              validate = true,
              completion = true,
              hover = true,
            },
          },
        },
        helm_ls = {
          settings = {
            ['helm-ls'] = {
              yamlls = {
                path = 'yaml-language-server',
              },
            },
          },
        },
        terraformls = {
          filetypes = { 'hcl', 'terraform' },
        },
        tflint = {
          filetypes = { 'hcl', 'terraform' },
        },
        templ = {},
        postgres_lsp = {},
        mdx_analyzer = {
          init_options = {
            typescript = {
              enabled = true,
            },
          },
          before_init = function(_, config)
            local util = require 'lspconfig.util'
            -- The project's TypeScript, unless it has no JS API to load: TypeScript 7+ (the
            -- native compiler) ships no typescript.js or tsserverlibrary.js, and neither does
            -- a half-installed node_modules. Then Mason's (TypeScript 6) is used instead.
            local tsdk = util.get_typescript_server_path(config.root_dir)
            if tsdk == '' or not vim.uv.fs_stat(tsdk .. '/typescript.js') then
              tsdk = vim.fn.stdpath 'data' .. '/mason/packages/typescript-language-server/node_modules/typescript/lib'
            end
            config.init_options.typescript.tsdk = tsdk
          end,
        },
      }

      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua', -- Lua formatter (conform.nvim; uses .stylua.toml)
        -- Debug adapters. Here rather than in mason-nvim-dap's ensure_installed,
        -- which only runs once nvim-dap loads (on its first keymap).
        'codelldb', -- C, C++ and Rust (rustaceanvim finds Mason's codelldb itself)
        'delve', -- Go
      })

      require('mason-tool-installer').setup {
        ensure_installed = ensure_installed,
      }

      -- Configure and enable servers with custom settings
      for server_name, server_config in pairs(servers) do
        server_config.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server_config.capabilities or {})
        vim.lsp.config(server_name, server_config)
        vim.lsp.enable(server_name)
      end

      -- clangd comes from the system (apt / brew:llvm), not Mason: Mason's clangd
      -- has no Linux arm64 build. So it's kept out of `servers`, which Mason installs.
      -- --clang-tidy: run clang-tidy as you type, with the checks from the project's
      -- .clang-tidy, else clangd's own low-noise default set (e.g. bugprone-sizeof-expression).
      vim.lsp.config('clangd', {
        cmd = { 'clangd', '--clang-tidy' },
        capabilities = capabilities,
      })
      vim.lsp.enable 'clangd'

      -- TypeScript 7+ (the native compiler) has no tsserver.js for ts_ls; it has its own
      -- language server, `tsc --lsp`, run from the project's node_modules. Not from Mason,
      -- so also kept out of `servers`. Only started for TypeScript 7+ projects, else
      -- lspconfig's tsc warns in every older project that no `--lsp` binary was found.
      local tsc_root_dir = vim.lsp.config.tsc.root_dir
      vim.lsp.config('tsc', {
        capabilities = capabilities,
        -- lspconfig's cmd looks up the binary its root_dir found in a cache, but that's a
        -- different copy of lsp/tsc.lua from the one read here, so the lookup misses.
        cmd = function(dispatchers, config)
          local bin = vim.fs.joinpath(config.root_dir, 'node_modules/.bin/tsc')
          if vim.fn.executable(bin) ~= 1 then
            bin = 'tsc'
          end
          return vim.lsp.rpc.start({ bin, '--lsp', '--stdio' }, dispatchers)
        end,
        root_dir = function(bufnr, on_dir)
          if (project_typescript_major(bufnr) or 0) >= 7 then
            tsc_root_dir(bufnr, on_dir)
          end
        end,
      })
      vim.lsp.enable 'tsc'

      -- oxlint: the project's own (node_modules/.bin), started only in projects with an
      -- oxlint config or dependency. Not from Mason, so also kept out of `servers`.
      -- Its fixes are applied on save (below).
      local oxlint_root_dir = vim.lsp.config.oxlint.root_dir
      vim.lsp.config('oxlint', {
        capabilities = capabilities,
        -- lspconfig's root_dir passes nil when there's no oxlint project, and a nil root
        -- still starts the server (with a global oxlint), so only pass on a real root.
        root_dir = function(bufnr, on_dir)
          oxlint_root_dir(bufnr, function(root)
            if root then
              on_dir(root)
            end
          end)
        end,
      })
      vim.lsp.enable 'oxlint'

      -- Runs the code actions of `kind` that the buffer's `client_names` server offers
      -- for the whole buffer, waiting for them to finish.
      local function apply_code_actions(bufnr, client_names, kind)
        local client = vim.iter(vim.lsp.get_clients { bufnr = bufnr }):find(function(c)
          return client_names[c.name]
        end)
        if not client then
          return
        end
        local params = {
          textDocument = vim.lsp.util.make_text_document_params(bufnr),
          range = { start = { line = 0, character = 0 }, ['end'] = { line = vim.api.nvim_buf_line_count(bufnr), character = 0 } },
          context = { only = { kind }, diagnostics = {} },
        }
        local res = client:request_sync('textDocument/codeAction', params, 1000, bufnr)
        -- Servers may ignore `only`: ts_ls also returns quickfixes, like adding `: any`.
        local actions = vim.tbl_filter(function(action)
          return action.kind == kind or vim.startswith(action.kind or '', kind .. '.')
        end, res and res.result or {})
        for _, action in ipairs(actions) do
          if not action.edit and not action.command and client:supports_method 'codeAction/resolve' then
            local resolved = client:request_sync('codeAction/resolve', action, 1000, bufnr)
            action = resolved and resolved.result or action
          end
          if action.edit then
            vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
          end
          if action.command then
            local command = type(action.command) == 'table' and action.command or action
            client:request_sync('workspace/executeCommand', command, 1000, bufnr)
          end
        end
      end

      -- On save, before conform formats:
      -- 1. Apply oxlint's fixes (JS/TS projects that use oxlint).
      -- 2. Organize imports: sort them and remove unused ones (gopls also adds missing
      --    ones). Formatting alone only sorts Go imports, and leaves TS/JS imports as they are.
      local organize_imports_clients = { gopls = true, ts_ls = true, tsc = true }
      vim.api.nvim_create_autocmd('BufWritePre', {
        group = vim.api.nvim_create_augroup('OrganizeImports', { clear = true }),
        pattern = { '*.go', '*.ts', '*.tsx', '*.mts', '*.cts', '*.js', '*.jsx', '*.mjs', '*.cjs' },
        callback = function(args)
          apply_code_actions(args.buf, { oxlint = true }, 'source.fixAll.oxc')
          apply_code_actions(args.buf, organize_imports_clients, 'source.organizeImports')
        end,
      })
    end,
  },

  -----------------------------------------------------------------------------
  -- Formatting
  -----------------------------------------------------------------------------
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    -- keys = {
    --   {
    --     '<leader>f',
    --     function()
    --       require('conform').format { async = true, lsp_format = 'fallback' }
    --     end,
    --     mode = '',
    --     desc = '[F]ormat buffer',
    --   },
    -- },
    opts = {
      notify_on_error = false,
      format_on_save = {
        timeout_ms = 500,
        lsp_format = 'fallback',
      },
      formatters_by_ft = {
        lua = { 'stylua' },
        -- Uses the project's .clang-format, or clang-format's default (LLVM) style.
        c = { 'clang-format' },
        cpp = { 'clang-format' },
        -- oxlint's fixes come from its language server, before these run (see OrganizeImports).
        javascript = { 'prettierd', 'prettier', stop_after_first = true },
        javascriptreact = { 'prettierd', 'prettier', stop_after_first = true },
        typescript = { 'prettierd', 'prettier', stop_after_first = true },
        typescriptreact = { 'prettierd', 'prettier', stop_after_first = true },
        json = { 'prettierd', 'prettier', stop_after_first = true },
        jsonc = { 'prettierd', 'prettier', stop_after_first = true },
        css = { 'prettierd', 'prettier', stop_after_first = true },
        scss = { 'prettierd', 'prettier', stop_after_first = true },
      },
    },
  },

  -----------------------------------------------------------------------------
  -- Completion
  -----------------------------------------------------------------------------
  {
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        dependencies = { 'rafamadriz/friendly-snippets' },
        config = function()
          local luasnip = require 'luasnip'
          require('luasnip.loaders.from_vscode').lazy_load()
          require('luasnip.loaders.from_vscode').lazy_load { paths = { vim.fn.stdpath 'config' .. '/snippets' } }

          luasnip.filetype_extend('helm', { 'yaml' })

          local function go_return_types()
            local bufnr = vim.api.nvim_get_current_buf()
            local ok, parser = pcall(vim.treesitter.get_parser, bufnr, 'go')
            if not ok or not parser then
              return nil
            end
            local tree = parser:parse()[1]
            if not tree then
              return nil
            end
            local cursor = vim.api.nvim_win_get_cursor(0)
            local node = vim.treesitter.get_node { bufnr = bufnr, pos = { cursor[1] - 1, cursor[2] } }
            while node and node:type() ~= 'function_declaration' and node:type() ~= 'method_declaration' do
              node = node:parent()
            end
            if not node then
              return nil
            end
            local result = node:field('result')[1]
            if not result then
              return nil
            end
            local types = {}
            if result:type() == 'parameter_list' then
              for i = 0, result:named_child_count() - 1 do
                local p = result:named_child(i)
                local tn = p:field('type')[1]
                if not tn and p:named_child_count() > 0 then
                  tn = p:named_child(p:named_child_count() - 1)
                end
                if tn then
                  table.insert(types, vim.treesitter.get_node_text(tn, bufnr))
                end
              end
            else
              table.insert(types, vim.treesitter.get_node_text(result, bufnr))
            end
            if #types == 0 then
              return nil
            end
            return types
          end

          local function zero_value(t)
            t = vim.trim(t)
            if t == 'string' then
              return '""'
            end
            if t:match '^int' or t:match '^uint' or t:match '^float' or t == 'byte' or t == 'rune' or t == 'complex64' or t == 'complex128' then
              return '0'
            end
            if t == 'bool' then
              return 'false'
            end
            return 'nil'
          end

          local function go_return_values()
            local types = go_return_types()
            if not types or #types == 0 then
              return nil
            end
            if types[#types] ~= 'error' then
              return nil
            end
            local vals = {}
            for idx, t in ipairs(types) do
              t = vim.trim(t)
              if idx == #types and t == 'error' then
                table.insert(vals, 'trace.Wrap(err)')
              elseif t == 'string' then
                table.insert(vals, '""')
              elseif t:match '^int' or t:match '^uint' or t:match '^float' or t == 'byte' or t == 'rune' or t == 'complex64' or t == 'complex128' then
                table.insert(vals, '0')
              elseif t == 'bool' then
                table.insert(vals, 'false')
              else
                table.insert(vals, 'nil')
              end
            end
            return table.concat(vals, ', ')
          end

          local function has_error_return()
            local types = go_return_types()
            return types ~= nil and #types > 0 and types[#types] == 'error'
          end

          local ls = require 'luasnip'
          local s = ls.snippet
          local t = ls.text_node
          local f = ls.function_node
          local d = ls.dynamic_node
          local i = ls.insert_node
          local sn = ls.snippet_node

          ls.add_snippets('go', {
            -- rnerr: if err != nil { return <zeros>, trace.Wrap(err) }
            s({ trig = 'irerr', desc = 'Snippet for if err != nil { return ..., trace.Wrap(err) }' }, {
              f(function()
                local rv = go_return_values()
                if not rv then
                  vim.notify('rnerr: enclosing function has no error return', vim.log.levels.WARN)
                  return ''
                end
                return { 'if err != nil {', '\treturn ' .. rv, '}' }
              end, {}),
            }),
            -- rerr: return <zeros>, trace.Wrap(err)
            s({ trig = 'rerr', desc = 'Snippet for return ..., trace.Wrap(err)' }, {
              f(function()
                local rv = go_return_values()
                if not rv then
                  vim.notify('rerr: enclosing function has no error return', vim.log.levels.WARN)
                  return ''
                end
                return 'return ' .. rv
              end, {}),
            }),
            -- rnval: if err == nil { return <tabbable zeros> }
            s(
              { trig = 'irval', desc = 'Snippet for if err == nil { return ... }' },
              d(1, function()
                local types = go_return_types()
                if not types or #types == 0 or types[#types] ~= 'error' then
                  vim.notify('rnval: enclosing function has no error return', vim.log.levels.WARN)
                  return sn(nil, { t '' })
                end
                local nodes = { t 'if err == nil {', t { '', '\treturn ' } }
                for idx, typ in ipairs(types) do
                  if idx > 1 then
                    table.insert(nodes, t ', ')
                  end
                  table.insert(nodes, i(idx, zero_value(typ)))
                end
                table.insert(nodes, t { '', '}' })
                return sn(nil, nodes)
              end, {})
            ),
            -- rval: return <tabbable zeros>
            s(
              { trig = 'rval', desc = 'Snippet for return ...' },
              d(1, function()
                local types = go_return_types()
                if not types or #types == 0 then
                  return sn(nil, { t 'return' })
                end
                local nodes = { t 'return ' }
                for idx, typ in ipairs(types) do
                  if idx > 1 then
                    table.insert(nodes, t ', ')
                  end
                  table.insert(nodes, i(idx, zero_value(typ)))
                end
                return sn(nil, nodes)
              end, {})
            ),
          })
        end,
        build = (function()
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
      },
      'folke/lazydev.nvim',
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
      keymap = {
        -- preset = 'default',
        ['<Esc>'] = { 'cancel', 'fallback' },
        ['<Down>'] = { 'select_next', 'fallback' },
        ['<Up>'] = { 'select_prev', 'fallback' },
        ['<C-j>'] = { 'scroll_documentation_down', 'fallback' },
        ['<C-k>'] = { 'scroll_documentation_up', 'fallback' },
        ['<Tab>'] = {
          function(cmp)
            -- Accept completion while the menu is open (keeps auto-complete usable
            -- when editing a snippet placeholder); otherwise jump to the next snippet
            -- placeholder, falling back to a normal tab.
            if cmp.is_menu_visible() then
              return cmp.accept()
            end
            if cmp.snippet_active() then
              return cmp.snippet_forward()
            end
          end,
          'fallback',
        },
        ['<S-Tab>'] = {
          function(cmp)
            if cmp.is_menu_visible() then
              return cmp.select_prev()
            end
            if cmp.snippet_active() then
              return cmp.snippet_backward()
            end
          end,
          'fallback',
        },
        ['<C-l>'] = { 'snippet_forward', 'fallback' },
        ['<C-h>'] = { 'snippet_backward', 'fallback' },
      },

      appearance = {
        nerd_font_variant = 'mono',
        kind_icons = {
          Text = icons.kind.Text,
          Method = icons.kind.Method,
          Function = icons.kind.Function,
          Constructor = icons.kind.Constructor,
          Field = icons.kind.Field,
          Variable = icons.kind.Variable,
          Class = icons.kind.Class,
          Interface = icons.kind.Interface,
          Module = icons.kind.Module,
          Property = icons.kind.Property,
          Unit = icons.kind.Unit,
          Value = icons.kind.Value,
          Enum = icons.kind.Enum,
          Keyword = icons.kind.Keyword,
          Snippet = icons.kind.Snippet,
          Color = icons.kind.Color,
          File = icons.kind.File,
          Reference = icons.kind.Reference,
          Folder = icons.kind.Folder,
          EnumMember = icons.kind.EnumMember,
          Constant = icons.kind.Constant,
          Struct = icons.kind.Struct,
          Event = icons.kind.Event,
          Operator = icons.kind.Operator,
          TypeParameter = icons.kind.TypeParameter,
          Copilot = icons.kind.Copilot,
        },
      },

      completion = {
        menu = {
          draw = {
            gap = 2,
            padding = 2,
            columns = {
              { 'kind_icon' },
              { 'label', 'label_description', gap = 1 },
              { 'kind' },
            },
            components = {},
          },
        },
        -- completeopt = 'menu,menuone,noinsert,preview',
        ghost_text = {
          enabled = false,
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 250,
          window = {
            winblend = 10,
            winhighlight = 'Normal:NormalFloat,FloatBorder:FloatBorder',
            scrollbar = false,
          },
        },
      },

      signature = {
        enabled = true,
        trigger = {
          enabled = true,
          show_on_trigger_character = true,
          show_on_keyword = false,
        },
        window = {
          winblend = 10,
          show_documentation = true,
        },
      },

      --       -- sorting = {
      --       --     priority_weight = 2,
      --       --     comparators = {
      --       --         cmp.config.compare.offset,
      --       --         cmp.config.compare.scopes,
      --       --         cmp.config.compare.score,
      --       --         cmp.config.compare.recently_used,
      --       --         cmp.config.compare.locality,
      --       --         cmp.config.compare.kind,
      --       --         cmp.config.compare.sort_text,
      --       --         cmp.config.compare.length,
      --       --         cmp.config.compare.order,
      --       --         cmp.config.compare.exact,
      --       --     },
      --       -- },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
        providers = {
          lsp = {
            score_offset = 10, -- Boost LSP above snippets
            transform_items = function(ctx, items)
              -- Strip types from placeholders: ${1:t TestingT} -> ${1:t}
              local function strip_types(s)
                s = s:gsub('\\}', '\1') -- hide escaped braces, e.g. interface{\}
                s = s:gsub('%${(%d+):(%w+)%s+[^}]*}', '${%1:%2}')
                return (s:gsub('\1', '\\}'))
              end
              for _, item in ipairs(items) do
                if item.insertText then
                  item.insertText = strip_types(item.insertText)
                end
                if item.textEdit and item.textEdit.newText then
                  item.textEdit.newText = strip_types(item.textEdit.newText)
                end
              end
              return items
            end,
          },
          snippets = {
            score_offset = -5, -- Lower priority for snippets
          },
          lazydev = {
            module = 'lazydev.integrations.blink',
            score_offset = 100,
          },
          dadbod = {
            name = 'Dadbod',
            module = 'vim_dadbod_completion.blink',
            score_offset = -20,
          },
        },
        per_filetype = {
          sql = { 'dadbod', 'snippets', 'buffer' },
        },
      },

      snippets = { preset = 'luasnip' },

      fuzzy = {
        implementation = 'prefer_rust',
      },
    },
  },

  -----------------------------------------------------------------------------
  -- Database
  -----------------------------------------------------------------------------
  {
    'kristijanhusak/vim-dadbod-ui',
    dependencies = {
      { 'tpope/vim-dadbod', lazy = true },
      { 'kristijanhusak/vim-dadbod-completion', ft = { 'sql', 'mysql', 'plsql' }, lazy = true },
    },
    cmd = {
      'DBUI',
      'DBUIToggle',
      'DBUIAddConnection',
      'DBUIFindBuffer',
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      local hl = vim.api.nvim_set_hl
      hl(0, 'NotificationInfo', { bg = 'NONE', fg = colors.green })
      hl(0, 'NotificationWarning', { bg = colors.peach, fg = colors.text })
      hl(0, 'NotificationError', { bg = colors.red, fg = colors.text })
    end,
  },

  -----------------------------------------------------------------------------
  -- Colorscheme
  -----------------------------------------------------------------------------
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    priority = 1000, -- Make sure to load this before all the other start plugins.
    config = function()
      require('catppuccin').setup {
        comment_italics = true,
        integrations = {
          indent_blankline = { enabled = true, colored_indent_levels = false },
          mason = true,
          treesitter = true,
          native_lsp = {
            enabled = true,
            virtual_text = {
              errors = { 'italic' },
              hints = { 'italic' },
              warnings = { 'italic' },
              information = { 'italic' },
            },
            underlines = {
              errors = { 'underline' },
              hints = { 'underline' },
              warnings = { 'underline' },
              information = { 'underline' },
            },
          },
          dap = true,
          fidget = true,
          gitsigns = true,
          neotest = true,
          notify = true,
          telescope = true,
          treesitter_context = true,
          which_key = true,
        },
      }

      vim.cmd.colorscheme 'catppuccin'

      vim.api.nvim_set_hl(0, 'Normal', { bg = 'NONE', ctermbg = 'NONE' })

      -- Fix floating window backgrounds to match theme
      vim.api.nvim_create_autocmd('ColorScheme', {
        pattern = '*',
        callback = function()
          local palette = require('catppuccin.palettes').get_palette()
          vim.api.nvim_set_hl(0, 'NormalFloat', { bg = palette.mantle })
          vim.api.nvim_set_hl(0, 'FloatBorder', { bg = palette.mantle, fg = palette.blue })
          vim.api.nvim_set_hl(0, 'SagaNormal', { bg = palette.mantle })
          vim.api.nvim_set_hl(0, 'SagaBorder', { bg = palette.mantle, fg = palette.blue })
          vim.api.nvim_set_hl(0, 'FidgetNormal', { bg = palette.mantle })
          vim.api.nvim_set_hl(0, 'FidgetBorder', { bg = palette.mantle, fg = palette.blue })
          vim.api.nvim_set_hl(0, 'Whitespace', { fg = palette.surface0 })
          vim.api.nvim_set_hl(0, 'NonText', { fg = palette.surface0 })
        end,
      })

      -- Set highlights immediately as well
      local palette = require('catppuccin.palettes').get_palette()
      vim.api.nvim_set_hl(0, 'NormalFloat', { bg = palette.mantle })
      vim.api.nvim_set_hl(0, 'FloatBorder', { bg = palette.mantle, fg = palette.blue })
      vim.api.nvim_set_hl(0, 'SagaNormal', { bg = palette.mantle })
      vim.api.nvim_set_hl(0, 'SagaBorder', { bg = palette.mantle, fg = palette.blue })

      -- Fidget notification window highlights
      vim.api.nvim_set_hl(0, 'FidgetNormal', { bg = palette.mantle })
      vim.api.nvim_set_hl(0, 'FidgetBorder', { bg = palette.mantle, fg = palette.blue })

      -- Make listchars (tabs, trailing spaces, etc.) subtle
      vim.api.nvim_set_hl(0, 'Whitespace', { fg = palette.surface0 })
      vim.api.nvim_set_hl(0, 'NonText', { fg = palette.surface0 })

      -- Bright cursor for insert mode
      vim.api.nvim_set_hl(0, 'iCursor', { fg = palette.base, bg = '#CDD6F4' })
      vim.opt.guicursor:append 'i-ci-ve:ver25-iCursor'
    end,
  },

  -----------------------------------------------------------------------------
  -- Treesitter
  -----------------------------------------------------------------------------
  {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    config = function()
      -- Add nvim-treesitter runtime queries to runtimepath
      local ts_path = vim.fn.stdpath 'data' .. '/lazy/nvim-treesitter'
      vim.opt.runtimepath:prepend(ts_path .. '/runtime') -- TODO: is this needed?

      require('nvim-treesitter').setup {}

      -- Liftoscript (Liftosaur programs) from a local checkout of tree-sitter-liftoscript:
      -- `liftoscript` for program files and `liftoscript_script` for their {~ ~} scripts.
      -- Skipped on machines without the checkout.
      local liftoscript_repo = vim.fn.expand '~/projects/tree-sitter-liftoscript'
      local has_liftoscript = vim.uv.fs_stat(liftoscript_repo) ~= nil
      if has_liftoscript then
        local function register_liftoscript()
          local parsers = require 'nvim-treesitter.parsers'
          parsers.liftoscript = {
            install_info = { path = liftoscript_repo, location = 'liftoscript', queries = 'queries/liftoscript' },
          }
          parsers.liftoscript_script = {
            install_info = { path = liftoscript_repo, location = 'script', queries = 'queries/liftoscript_script' },
          }
        end
        register_liftoscript()
        vim.api.nvim_create_autocmd('User', { pattern = 'TSUpdate', callback = register_liftoscript })
      end

      -- Install parsers
      local ensure_installed = {
        'markdown',
        'markdown_inline',
        'tsx',
        'typescript',
        'javascript',
        'java',
        'kotlin',
        'bash',
        'json',
        'json5',
        'go',
        'gomod',
        'yaml',
        'hcl',
        'terraform',
        'css',
        'html',
        'lua',
        'rust',
        'python',
        'diff',
        'dockerfile',
        'gitcommit',
        'gitattributes',
        'gitignore',
        'git_rebase',
        'http',
        'regex',
        'scss',
        'sql',
        'toml',
        'vim',
        'c',
        'cpp',
        'cmake',
        'asm', -- GNU as / ARM / x86 / RISC-V assembly (.s, .S, .asm)
        'vimdoc',
        'query',
        'templ',
        'vhs',
      }
      if has_liftoscript then
        vim.list_extend(ensure_installed, { 'liftoscript', 'liftoscript_script' })
      end

      -- Install missing parsers after startup
      -- TODO: Is this really necessary? Doesn't it just duplicate ensure_installed?
      vim.api.nvim_create_autocmd('VimEnter', {
        callback = function()
          local parser_dir = vim.fn.stdpath 'data' .. '/site/parser/'
          local to_install = {}
          for _, lang in ipairs(ensure_installed) do
            local parser_file = parser_dir .. lang .. '.so'
            if vim.fn.filereadable(parser_file) == 0 then
              table.insert(to_install, lang)
            end
          end
          if #to_install > 0 then
            vim.cmd('TSInstall ' .. table.concat(to_install, ' '))
          end
        end,
      })

      -- Disable treesitter for helm files (use vim-helm syntax instead)
      -- Register to a non-existent parser so treesitter skips it entirely
      vim.treesitter.language.register('_noop', 'helm')

      -- MDX has no dedicated treesitter parser; use markdown for the outer layer
      vim.treesitter.language.register('markdown', 'mdx')

      -- Enable treesitter-based highlighting
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('TreesitterHighlight', { clear = true }),
        callback = function(args)
          -- Skip special buffers
          local buftype = vim.bo[args.buf].buftype
          if buftype ~= '' then
            return
          end

          -- Skip helm files - use vim syntax instead (handles YAML + Go templates)
          if args.match == 'helm' then
            return
          end

          -- Get the treesitter language for this filetype
          local lang = vim.treesitter.language.get_lang(args.match) or args.match

          -- Only start if parser is available
          if pcall(vim.treesitter.language.inspect, lang) then
            vim.treesitter.start(args.buf, lang)
          end
        end,
      })
    end,
  },

  -----------------------------------------------------------------------------
  -- Debugging (DAP)
  -----------------------------------------------------------------------------
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      'rcarriga/nvim-dap-ui',
      'nvim-neotest/nvim-nio',
      'mason-org/mason.nvim',
      'jay-babu/mason-nvim-dap.nvim',
      'leoluz/nvim-dap-go',
    },
    keys = {
      {
        '<F5>',
        function()
          require('dap').continue()
        end,
        desc = 'Debug: Start/Continue',
      },
      {
        '<F1>',
        function()
          require('dap').step_into()
        end,
        desc = 'Debug: Step into',
      },
      {
        '<F2>',
        function()
          require('dap').step_over()
        end,
        desc = 'Debug: Step over',
      },
      {
        '<F3>',
        function()
          require('dap').step_out()
        end,
        desc = 'Debug: Step out',
      },
      {
        '<C-b>',
        function()
          require('dap').toggle_breakpoint()
        end,
        desc = 'Debug: Toggle breakpoint',
      },
      {
        '<C-c>',
        function()
          require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
        end,
        desc = 'Debug: Set conditional breakpoint',
      },
      -- Toggle to see last session result. Without this, you can't see session output in case of unhandled exception.
      {
        '<F7>',
        function()
          require('dapui').toggle()
        end,
        desc = 'Debug: See last session result',
      },
      {
        '<F9>',
        function()
          require('dap').close()
        end,
        desc = 'Debug: Stop debugging',
      },
      {
        '<C-Delete>',
        function()
          require('dap').clear_breakpoints()
        end,
        desc = 'Debug: Clear breakpoints',
      },
    },
    config = function()
      local dap = require 'dap'
      local dapui = require 'dapui'

      require('mason-nvim-dap').setup {
        -- Makes a best effort to setup the various debuggers with
        -- reasonable debug configurations
        automatic_installation = true,

        ensure_installed = {
          'codelldb',
          'delve',
        },

        -- Default adapter and launch configurations for each installed adapter
        -- (codelldb: C, C++, Rust), except delve: Go is set up by nvim-dap-go below.
        handlers = {
          function(config)
            require('mason-nvim-dap').default_setup(config)
          end,
          delve = function() end,
        },
      }

      dapui.setup {
        icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
        controls = {
          icons = {
            pause = icons.dap.Pause,
            play = icons.dap.Play,
            step_into = icons.dap.StepInto,
            step_over = icons.dap.StepOver,
            step_out = icons.dap.StepOut,
            step_back = icons.dap.StepBack,
            run_last = icons.dap.RunLast,
            terminate = icons.dap.Terminate,
            disconnect = icons.dap.Disconnect,
          },
        },
      }

      vim.api.nvim_set_hl(0, 'DapBreak', { fg = colors.red })
      vim.api.nvim_set_hl(0, 'DapStop', { fg = colors.peach })
      local breakpoint_icons = vim.g.have_nerd_font
          and {
            Breakpoint = icons.dap.Breakpoint,
            BreakpointCondition = icons.dap.BreakpointCondition,
            BreakpointRejected = icons.dap.BreakpointRejected,
            LogPoint = icons.dap.LogPoint,
            Stopped = icons.dap.Stopped,
          }
        or {
          Breakpoint = icons.dap.Breakpoint,
          BreakpointCondition = icons.dap.BreakpointCondition,
          BreakpointRejected = icons.dap.BreakpointRejected,
          LogPoint = icons.dap.LogPoint,
          Stopped = icons.dap.Stopped,
        }

      for type, icon in pairs(breakpoint_icons) do
        local tp = 'Dap' .. type
        local hl = (type == 'Stopped') and 'DapStop' or 'DapBreak'
        vim.fn.sign_define(tp, { text = icon, texthl = hl, numhl = hl })
      end

      dap.listeners.after.event_initialized['dapui_config'] = dapui.open
      dap.listeners.before.event_terminated['dapui_config'] = dapui.close
      dap.listeners.before.event_exited['dapui_config'] = dapui.close

      -- Install golang specific config
      require('dap-go').setup {
        delve = {
          -- On Windows delve must be run attached or it crashes.
          -- See https://github.com/leoluz/nvim-dap-go/blob/main/README.md#configuring
          detached = vim.fn.has 'win32' == 0,
        },
      }
    end,
  },

  -----------------------------------------------------------------------------
  -- AI
  -----------------------------------------------------------------------------
  {
    'milanglacier/minuet-ai.nvim',
    config = function()
      require('minuet').setup {
        provider = 'openai_fim_compatible',
        n_completions = 1,
        context_window = 768,
        context_ratio = 0.75,
        throttle = 800,
        debounce = 300,
        request_timeout = 4,
        before_cursor_filter_length = 8, -- trim up to 3 chars of repeated prefix
        provider_options = {
          openai_fim_compatible = {
            api_key = 'TERM',
            name = 'Ollama',
            end_point = 'http://localhost:11434/v1/completions',
            model = 'qwen2.5-coder:14b',
            stream = true,
            optional = {
              max_tokens = 64,
              top_p = 0.9,
              stop = { '\n\n' },
            },
          },
        },
        virtualtext = {
          show_on_completion_menu = true,
          auto_trigger_ft = {},
          keymap = {
            -- accept whole completion
            accept = '<C-F>',
            -- accept one line
            accept_line = '<C-f>',
            -- accept n lines (prompts for number)
            -- e.g. "A-z 2 CR" will accept 2 lines
            accept_n_lines = '<A-z>',
            -- Cycle to prev completion item, or manually invoke completion
            prev = '<C-,>',
            -- Cycle to next completion item, or manually invoke completion
            next = '<C-.>',
            dismiss = '<A-e>',
          },
        },
        blink = { enable_auto_complete = false },
        cmp = { enable_auto_complete = false },
      }
    end,
  },
  {
    'makyinmars/herdr-context.nvim',
    cond = vim.env.HERDR_ENV == '1',
    lazy = false, -- keeps :checkhealth herdr-context discoverable before the first mapping
    opts = {
      safety = {
        enabled = true,
        confirm_warnings = true,
        submit = false,
        exclude_patterns = { '.env', '.env.*', '*.pem', '*.key' },
        secret_patterns = { -- Lua patterns
          'AKIA[%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d][%u%d]',
          '-----BEGIN .-PRIVATE KEY-----',
          'api[_-]key%s*[:=]%s*%S+',
          'token%s*[:=]%s*%S+',
          'secret%s*[:=]%s*%S+',
          'password%s*[:=]%s*%S+',
          'gh[pousr]_%w+',
          'github_pat_[%w_]+',
          'xox[baprs]%-[%w%-]+',
          '"type"%s*:%s*"service_account"',
          'eyJ[%w_%-]+%.eyJ[%w_%-]+%.[%w_%-]+',
        },
        entropy_enabled = true,
        entropy_threshold = 4.5,
        entropy_min_length = 20,
        entropy_keywords = { 'key', 'secret', 'token', 'password', 'credential' },
      },
    },
    keys = {
      {
        '<leader>ac',
        function()
          require('herdr-context').compose()
        end,
        mode = { 'n', 'v' },
        desc = 'Compose Herdr Context',
      },
      {
        '<leader>ap',
        function()
          require('herdr-context').prompt()
        end,
        mode = { 'n', 'v' },
        desc = 'Prompt Herdr with Code Context',
      },
      {
        '<leader>ay',
        function()
          require('herdr-context').reference()
        end,
        mode = { 'n', 'v' },
        desc = 'Send Reference to Herdr Agent',
      },
      {
        '<leader>aY',
        function()
          require('herdr-context').send()
        end,
        mode = { 'n', 'v' },
        desc = 'Send Context to Herdr Agent',
      },
      {
        '<leader>ad',
        function()
          require('herdr-context').diagnostics()
        end,
        mode = { 'n', 'v' },
        desc = 'Send Diagnostics to Herdr Agent',
      },
      {
        '<leader>at',
        function()
          require('herdr-context').select_target()
        end,
        desc = 'Select Herdr Agent',
      },
      {
        '<leader>aa',
        function()
          require('herdr-context').agents()
        end,
        desc = 'Toggle Herdr Agents',
      },
      {
        '<leader>ar',
        function()
          require('herdr-context').refresh()
        end,
        desc = 'Refresh Herdr Agents',
      },
    },
  },

  {
    'aimdevlee/herdr-nvim-nav',
    dependencies = { 'christoomey/vim-tmux-navigator' }, -- omit if with_tmux = false
    config = function()
      require('herdr-nvim-nav').setup()
    end,
  },
}, {
  rocks = {
    enabled = false,
  },
  ui = {
    icons = {},
  },
})

-- Enable Kubernetes schema for current YAML buffer
vim.keymap.set('n', '<leader>yk', function()
  local clients = vim.lsp.get_clients { bufnr = 0, name = 'yamlls' }

  if #clients == 0 then
    vim.notify('yamlls not attached', vim.log.levels.WARN)
    return
  end

  local client = clients[1]
  local uri = vim.uri_from_bufnr(0)
  local settings = client.config.settings or {}

  settings.yaml = settings.yaml or {}
  settings.yaml.schemas = settings.yaml.schemas or {}
  settings.yaml.schemas.kubernetes = settings.yaml.schemas.kubernetes or {}

  table.insert(settings.yaml.schemas.kubernetes, uri)
  client:notify('workspace/didChangeConfiguration', { settings = settings })
  vim.notify('Kubernetes schema enabled', vim.log.levels.INFO)
end, { desc = 'Enable Kubernetes schema for YAML buffer' })

-- Utility function to close any floating windows when you press escape
-- Source: https://gist.github.com/benfrain/97f2b91087121b2d4ba0dcc4202d252f#file-mappings-lua
local function close_floating()
  for _, win in pairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_config(win).relative == 'win' then
      vim.api.nvim_win_close(win, false)
    end
  end
end

-- Navigation
vim.keymap.set('n', '[[', '_i', { desc = 'Jump to first non-blank character on line' })
vim.keymap.set('n', ']]', '$a', { desc = 'Jump to end of line' })

-- Editing
vim.keymap.set('n', '+', '<C-a>', { desc = 'Increment number under cursor' })
vim.keymap.set('n', '-', '<C-x>', { desc = 'Decrement number under cursor' })
vim.keymap.set('n', 'U', '<C-r>', { desc = 'Redo' })
vim.keymap.set('v', 'y', 'ygv<Esc>', { desc = 'Yank and reposition cursor' })
vim.keymap.set({ 'n', 'x' }, '[p', '<Cmd>exe "put! " . v:register<CR>', { desc = 'Paste on line above' })
vim.keymap.set({ 'n', 'x' }, ']p', '<Cmd>exe "put "  . v:register<CR>', { desc = 'Paste on line below' })

-- Move lines/characters
vim.keymap.set('n', '<S-Up>', '<Cmd>m-2<CR>', { desc = 'Move current line up' })
vim.keymap.set('n', '<S-k>', '<Cmd>m-2<CR>', { desc = 'Move current line up' })
vim.keymap.set('n', '<S-Down>', '<Cmd>m+<CR>', { desc = 'Move current line down' })
vim.keymap.set('n', '<S-j>', '<Cmd>m+<CR>', { desc = 'Move current line down' })
vim.keymap.set('v', '<S-Down>', ":m '>+1<CR>gv=gv", { desc = 'Move selected region down' })
vim.keymap.set('v', '<S-j>', ":m '>+1<CR>gv=gv", { desc = 'Move selected region down' })
vim.keymap.set('v', '<S-Up>', ":m '<-2<CR>gv=gv", { desc = 'Move selected region up' })
vim.keymap.set('v', '<S-k>', ":m '<-2<CR>gv=gv", { desc = 'Move selected region up' })
vim.keymap.set('n', '<S-l>', 'xp', { desc = 'Move character under cursor right' })
vim.keymap.set('n', '<S-h>', 'xhhp', { desc = 'Move character under cursor left' })
vim.keymap.set('v', '<S-l>', 'dpgvlol', { desc = 'Move selected text right' })
vim.keymap.set('v', '<S-h>', 'dhhpgvhoh', { desc = 'Move selected text left' })

-- Selection
vim.keymap.set('n', '<C-a>', 'gg<S-v>G', { desc = 'Select all in current buffer' })

-- Buffers
vim.keymap.set('n', '<leader>d', '<Cmd>bd<CR>', { desc = 'Delete current buffer' })
vim.keymap.set('n', '<leader>D', '<Cmd>bd!<CR>', { desc = 'Force delete current buffer' })

-- Tabs
vim.keymap.set('n', 'te', '<Cmd>tabedit<CR>', { desc = 'Create new tab' })
vim.keymap.set('n', 'tc', '<Cmd>tabclose<CR>', { desc = 'Close tab' })

-- Splits
vim.keymap.set('n', 'sh', '<Cmd>split<CR><C-w>w', { desc = 'Split window horizontally' })
vim.keymap.set('n', 'sv', '<Cmd>vsplit<CR><C-w>w', { desc = 'Split window vertically' })
vim.keymap.set('n', 'sc', '<Cmd>only<CR>', { desc = 'Close all other splits' })
vim.keymap.set('n', '<leader><S-h>', '<C-w><', { desc = 'Resize window left' })
vim.keymap.set('n', '<leader><S-j>', '<C-w>-', { desc = 'Resize window down' })
vim.keymap.set('n', '<leader><S-k>', '<C-w>+', { desc = 'Resize window up' })
vim.keymap.set('n', '<leader><S-l>', '<C-w>>', { desc = 'Resize window right' })

-- Quickfix
vim.keymap.set('n', '<M-j>', '<Cmd>cnext<CR>', { desc = 'Next item in quickfix list' })
vim.keymap.set('n', '<M-k>', '<Cmd>cprev<CR>', { desc = 'Previous item in quickfix list' })

-- Utilities
vim.keymap.set('n', '<Esc>', function()
  close_floating()
  vim.cmd.noh()
end, { silent = true, desc = 'Clear search highlighting and dismiss popups' })
vim.keymap.set('n', '<leader>xc', '<Cmd>g/console.lo/d<CR>', { desc = 'Remove all console.log statements' })
vim.keymap.set('', '<leader>x', '<Cmd>!chmod +x %<CR>', { desc = 'Make current file executable' })

-- Tmux integration
-- vim.keymap.set('n', '<C-f>', '<Cmd>silent !tmux neww tmux-sessionizer<CR>', { desc = 'Trigger tmux-sessionizer' })
-- vim.keymap.set('n', '<C-_>', '<Cmd>silent ![[ "$TMUX" ]] && tmux split-window -h -p 30 tldr<CR>', { desc = 'Trigger tldr' })

-- Completion menu options
vim.opt.completeopt = { 'menu', 'menuone', 'noinsert', 'preview' }

-- LSP
vim.keymap.set('n', ']w', function()
  vim.diagnostic.jump { count = 1 }
end, { desc = 'Jump to next diagnostic' })
vim.keymap.set('n', '[w', function()
  vim.diagnostic.jump { count = -1 }
end, { desc = 'Jump to previous diagnostic' })
vim.keymap.set('n', 'gl', vim.diagnostic.open_float, { desc = 'Show line diagnostics' })
vim.keymap.set('n', 'gs', vim.lsp.buf.signature_help, { desc = 'Show signature help' })
vim.keymap.set('n', 'gk', vim.lsp.buf.hover, { desc = 'Show hover documentation' })
vim.keymap.set('n', 'gh', function()
  require('telescope.builtin').lsp_references()
end, { desc = 'Show definition and references' })
vim.keymap.set('n', 'gr', vim.lsp.buf.rename, { desc = 'Rename symbol' })
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = 'Go to definition' })
vim.keymap.set('n', 'gp', function()
  vim.cmd 'vsplit'
  vim.lsp.buf.definition()
end, { desc = 'Peek definition' })
vim.keymap.set('n', 'go', function()
  require('telescope.builtin').lsp_document_symbols()
end, { desc = 'Show outline document symbols' })
vim.keymap.set({ 'n', 'v' }, 'ga', vim.lsp.buf.code_action, { desc = 'Code action' })
vim.keymap.set('n', 'gI', function()
  require('telescope.builtin').lsp_implementations()
end, { desc = 'Implementations' })
vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, { desc = 'Declaration' })
vim.keymap.set('n', '<leader>i', function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = 0 }, { bufnr = 0 })
end, { desc = 'Toggle inlay hints' })

-- Auto-fill struct.
vim.keymap.set('n', '<leader>cf', function()
  vim.lsp.buf.code_action {
    context = { only = { 'refactor.rewrite.fillStruct' } },
    filter = function(action)
      return action.title:match 'Fill' ~= nil
    end,
    apply = true,
  }
end, { desc = 'Fill struct' })

-- Autocommands
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Editing behavior
autocmd({ 'BufWritePost', 'BufEnter' }, {
  -- group = augroup('DisableFolding', { clear = true }), -- TODO: Is this needed, given foldenable = false below?
  pattern = '*',
  callback = function()
    vim.opt_local.foldenable = false
    vim.opt_local.foldmethod = 'manual'
    vim.opt_local.foldlevelstart = 99
  end,
  desc = 'Disable folding',
})

autocmd('InsertLeave', {
  group = augroup('DisablePaste', { clear = true }),
  pattern = '*',
  callback = function()
    vim.opt_local.paste = false
  end,
  desc = 'Turn off paste mode when leaving insert',
})

autocmd('TextYankPost', {
  group = augroup('HighlightYank', { clear = true }),
  pattern = '*',
  callback = function()
    vim.hl.on_yank { higroup = 'Visual', timeout = 250 }
  end,
  desc = 'Highlight yanked text',
})

-- Config file auto-reload
autocmd('BufWritePost', {
  group = augroup('I3Reload', { clear = true }),
  pattern = '*/i3/config',
  command = 'silent !i3-msg restart',
  desc = 'Reload i3 on config save',
})

autocmd('BufWritePost', {
  group = augroup('TmuxReload', { clear = true }),
  pattern = '*/.tmux.conf',
  command = 'silent !tmux source ~/.tmux.conf',
  desc = 'Re-source tmux.conf on save',
})

-- Filetype detection
vim.filetype.add {
  extension = {
    pcss = 'css',
    podspec = 'ruby',
    templ = 'templ',
    tf = 'terraform',
    tfvars = 'terraform',
    tpl = 'helm',
    mdx = 'mdx',
    liftoscript = 'liftoscript',
  },
  filename = {
    Podfile = 'ruby',
  },
  pattern = {
    -- Helm chart templates
    ['.*/templates/.*%.yaml'] = 'helm',
    ['.*/templates/.*%.yml'] = 'helm',
    ['.*/templates/.*%.tpl'] = 'helm',
    ['helmfile.*%.yaml'] = 'helm',
    -- Dockerfiles (e.g. Dockerfile-arm, Dockerfile.dev)
    ['.*Dockerfile.*'] = 'dockerfile',
  },
}

-- Force Whitespace highlight after all plugins load
vim.api.nvim_create_autocmd('VimEnter', {
  callback = function()
    local palette = require('catppuccin.palettes').get_palette()
    vim.api.nvim_set_hl(0, 'Whitespace', { fg = palette.surface0 })
    vim.api.nvim_set_hl(0, 'NonText', { fg = palette.surface0 })
  end,
})

-- Hook :LspRestart back up
vim.api.nvim_create_user_command('LspRestart', function()
  vim.lsp.stop_client(vim.lsp.get_clients { bufnr = 0 })
  vim.cmd 'edit'
end, {})
