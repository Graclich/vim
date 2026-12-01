---@diagnostic disable-next-line: missing-fields
require('venv-selector').setup {
    search = {
        config_venv = {
            command = "$fd '/bin/python$' ~/.config/.venv --no-ignore --max-depth 2 --full-path --color never",
        },
        home_venv = {
            command = "$fd '/bin/python$' ~/.venv --no-ignore --max-depth 2 --full-path --color never",
        },
    },
}

vim.keymap.set('n', '<localleader>v', '<cmd>VenvSelect<cr>', { desc = 'Select VirtualEnv' })
