require('codex').setup {
    cmd = { '/opt/homebrew/bin/codex', '--no-alt-screen' },
    terminal = {
        layout = 'split',
        split_side = 'right',
        split_width_percentage = 0.40,
    },
    selection = {
        hint = false,
    },
}

-- Neovim 0.12 risponde a OSC 10/11 con bianco e nero in base a 'background'.
-- Codex usa questa risposta per calcolare lo sfondo del riquadro del prompt.
for _, autocmd in ipairs(vim.api.nvim_get_autocmds { event = 'TermRequest' }) do
    if
        autocmd.group_name == 'nvim.terminal'
        and autocmd.desc == 'Handles OSC foreground/background color requests'
        and type(autocmd.callback) == 'function'
    then
        local default_response = autocmd.callback
        vim.api.nvim_create_autocmd('TermRequest', {
            group = autocmd.group,
            desc = 'Report Neovim colors to the Codex terminal',
            callback = function(event)
                local code = event.data.sequence:match '^\027%](1[01]);%?$'
                if not code or not vim.b[event.buf].codex_nvim_terminal then return default_response(event) end

                local normal = vim.api.nvim_get_hl(0, { name = 'Normal', link = false })
                local color = normal[code == '10' and 'fg' or 'bg']
                local channel = vim.bo[event.buf].channel
                if not color or channel == 0 then return default_response(event) end

                local red = math.floor(color / 65536)
                local green = math.floor(color / 256) % 256
                local blue = color % 256
                local reply = string.format('\027]%s;rgb:%04x/%04x/%04x%s', code, red * 257, green * 257, blue * 257, event.data.terminator)
                vim.api.nvim_chan_send(channel, reply)
            end,
        })
        vim.api.nvim_del_autocmd(autocmd.id)
        break
    end
end

vim.keymap.set('n', '<leader>cc', '<cmd>Codex<cr>', { desc = 'Codex: Toggle' })
vim.keymap.set('n', '<leader>cf', '<cmd>CodexFocus<cr>', { desc = 'Codex: Focus' })
vim.keymap.set('v', '<leader>cs', ':<C-U>CodexSendVisual<CR>', { desc = 'Codex: Send selection' })
