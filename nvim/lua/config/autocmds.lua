-- LazyVim already provides: yank highlight, resize splits, close with q,
-- restore cursor, checktime. Blade filetype is detected by Neovim itself.

-- Dim the background when Neovim loses focus (matches tmux inactive panes).
local group = vim.api.nvim_create_augroup("dim_on_focus", { clear = true })
local saved = {}

local function save()
  saved.Normal = vim.api.nvim_get_hl(0, { name = "Normal" })
  saved.NormalNC = vim.api.nvim_get_hl(0, { name = "NormalNC" })
end

save()
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = save })

vim.api.nvim_create_autocmd("FocusLost", {
  group = group,
  callback = function()
    vim.api.nvim_set_hl(0, "Normal", vim.tbl_extend("force", saved.Normal, { bg = "#252B38" }))
    vim.api.nvim_set_hl(0, "NormalNC", vim.tbl_extend("force", saved.NormalNC, { bg = "#252B38" }))
  end,
})

vim.api.nvim_create_autocmd("FocusGained", {
  group = group,
  callback = function()
    vim.api.nvim_set_hl(0, "Normal", saved.Normal)
    vim.api.nvim_set_hl(0, "NormalNC", saved.NormalNC)
  end,
})
