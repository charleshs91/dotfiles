-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Add an alternative way to exit the edit mode
vim.api.nvim_set_keymap("i", "jk", "<Esc>", { noremap = false })

-- Display-line movement and line-wise navigation
vim.keymap.set("n", "j", "gj", { desc = "Down display line" })
vim.keymap.set("n", "k", "gk", { desc = "Up display line" })

-- Center the cursor when scrolling
vim.keymap.set("n", "<C-f>", "<C-f>zz", { desc = "Scroll down a page and center cursor" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down half page and center cursor" })
vim.keymap.set("n", "<C-b>", "<C-b>zz", { desc = "Scroll up a page and center cursor" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up half page and center cursor" })

-- Copy on select
vim.keymap.set("v", "<LeftRelease>", '"*ygv', { desc = "Copy on select with mouse" })

-- Changed files (staged + unstaged, tracked) into the quickfix list
vim.api.nvim_create_user_command("GitChangesQf", function()
  local out = vim.fn.systemlist("git diff --name-only HEAD")
  if vim.v.shell_error ~= 0 then
    vim.notify("git diff failed: " .. table.concat(out, " "), vim.log.levels.ERROR)
    return
  end
  local items = vim.tbl_map(function(f)
    return { filename = f }
  end, out)
  vim.fn.setqflist({}, " ", { title = "git changes", items = items })
  if #items > 0 then
    vim.cmd("botright copen")
  end
end, { desc = "Changed files into quickfix list" })

vim.keymap.set("n", "<leader>gq", "<cmd>GitChangesQf<cr>", { desc = "Changed files → quickfix" })

-- Delete a quickfix entry: line under cursor in the quickfix window, current file elsewhere
vim.keymap.set("n", "<leader>qx", function()
  local items = vim.fn.getqflist({ items = 1 }).items
  if #items == 0 then
    return
  end
  if vim.fn.getqflist({ winid = 1 }).winid == vim.api.nvim_get_current_win() then
    local lnum = vim.fn.line(".")
    if lnum > #items then
      return
    end
    table.remove(items, lnum)
  else
    local cur_buf = vim.api.nvim_get_current_buf()
    items = vim.tbl_filter(function(item)
      return item.bufnr ~= cur_buf
    end, items)
  end
  vim.fn.setqflist({}, "r", { items = items })
end, { desc = "Delete quickfix entry" })

-- Toggle inlay hints
vim.keymap.set("n", "<leader>ih", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })
