local harpoon = require 'harpoon'
harpoon:setup()

-- stylua: ignore start
vim.keymap.set('n', '<leader>a', function()
  harpoon:list():add()
end, { desc = 'Harpoon: add file' })

vim.keymap.set('n', '<leader>A', function()
  harpoon:list():prepend()
end, { desc = 'Harpoon: prepend file' })

vim.keymap.set('n', '<C-e>', function()
  harpoon.ui:toggle_quick_menu(harpoon:list())
end, { desc = 'Harpoon: quick menu' })

for i = 1, 9 do
  vim.keymap.set('n', '<leader>' .. i, function()
    harpoon:list():select(i)
  end, { desc = 'Harpoon: go to file ' .. i })
end
-- stylua: ignore end
