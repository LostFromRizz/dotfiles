local Utils = require("lostfromrizz.utils")

vim.api.nvim_create_user_command("MasonUpdateCompleted", function() end, { nargs = 0 })

---@class lostfromrizz.plugins.Lsp : lostfromrizz.plugins.PluginInterface

---@type lostfromrizz.plugins.Lsp
local M = {
  plugin_list = {
    { src = Utils.gh("mason-org/mason.nvim") },
    { src = Utils.gh("folke/ts-comments.nvim") },
    { src = Utils.gh("/neovim/nvim-lspconfig") },
  },

  build = function(opts)
    local name = opts.spec.name
    if name == "mason.nvim" then
      if not opts.active then
        vim.cmd.packadd("mason.nvim")
      end
      vim.cmd("MasonUpdate")
    end
  end,

  setup = function(ev)
    require("mason").setup()
    local mr = require("mason-registry")

    mr.refresh(function()
      for _, tool in ipairs({
        "clangd",
        "lua-language-server",
        "qmlls",
        "kotlin-lsp",
        "pyright"
      }) do
        local p = mr.get_package(tool)
        if not p:is_installed() then
          p:install()
        end
      end
      vim.cmd("MasonUpdateCompleted")
    end)

    local keymap = vim.keymap

    -- Keymaps
    keymap.set({ "n" }, "<leader>cm", "<cmd>Mason<cr>", { desc = "Load Mason UI" })

    vim.api.nvim_create_autocmd("LspAttach", {
      group = ev.group,
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        if client == nil then
          return
        end

        if client:supports_method("textDocument/completion") then
          vim.o.completeopt = "menuone,noinsert,fuzzy"
          vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
          keymap.set({ "n", "i" }, "<C-d>", vim.lsp.completion.get)
        end

        local opts = { buffer = args.buf, silent = true }

        local function confirm_completion()
          if vim.fn.pumvisible() ~= 0 then
            -- If the completion menu is open, confirm selection
            return '<C-y>'
          else
            -- If menu is closed, behave like a normal Tab
            return nil
          end
        end

        opts.desc = "LSP Confirm Completion"
        keymap.set({ "n", "i" }, "<Tab>", function() return confirm_completion() or "<Tab>" end, { expr = true })
        keymap.set({ "n", "i" }, "<Right>", function() return confirm_completion() or "<Right>" end,
          { expr = true })

        opts.desc = "LSP Format"
        keymap.set("n", "<leader>cf", vim.lsp.buf.format, opts) -- show definition, references

        opts.desc = "Show LSP references"
        keymap.set("n", "gr", "<cmd>Telescope lsp_references<CR>", opts) -- show definition, references

        opts.desc = "Go to declaration"
        keymap.set("n", "gD", vim.lsp.buf.declaration, opts) -- go to declaration

        opts.desc = "Show LSP definitions"
        keymap.set("n", "gd", "<cmd>Telescope lsp_definitions<CR>", opts) -- show lsp definitions

        opts.desc = "Show LSP implementations"
        keymap.set("n", "gi", "<cmd>Telescope lsp_implementations<CR>", opts) -- show lsp implementations

        opts.desc = "Show LSP type definitions"
        keymap.set("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", opts) -- show lsp type definitions

        opts.desc = "See available code actions"
        keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts) -- see available code actions, in visual mode will apply to selection

        opts.desc = "Smart rename"
        keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts) -- smart rename

        opts.desc = "Show buffer diagnostics"
        keymap.set("n", "<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", opts) -- show  diagnostics for file

        opts.desc = "Show line diagnostics"
        keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts) -- show diagnostics for line

        opts.desc = "Go to previous diagnostic"
        keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, opts) -- jump to previous diagnostic in buffer

        opts.desc = "Go to next diagnostic"
        keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, opts) -- jump to next diagnostic in buffer

        opts.desc = "Show documentation for what is under cursor"
        keymap.set("n", "K", vim.lsp.buf.hover, opts) -- show documentation for what is under cursor

        opts.desc = "Restart LSP"
        keymap.set("n", "<leader>rs", ":LspRestart<CR>", opts) -- mapping to restart lsp if necessary
      end,
    })

    vim.diagnostic.config({
      virtual_text = true,
      underline = true,
      update_in_insert = true,
      severity_sort = true,
      float = {
        border = "rounded",
        source = true
      },
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = " ",
          [vim.diagnostic.severity.WARN] = " ",
          [vim.diagnostic.severity.HINT] = "󰠠 ",
          [vim.diagnostic.severity.INFO] = " ",
        },
      },
    })


    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          diagnostics = {
            globals = { "vim" }
          },
          workspace = {
            checkThirdParty = false,
            library = {
              vim.env.VIMRUNTIME,
            },
          },
          completion = {
            callSnippet = "Replace",
          },
          doc = {
            privateName = { "^_" },
          },
          hint = {
            enable = true,
            setType = false,
            paramType = true,
            paramName = "Disable",
            semicolon = "Disable",
            arrayIndex = "Disable",
          }
        },
      },
    });

    local rust_anlyzer_server_status_checked = false

    vim.lsp.config("rust_analyzer", {
      handlers = {
        ['experimental/serverStatus'] = function(_, result, ctx)
          if result ~= nil and result.quiescent == true and not rust_anlyzer_server_status_checked then
            for bufnr, _ in pairs(vim.lsp.get_client_by_id(ctx.client_id).attached_buffers
            ) do
              vim.lsp.inlay_hint.enable(false, { bufrn = bufnr })
              vim.lsp.inlay_hint.enable(true, { bufrn = bufnr })
            end
            rust_anlyzer_server_status_checked = true;
          end
        end

      }
    });


    vim.lsp.config("qmlls", {
      cmd = { 'qmlls6' },
      on_attach = function(client)
        client.server_capabilities.semanticTokensProvider = nil
      end
    });

    vim.lsp.enable({
      "lua_ls",
      "clangd",
      "dartls",
      "kotlin-lsp",
      "qmlls",
      "rust_analyzer",
      "pyright",
    })

    vim.filetype.add({
      extension = {
        qmljs = "qmljs",
      },
    })
  end
}


return M
