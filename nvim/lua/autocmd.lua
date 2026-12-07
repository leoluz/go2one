local api = vim.api
local bo = vim.bo
local utils = require("utils")

api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp", { clear = true }),
  callback = function(ev)
    -- will format file before saving
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = ev.buf,
      callback = function()
        vim.lsp.buf.format { async = false, id = ev.data.client_id }
      end,
    })
    local opt = { buffer = ev.buf, remap = false }
    local lspbuf = vim.lsp.buf
    local builtin = require('telescope.builtin')
    utils.map("n", "<leader>fs", builtin.lsp_dynamic_workspace_symbols, opt)
    utils.map("n", "gr", builtin.lsp_references, opt)
    utils.map("n", "gi", builtin.lsp_implementations, opt)
    utils.map("n", "<leader>o", builtin.lsp_document_symbols, opt)
    utils.map("n", "ga", lspbuf.code_action, opt)
    utils.map("n", "gd", lspbuf.definition, opt)
    utils.map("n", "gD", lspbuf.declaration, opt)
    utils.map("n", "gt", vim.lsp.buf.type_definition, opt)

    utils.map("n", "<Leader>rn", vim.lsp.buf.rename, opt)
    utils.map("n", "K", vim.lsp.buf.hover, opt)
  end
})

-- yaml configurations
local bufferOpts = function()
  bo.tabstop = 2
  bo.softtabstop = 2
  bo.shiftwidth = 2
  bo.expandtab = true
  vim.wo.cursorcolumn = true
end
api.nvim_create_augroup("yaml", { clear = true })
api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
  group = "yaml",
  pattern = { "*.yaml", "*.yml" },
  callback = bufferOpts,
})
api.nvim_create_autocmd({ "BufLeave", "BufWinLeave" }, {
  group = "yaml",
  pattern = { "*.yaml", "*.yml" },
  callback = function() vim.wo.cursorcolumn = false end,
})

-- lua configurations
api.nvim_create_augroup("lua", { clear = true })
api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
  group = "lua",
  pattern = { "*.lua" },
  callback = bufferOpts,
})
api.nvim_create_autocmd({ "BufLeave", "BufWinLeave" }, {
  group = "lua",
  pattern = { "*.lua" },
  callback = function() vim.wo.cursorcolumn = false end,
})

-- typescript / javascript configurations
api.nvim_create_augroup("typescript", { clear = true })
api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
  group = "typescript",
  pattern = { "*.ts", "*.tsx", "*.js", "*.jsx", "*.mjs", "*.cjs" },
  callback = bufferOpts,
})
api.nvim_create_autocmd({ "BufLeave", "BufWinLeave" }, {
  group = "typescript",
  pattern = { "*.ts", "*.tsx", "*.js", "*.jsx", "*.mjs", "*.cjs" },
  callback = function() vim.wo.cursorcolumn = false end,
})

-- golang configurations
-- local goOpts = function()
--   bo.tabstop = 4
--   bo.softtabstop = 4
--   bo.shiftwidth = 4
--   -- bo.expandtab = false
-- end
-- api.nvim_create_augroup("golang", { clear = true })
-- api.nvim_create_autocmd("FileType", {
--   group = "golang",
--   pattern = "go",
--   callback = goOpts,
-- })


-- markdown configurations
local markdownIn = function()
  bo.textwidth = 70
  vim.wo.wrap = true
end
local markdownOut = function()
  vim.wo.wrap = false
end

api.nvim_create_augroup("markdown", { clear = true })
api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
  group = "markdown",
  pattern = { "*.md", "*.markdown" },
  callback = markdownIn,
})
api.nvim_create_autocmd({ "BufLeave", "BufWinLeave" }, {
  group = "markdown",
  pattern = { "*.md", "*.markdown" },
  callback = markdownOut,
})

-- hide listchars (eol, trail, tab), line numbers and signs in terminal buffers
api.nvim_create_augroup("term", { clear = true })
local function clean_term_window()
  vim.opt_local.list = false
  vim.opt_local.number = false
  vim.opt_local.relativenumber = false
  vim.opt_local.signcolumn = "no"
end
api.nvim_create_autocmd("TermOpen", { group = "term", callback = clean_term_window })
-- Re-apply when a terminal buffer is shown in another window (e.g. <leader>cc
-- moving the Claude buffer out of its float): window options don't follow it.
api.nvim_create_autocmd("BufWinEnter", {
  group = "term",
  callback = function()
    if vim.bo.buftype == "terminal" then clean_term_window() end
  end,
})

-- -- term configurations
-- vim.cmd[[
-- augroup term
--   autocmd!
--   au TermOpen * setlocal listchars= nonumber norelativenumber signcolumn=no
--   au TermOpen * startinsert
--   au BufEnter,BufWinEnter,WinEnter term://* startinsert
--   au BufLeave term://* stopinsert
-- augroup END
-- ]]
--
