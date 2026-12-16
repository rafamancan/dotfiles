-- Only what LazyVim does not already provide:
-- https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- (<C-s>, <leader>bd/bo, <leader>gg, <leader>cf, visual < > and <Esc> come from LazyVim)

local map = vim.keymap.set

map("n", "<leader>xd", vim.diagnostic.setloclist, { desc = "Diagnostics to loclist" })

-- Terminal
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
map({ "n", "t" }, "<C-t>", function()
  Snacks.terminal.toggle(nil, { win = { position = "float", width = 0.8, height = 0.7, border = "rounded" } })
end, { desc = "Toggle terminal (float)" })

-- Buffers
map("n", "<TAB>", "<cmd>bnext<cr>", { silent = true, desc = "Next buffer" })
map("n", "<S-TAB>", "<cmd>bprevious<cr>", { silent = true, desc = "Previous buffer" })

-- Editing
map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })
map("n", "<c-f>", "<cmd>HopPattern<cr>", { desc = "Hop to pattern" })
map("n", "<leader>rl", ":s//g<Left><Left>", { desc = "Replace in line" })
map("n", "<leader>rf", ":%s//g<Left><Left>", { desc = "Replace in file" })
map("n", "<leader>ta", "<cmd>AerialToggle<cr>", { desc = "Toggle Aerial (outline)" })
map("n", "dw", 'vb"_d', { desc = "Delete word backwards" })

map("v", "p", '"_dP', { desc = "Paste without yanking" })
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
