local M = {}

local background = '#145654'
local yellow = '#e2c963'

local cursor = { fg = background, bg = yellow }

function M.setup_cursor()
    local function set_cursor_color() vim.api.nvim_set_hl(0, 'AmberLeafCursor', cursor) end

    set_cursor_color()
    vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('MattiaCursor', { clear = true }),
        callback = set_cursor_color,
    })
    vim.opt.guicursor = 'a:block-blinkwait500-blinkon500-blinkoff500-AmberLeafCursor'
end

function M.apply()
    -- Palette di Gruber Darker con i colori personalizzati nei sorgenti.
    local palette = {
        text = '#e1e1e8',
        source = '#e5e5ec',
        comment = '#ba956a',
        string = '#a0b76e',
        quartz = '#a3b0a7',
        function_name = '#a3aec3',
        keyword = yellow,
        warning = '#c5827a',
        error = '#d48b83',
    }

    local groups = {
        source = {
            'Number',
            'Float',
            '@number',
            '@number.float',
            '@lsp.type.number',
            'Operator',
            'Delimiter',
            '@module',
            '@module.builtin',
            '@namespace',
            '@operator',
            '@punctuation',
            '@punctuation.bracket',
            '@punctuation.delimiter',
            '@lsp.type.namespace',
            '@lsp.type.operator',
            'Identifier',
            '@variable',
            '@variable.builtin',
            '@variable.parameter',
            '@variable.parameter.builtin',
            '@variable.member',
            '@parameter',
            '@field',
            '@property',
            '@lsp.type.variable',
            '@lsp.type.parameter',
            '@lsp.type.property',
            '@lsp.typemod.variable.defaultLibrary',
            '@constructor',
            '@constant.macro',
            '@function.macro',
            '@lsp.type.macro',
        },
        keyword = {
            '@boolean.c',
            '@boolean.cpp',
            '@keyword.type',
            '@keyword.modifier',
            'Structure',
            'StorageClass',
            '@keyword.function',
            '@keyword.storage',
            'Statement',
            'Conditional',
            'Repeat',
            'Label',
            'Keyword',
            'Exception',
            '@keyword',
            '@keyword.operator',
            '@keyword.conditional',
            '@keyword.conditional.ternary',
            '@keyword.repeat',
            '@keyword.return',
            '@keyword.exception',
            '@keyword.debug',
            '@keyword.coroutine',
            '@keyword.import',
            '@lsp.type.keyword',
        },
        function_name = {
            'Function',
            '@function',
            '@function.method',
            '@method',
            '@lsp.type.function',
            '@lsp.type.method',
            '@function.c',
            '@function.call',
            '@function.method.call',
            '@method.call',
            '@function.builtin',
            '@lsp.typemod.function.defaultLibrary',
            '@lsp.typemod.function.declaration',
            '@lsp.typemod.function.definition',
            '@lsp.typemod.method.declaration',
            '@lsp.typemod.method.definition',
        },
        comment = {
            'Comment',
            'SpecialComment',
            '@comment',
            '@comment.documentation',
            '@lsp.type.comment',
        },
        quartz = {
            'Type',
            'Typedef',
            'Tag',
            '@type',
            '@type.builtin',
            '@type.definition',
            '@type.dart',
            '@type.builtin.dart',
            '@type.definition.dart',
            '@class',
            '@interface',
            '@tag',
            '@tag.builtin',
            '@lsp.type.class',
            '@lsp.type.enum',
            '@lsp.type.interface',
            '@lsp.type.struct',
            '@lsp.type.type',
            '@lsp.type.typeParameter',
            '@lsp.type.class.dart',
            '@lsp.type.enum.dart',
            '@lsp.type.interface.dart',
            '@lsp.type.struct.dart',
            '@lsp.type.type.dart',
            '@lsp.type.typeParameter.dart',
            '@lsp.typemod.class.defaultLibrary.dart',
            '@lsp.typemod.type.defaultLibrary.dart',
            '@lsp.typemod.type.defaultLibrary',
            '@lsp.typemod.class.defaultLibrary',
            'PreProc',
            'Include',
            'Define',
            'Macro',
            'PreCondit',
            '@keyword.import.c',
            '@keyword.import.cpp',
            '@keyword.directive',
            '@keyword.directive.define',
            'Constant',
            'Special',
            '@constant',
            '@constant.builtin',
            '@constant.builtin.null',
            '@attribute',
            '@attribute.dart',
            '@annotation.dart',
            '@punctuation.special',
            '@tag.attribute',
            '@tag.delimiter',
            '@lsp.type.decorator',
            '@lsp.type.decorator.dart',
            '@lsp.type.enumMember',
            '@lsp.mod.annotation.dart',
            '@lsp.typemod.variable.constant',
            '@lsp.typemod.variable.annotation.dart',
            '@lsp.typemod.property.annotation.dart',
            '@lsp.typemod.decorator.annotation.dart',
        },
        string = {
            'String',
            'Character',
            'SpecialChar',
            '@string',
            '@string.documentation',
            '@string.regexp',
            '@string.escape',
            '@string.special',
            '@string.special.path',
            '@string.special.symbol',
            '@string.special.url',
            '@character',
            '@character.special',
            '@character.printf',
            '@lsp.type.string',
            '@lsp.typemod.string.injected',
        },
        builtin = {
            'Boolean',
            '@boolean',
        },
    }

    for role, names in pairs(groups) do
        local foreground = role == 'builtin' and palette.keyword or palette[role]
        for _, name in ipairs(names) do
            -- Conserva gli attributi dei gruppi di base, poi applica la nuova sintassi.
            local highlight = vim.api.nvim_get_hl(0, { name = name, link = false })
            highlight.fg = foreground
            highlight.bold = role == 'keyword'
            highlight.italic = false
            vim.api.nvim_set_hl(0, name, highlight)
        end
    end

    local surface = '#282828'
    local border = '#464a3c'
    local selection = '#373a30'
    local tab_active = { fg = palette.text, bg = surface }
    local tab_inactive = { fg = palette.text, bg = background }
    local tab_fill = { fg = '#a9a39d', bg = background }
    local ui = {
        Normal = { fg = palette.source, bg = background },
        NormalNC = { fg = palette.source, bg = background },
        NormalFloat = { fg = palette.text, bg = surface },
        FloatBorder = { fg = border, bg = surface },
        FloatTitle = { fg = palette.function_name, bg = surface },
        EndOfBuffer = { fg = background, bg = background },
        SignColumn = { bg = background },
        FoldColumn = { fg = border, bg = background },
        LineNr = { fg = border, bg = background },
        CursorLineNr = { fg = palette.keyword, bg = background },
        CursorLine = { bg = surface },
        Cursor = cursor,
        lCursor = { link = 'Cursor' },
        CursorIM = { link = 'Cursor' },
        Visual = { bg = selection },
        VisualNOS = { link = 'Visual' },
        Pmenu = { fg = palette.text, bg = surface },
        PmenuSel = { fg = palette.text, bg = selection },
        PmenuSbar = { bg = surface },
        PmenuThumb = { bg = border },
        Search = { fg = '#eeeef5', bg = '#5c636c' },
        CurSearch = { fg = '#000000', bg = '#f5f5f5' },
        IncSearch = { link = 'CurSearch' },
        MatchParen = { bg = border },
        NonText = { fg = border },
        Whitespace = { fg = border },
        WinSeparator = { fg = '#393c32', bg = background },
        StatusLine = { fg = '#ffffff', bg = background },
        NoiceCmdline = { link = 'StatusLine' },
        StatusLineNC = { fg = palette.quartz, bg = background },
        TabLine = tab_inactive,
        TabLineSel = tab_active,
        TabLineFill = tab_fill,
        Directory = { fg = palette.function_name, bold = true },
        Title = { fg = palette.function_name },
        Todo = { fg = palette.keyword },
        DiagnosticError = { fg = palette.error },
        DiagnosticWarn = { fg = palette.warning },
        DiagnosticInfo = { fg = palette.string },
        DiagnosticHint = { fg = palette.function_name },
        DiagnosticOk = { fg = palette.string },
        DiagnosticUnderlineError = { sp = palette.warning, undercurl = true },
        DiagnosticUnderlineWarn = { sp = palette.keyword, undercurl = true },
        DiagnosticUnderlineInfo = { sp = palette.string, undercurl = true },
        Added = { fg = palette.string },
        Changed = { fg = palette.keyword },
        Removed = { fg = palette.error },
    }

    for name, highlight in pairs(ui) do
        vim.api.nvim_set_hl(0, name, highlight)
    end
    for _, name in ipairs {
        'TelescopeNormal',
        'TelescopePromptNormal',
        'TelescopeResultsNormal',
        'TelescopePreviewNormal',
        'LazyNormal',
        'MasonNormal',
        'WhichKeyFloat',
        'SnacksNormal',
        'SnacksNormalNC',
        'SnacksPicker',
        'SnacksPickerInput',
        'SnacksPickerList',
        'SnacksPickerPreview',
        'SnacksPickerBox',
    } do
        vim.api.nvim_set_hl(0, name, { fg = palette.text, bg = background })
    end
    for _, name in ipairs {
        'TelescopeBorder',
        'TelescopePromptBorder',
        'TelescopeResultsBorder',
        'TelescopePreviewBorder',
    } do
        vim.api.nvim_set_hl(0, name, { fg = palette.comment, bg = background })
    end
    for _, name in ipairs {
        'SnacksPickerBorder',
        'SnacksPickerInputBorder',
        'SnacksPickerListBorder',
        'SnacksPickerPreviewBorder',
    } do
        vim.api.nvim_set_hl(0, name, { fg = border, bg = background })
    end
end

function M.bufferline_highlights(defaults)
    local highlights = {}
    if vim.g.colors_name ~= 'amber-leaf' then return highlights end

    local inactive = { highlight = 'TabLine', attribute = 'bg' }
    local selected = { highlight = 'TabLineSel', attribute = 'bg' }
    for name in pairs(defaults.highlights) do
        local background = name:match '_selected$' and selected or inactive
        local highlight = { bg = background, default = false }
        if name:find('separator', 1, true) then highlight.fg = inactive end
        highlights[name] = highlight
    end

    local filename = { highlight = 'TabLine', attribute = 'fg' }
    for _, name in ipairs { 'background', 'buffer', 'buffer_visible', 'duplicate', 'duplicate_visible' } do
        highlights[name].fg = filename
    end
    for _, level in ipairs { 'error', 'warning', 'info', 'hint' } do
        highlights[level].fg = filename
        highlights[level .. '_visible'].fg = filename
    end
    return highlights
end

local group = vim.api.nvim_create_augroup('AmberLeafPalette', { clear = true })
vim.api.nvim_create_autocmd('ColorSchemePre', {
    group = group,
    callback = function()
        if vim.g.colors_name ~= 'amber-leaf' then return end
        -- Bufferline usa highlight predefiniti che altrimenti mantengono i colori precedenti.
        for name in pairs(vim.api.nvim_get_hl(0, {})) do
            if name:match '^BufferLine' then vim.api.nvim_set_hl(0, name, {}) end
        end
    end,
})
local function refresh()
    vim.defer_fn(function()
        if vim.g.colors_name == 'amber-leaf' then M.apply() end
    end, 20)
end
vim.api.nvim_create_autocmd('User', {
    group = group,
    pattern = { 'VeryLazy', 'LazyLoad', 'LazyVimStarted' },
    callback = refresh,
})
vim.api.nvim_create_autocmd('LspAttach', { group = group, callback = refresh })

return M
