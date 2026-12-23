vim.keymap.set({ "n", "v", "x" }, ";", ":")
vim.keymap.set({ "n", "v", "x" }, ":", ";")

vim.keymap.set({ "n", "v" }, "x", '"_x')
vim.keymap.set({ "n", "v" }, "c", [["_c]])
vim.keymap.set({ "n", "v" }, "C", [["_C]])

vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")

vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]])

vim.keymap.set("x", "<leader>p", [["_dP]])
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })

vim.keymap.set("n", "<C-n>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-p>", "<cmd>cprev<CR>zz")
vim.keymap.set("n", "<C-f>", "<cmd>silent !tmux neww 'tw.sh'<CR>")
vim.keymap.set("i", "<C-space>", "<C-x><C-o>")
vim.keymap.set("n", "grd", "<cmd>lua vim.lsp.buf.definition()<CR>")
vim.keymap.set("n", "<leader>e", vim.diagnostic.setqflist, { desc = "Open Errors" })
vim.keymap.set("n", "<Leader>cr", ":%s/\\<<C-r><C-w>\\>//g<Left><Left>", { desc = "Replace Word" })

-- Quickfix toggle
vim.keymap.set("n", "<leader>q", function()
  local is_qf = vim.fn.getqflist({ winid = 0 }).winid ~= 0
  vim.cmd(is_qf and "cclose" or "copen")
end, { desc = "Quickfix Toggle" })

-- Loclist toggle
vim.keymap.set("n", "<leader>l", function()
  local is_loc = vim.fn.getloclist(0, { winid = 0 }).winid ~= 0
  vim.cmd(is_loc and "lclose" or "lopen")
end, { desc = "Location List Toggle" })

-- Toggle terminal by <C-s>. Lua port of the :shell toggle by Justin M. Keyes
local shell = require("toggle_shell")
vim.keymap.set("n", "<C-s>", function() shell.toggle(vim.v.count, false) end, { desc = "Toggle :shell" })
vim.keymap.set("n", "'<C-s>", function() shell.toggle(vim.v.count, true) end, { desc = ":shell in this window" })
