-- Terminale toggle in basso (nasconde con <leader>ft, termina con <C-w>q)
local term_buf = nil
local term_win = nil
local is_hiding = false

local function toggle_bottom_terminal()
    -- Se la finestra è aperta, la nasconde senza uccidere il terminale
    if term_win and vim.api.nvim_win_is_valid(term_win) then
        is_hiding = true
        vim.api.nvim_win_hide(term_win)
        term_win = nil
        is_hiding = false
        return
    end

    -- Apre uno split orizzontale in basso
    vim.cmd 'botright 15split'
    term_win = vim.api.nvim_get_current_win()

    -- Riutilizza il buffer nascosto se esiste, altrimenti ne crea uno nuovo
    if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
        vim.api.nvim_win_set_buf(term_win, term_buf)
    else
        vim.cmd 'terminal'
        term_buf = vim.api.nvim_get_current_buf()
        vim.opt_local.number = false
        vim.opt_local.relativenumber = false
    end

    -- Se la finestra viene chiusa manualmente (<C-w>q o :q), distrugge anche il buffer
    vim.api.nvim_create_autocmd('WinClosed', {
        pattern = tostring(term_win),
        once = true,
        callback = function()
            if not is_hiding then
                if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
                    vim.api.nvim_buf_delete(term_buf, { force = true })
                    term_buf = nil
                end
                term_win = nil
            end
        end,
    })

    vim.cmd 'startinsert'
end

vim.keymap.set('n', '<leader>ft', toggle_bottom_terminal, { desc = '[F]loating/Bottom [T]erminal' })
