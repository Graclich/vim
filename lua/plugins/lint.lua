-- Linting

local lint = require 'lint'

local function golangci_linter()
    local filename = vim.api.nvim_buf_get_name(0)
    local directory = vim.fs.dirname(filename)
    local root = vim.fs.root(filename, 'go.work') or vim.fs.root(filename, 'go.mod')
    local target = filename

    if root then
        local relative = vim.fs.relpath(root, directory)
        target = relative == '.' and '.' or './' .. relative
    end

    local linter = vim.deepcopy(require 'lint.linters.golangcilint')
    linter.cwd = root or directory
    linter.args = {
        'run',
        '--output.json.path=stdout',
        '--output.text.path=',
        '--output.tab.path=',
        '--output.html.path=',
        '--output.checkstyle.path=',
        '--output.code-climate.path=',
        '--output.junit-xml.path=',
        '--output.teamcity.path=',
        '--output.sarif.path=',
        '--issues-exit-code=0',
        '--show-stats=false',
        '--path-mode=abs',
        target,
    }
    return linter
end

lint.linters.golangcilint = golangci_linter

-- Esegue il Clang Static Analyzer e il controllo di sprintf, anche quando è una macro dell'SDK.
lint.linters.clangtidy = vim.tbl_extend('force', require 'lint.linters.clangtidy', {
    cmd = '/opt/homebrew/opt/llvm/bin/clang-tidy',
    args = {
        '--quiet',
        '--use-color=false',
        '--checks=-*,clang-analyzer-*,bugprone-unsafe-functions',
        '--system-headers', -- La chiamata a __builtin___sprintf_chk è espansa da un header di sistema.
        '--config=' .. vim.json.encode({
            InheritParentConfig = true,
            CheckOptions = {
                ['bugprone-unsafe-functions.CustomFunctions'] = '^::(sprintf|std::sprintf|__builtin___sprintf_chk)$,snprintf',
                ['bugprone-unsafe-functions.ReportDefaultFunctions'] = false,
                ['bugprone-unsafe-functions.ReportMoreUnsafeFunctions'] = false,
            },
        }),
        -- Analizza ogni funzione anche se è già stata visitata durante una chiamata.
        '--extra-arg=-Xclang',
        '--extra-arg=-analyzer-inlining-mode=all',
    },
})

lint.linters_by_ft = {
    c = { 'clangtidy' },
    cpp = { 'clangtidy' },
    go = { 'golangcilint' },
    markdown = { 'markdownlint' }, -- Make sure to install `markdownlint` via mason / npm
}

-- To allow other plugins to add linters to require('lint').linters_by_ft,
-- instead set linters_by_ft like this:
-- lint.linters_by_ft = lint.linters_by_ft or {}
-- lint.linters_by_ft['markdown'] = { 'markdownlint' }
--
-- However, note that this will enable a set of default linters,
-- which will cause errors unless these tools are available:
-- {
--   clojure = { "clj-kondo" },
--   dockerfile = { "hadolint" },
--   inko = { "inko" },
--   janet = { "janet" },
--   json = { "jsonlint" },
--   markdown = { "vale" },
--   rst = { "vale" },
--   ruby = { "ruby" },
--   terraform = { "tflint" },
--   text = { "vale" }
-- }
--
-- You can disable the default linters by setting their filetypes to nil:
-- lint.linters_by_ft['clojure'] = nil
-- lint.linters_by_ft['dockerfile'] = nil
-- lint.linters_by_ft['inko'] = nil
-- lint.linters_by_ft['janet'] = nil
-- lint.linters_by_ft['json'] = nil
-- lint.linters_by_ft['markdown'] = nil
-- lint.linters_by_ft['rst'] = nil
-- lint.linters_by_ft['ruby'] = nil
-- lint.linters_by_ft['terraform'] = nil
-- lint.linters_by_ft['text'] = nil

-- Create autocommand which carries out the actual linting
-- on the specified events.
local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
    group = lint_augroup,
    callback = function(event)
        -- Skip read-only buffers such as LSP hover windows.
        if not vim.bo.modifiable then return end
        -- clang-tidy reads the saved file from disk.
        if vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp' then
            if event.event == 'InsertLeave' or vim.bo.modified or vim.bo.buftype ~= '' or event.file == '' then return end
        end
        lint.try_lint()
    end,
})
