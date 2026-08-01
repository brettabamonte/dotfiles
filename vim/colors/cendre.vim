" cendre.vim
" Traditional Vim port of Aejkatappaja/cendre
" Original project:
" https://github.com/Aejkatappaja/cendre
"
" Default background: hard
" Requires a Vim build with true-color support for accurate colors.

if exists('g:colors_name')
    highlight clear
endif

if exists('syntax_on')
    syntax reset
endif

let g:colors_name = 'cendre'

set background=dark

if exists('+termguicolors')
    set termguicolors
endif

" ---------------------------------------------------------------------------
" Palette
" ---------------------------------------------------------------------------

" Ground
let s:bg_deep = '#0f0c0a'
let s:bg0     = '#171311'
let s:bg1     = '#201b19'
let s:bg2     = '#2a2422'
let s:bg3     = '#362f2c'
let s:bg4     = '#463e3a'
let s:bg5     = '#5a504c'

" Ink
let s:fg      = '#e6d5c2'
let s:fg_dim  = '#a09384'
let s:comment = '#73665b'
let s:gutter  = '#4e4641'

" Pigments
let s:brass   = '#fcba81'
let s:ember   = '#ea9875'
let s:sap     = '#99af6b'
let s:cinder  = '#d1766e'
let s:frost   = '#4e89a2'

" Semantic colors
let s:error   = '#d25780'
let s:warn    = '#f4a21c'
let s:ok      = '#43b16a'
let s:hint    = '#20c9cb'
let s:info    = '#58bdff'

" Tinted surfaces
let s:visual  = '#2f1e17'
let s:add     = '#202515'
let s:delete  = '#301d1b'
let s:change  = '#12262e'

" Additional ANSI colors
let s:potassium        = '#9480ba'
let s:potassium_bright = '#a692cd'
let s:info_bright      = '#8bcfff'

" ---------------------------------------------------------------------------
" Helper
" ---------------------------------------------------------------------------

function! s:Hi(group, fg, bg, attr) abort
    let l:command = 'highlight ' . a:group

    let l:command .= empty(a:fg)
                \ ? ' guifg=NONE ctermfg=NONE'
                \ : ' guifg=' . a:fg

    let l:command .= empty(a:bg)
                \ ? ' guibg=NONE ctermbg=NONE'
                \ : ' guibg=' . a:bg

    let l:attr = empty(a:attr) ? 'NONE' : a:attr

    let l:command .= ' gui=' . l:attr
    let l:command .= ' cterm=' . l:attr

    execute l:command
endfunction

function! s:Link(group, target) abort
    execute 'highlight! link ' . a:group . ' ' . a:target
endfunction

" ---------------------------------------------------------------------------
" Editor
" ---------------------------------------------------------------------------

call s:Hi('Normal',       s:fg,      s:bg0,     '')
call s:Hi('NormalNC',     s:fg,      s:bg0,     '')
call s:Hi('NormalFloat',  s:fg,      s:bg_deep, '')
call s:Hi('FloatBorder',  s:bg3,     s:bg_deep, '')
call s:Hi('FloatTitle',   s:ember,   s:bg_deep, 'bold')
call s:Hi('FloatFooter',  s:comment, s:bg_deep, '')

call s:Hi('Cursor',       s:bg0,     s:ember,   '')
call s:Hi('lCursor',      s:bg0,     s:ember,   '')
call s:Hi('CursorIM',     s:bg0,     s:ember,   '')
call s:Hi('TermCursor',   s:bg0,     s:ember,   '')
call s:Hi('TermCursorNC', s:bg0,     s:gutter,  '')

call s:Hi('CursorLine',   '',        s:bg1,     '')
call s:Hi('CursorColumn', '',        s:bg1,     '')
call s:Hi('ColorColumn',  '',        s:bg1,     '')

call s:Hi('CursorLineNr', s:ember,   s:bg1,     'bold')
call s:Hi('LineNr',       s:gutter,  s:bg0,     '')
call s:Hi('LineNrAbove',  s:gutter,  s:bg0,     '')
call s:Hi('LineNrBelow',  s:gutter,  s:bg0,     '')

call s:Hi('SignColumn',   s:gutter,  s:bg0,     '')
call s:Hi('FoldColumn',   s:gutter,  s:bg0,     '')
call s:Hi('Folded',       s:comment, s:bg1,     '')

call s:Hi('Visual',       '',        s:visual,  '')
call s:Hi('VisualNOS',    '',        s:visual,  '')

call s:Hi('Search',       s:bg0,     s:brass,   '')
call s:Hi('IncSearch',    s:bg0,     s:ember,   '')
call s:Hi('CurSearch',    s:bg0,     s:ember,   '')
call s:Hi('Substitute',   s:bg0,     s:error,   '')
call s:Hi('MatchParen',   s:ember,   s:bg2,     'bold')

" ---------------------------------------------------------------------------
" Popup menu
" ---------------------------------------------------------------------------

call s:Hi('Pmenu',         s:fg,      s:bg1,   '')
call s:Hi('PmenuSel',      s:bg0,     s:ember, 'bold')
call s:Hi('PmenuKind',     s:frost,   s:bg1,   '')
call s:Hi('PmenuKindSel',  s:bg0,     s:ember, '')
call s:Hi('PmenuExtra',    s:comment, s:bg1,   '')
call s:Hi('PmenuExtraSel', s:bg0,     s:ember, '')
call s:Hi('PmenuSbar',     '',        s:bg2,   '')
call s:Hi('PmenuThumb',    '',        s:bg4,   '')
call s:Hi('WildMenu',      s:bg0,     s:ember, 'bold')

" ---------------------------------------------------------------------------
" Status line, tabs and window separators
" ---------------------------------------------------------------------------

call s:Hi('StatusLine',   s:fg_dim, s:bg2, '')
call s:Hi('StatusLineNC', s:gutter, s:bg1, '')

call s:Hi('TabLine',      s:comment, s:bg1, '')
call s:Hi('TabLineFill',  '',        s:bg1, '')
call s:Hi('TabLineSel',   s:fg,      s:bg0, 'bold')

call s:Hi('WinBar',       s:fg_dim, s:bg0, '')
call s:Hi('WinBarNC',     s:gutter, s:bg0, '')
call s:Hi('WinSeparator', s:bg3,    s:bg0, '')
call s:Hi('VertSplit',    s:bg3,    s:bg0, '')

" ---------------------------------------------------------------------------
" Messages and miscellaneous editor elements
" ---------------------------------------------------------------------------

call s:Hi('ModeMsg',      s:ember,   '', 'bold')
call s:Hi('MoreMsg',      s:info,    '', '')
call s:Hi('Question',     s:info,    '', '')
call s:Hi('ErrorMsg',     s:error,   '', 'bold')
call s:Hi('WarningMsg',   s:warn,    '', '')
call s:Hi('MsgArea',      s:fg_dim,  s:bg0, '')
call s:Hi('MsgSeparator', s:bg3,     s:bg0, '')

call s:Hi('NonText',      s:bg4,     '', '')
call s:Hi('Whitespace',   s:bg3,     '', '')
call s:Hi('SpecialKey',   s:bg4,     '', '')
call s:Hi('EndOfBuffer',  s:bg1,     s:bg0, '')
call s:Hi('Conceal',      s:comment, '', '')
call s:Hi('Directory',    s:frost,   '', '')
call s:Hi('Title',        s:ember,   '', 'bold')

" ---------------------------------------------------------------------------
" Quickfix
" ---------------------------------------------------------------------------

call s:Hi('QuickFixLine', '',       s:bg2, 'bold')
call s:Hi('qfLineNr',     s:gutter, '',    '')
call s:Hi('qfFileName',   s:frost,  '',    '')

" ---------------------------------------------------------------------------
" Diff
" ---------------------------------------------------------------------------

call s:Hi('DiffAdd',      '',        s:add,    '')
call s:Hi('DiffDelete',   '',        s:delete, '')
call s:Hi('DiffChange',   '',        s:change, '')
call s:Hi('DiffText',     s:fg,      s:bg3,    'bold')

call s:Hi('diffAdded',     s:ok,      '', '')
call s:Hi('diffRemoved',   s:error,   '', '')
call s:Hi('diffChanged',   s:info,    '', '')
call s:Hi('diffOldFile',   s:warn,    '', '')
call s:Hi('diffNewFile',   s:ok,      '', '')
call s:Hi('diffFile',      s:frost,   '', '')
call s:Hi('diffLine',      s:comment, '', '')
call s:Hi('diffIndexLine', s:comment, '', '')

" ---------------------------------------------------------------------------
" Spell checking
" ---------------------------------------------------------------------------

execute 'highlight SpellBad'
            \ . ' gui=undercurl guisp=' . s:error
            \ . ' cterm=underline'

execute 'highlight SpellCap'
            \ . ' gui=undercurl guisp=' . s:warn
            \ . ' cterm=underline'

execute 'highlight SpellLocal'
            \ . ' gui=undercurl guisp=' . s:info
            \ . ' cterm=underline'

execute 'highlight SpellRare'
            \ . ' gui=undercurl guisp=' . s:hint
            \ . ' cterm=underline'

" ---------------------------------------------------------------------------
" Traditional Vim syntax groups
" ---------------------------------------------------------------------------

call s:Hi('Comment',        s:comment, '', 'italic')
call s:Hi('SpecialComment', s:comment, '', 'italic')

" Literal values
call s:Hi('Constant',       s:sap, '', '')
call s:Hi('String',         s:sap, '', '')
call s:Hi('Character',      s:sap, '', '')
call s:Hi('Number',         s:sap, '', '')
call s:Hi('Float',          s:sap, '', '')
call s:Hi('Boolean',        s:sap, '', '')

" Identifiers and calls
call s:Hi('Identifier',     s:fg,    '', '')
call s:Hi('Function',       s:brass, '', '')

" Keywords and control flow
call s:Hi('Statement',      s:cinder, '', '')
call s:Hi('Conditional',    s:cinder, '', '')
call s:Hi('Repeat',         s:cinder, '', '')
call s:Hi('Label',          s:cinder, '', '')
call s:Hi('Keyword',        s:cinder, '', '')
call s:Hi('Exception',      s:cinder, '', '')
call s:Hi('Operator',       s:fg_dim, '', '')

" Preprocessor
call s:Hi('PreProc',        s:cinder, '', '')
call s:Hi('Include',        s:cinder, '', '')
call s:Hi('Define',         s:cinder, '', '')
call s:Hi('Macro',          s:ember,  '', '')
call s:Hi('PreCondit',      s:cinder, '', '')

" Types
call s:Hi('Type',           s:frost,  '', '')
call s:Hi('StorageClass',   s:cinder, '', '')
call s:Hi('Structure',      s:frost,  '', '')
call s:Hi('Typedef',        s:frost,  '', '')

" Special tokens
call s:Hi('Special',        s:ember,  '', '')
call s:Hi('SpecialChar',    s:ember,  '', '')
call s:Hi('Tag',            s:cinder, '', '')
call s:Hi('Delimiter',      s:fg_dim, '', '')
call s:Hi('Debug',          s:error,  '', '')

call s:Hi('Underlined',     s:frost, '', 'underline')
call s:Hi('Bold',           '',      '', 'bold')
call s:Hi('Italic',         '',      '', 'italic')
call s:Hi('Ignore',         s:gutter, '', '')
call s:Hi('Error',          s:error,  '', '')
call s:Hi('Todo',           s:bg0,    s:warn, 'bold')

" ---------------------------------------------------------------------------
" Common language-specific legacy groups
" ---------------------------------------------------------------------------

" C and C++
call s:Link('cType',              'Type')
call s:Link('cStorageClass',      'StorageClass')
call s:Link('cStructure',         'Structure')
call s:Link('cTypedef',           'Typedef')
call s:Link('cConstant',          'Constant')
call s:Link('cString',            'String')
call s:Link('cCharacter',         'Character')
call s:Link('cNumber',            'Number')
call s:Link('cFloat',             'Float')
call s:Link('cComment',           'Comment')
call s:Link('cCommentL',          'Comment')
call s:Link('cConditional',       'Conditional')
call s:Link('cRepeat',            'Repeat')
call s:Link('cStatement',         'Statement')
call s:Link('cOperator',          'Operator')
call s:Link('cPreCondit',         'PreCondit')
call s:Link('cInclude',           'Include')
call s:Link('cDefine',            'Define')
call s:Link('cPreProc',           'PreProc')
call s:Link('cSpecial',           'SpecialChar')

" CMake
call s:Link('cmakeCommand',       'Function')
call s:Link('cmakeCommandArgs',   'Identifier')
call s:Link('cmakeVariable',      'Identifier')
call s:Link('cmakeEnvironment',   'Identifier')
call s:Link('cmakeString',        'String')
call s:Link('cmakeComment',       'Comment')

" Python
call s:Link('pythonStatement',     'Statement')
call s:Link('pythonConditional',   'Conditional')
call s:Link('pythonRepeat',        'Repeat')
call s:Link('pythonException',     'Exception')
call s:Link('pythonFunction',      'Function')
call s:Link('pythonDecorator',     'Macro')
call s:Link('pythonDecoratorName', 'Macro')
call s:Link('pythonBuiltin',       'Type')
call s:Link('pythonString',        'String')
call s:Link('pythonNumber',        'Number')
call s:Link('pythonBoolean',       'Boolean')
call s:Link('pythonComment',       'Comment')
call s:Link('pythonOperator',      'Operator')

" Vimscript
call s:Link('vimCommand',          'Statement')
call s:Link('vimFunction',         'Function')
call s:Link('vimFuncName',         'Function')
call s:Link('vimUserFunc',         'Function')
call s:Link('vimVar',              'Identifier')
call s:Link('vimLet',              'Keyword')
call s:Link('vimOption',           'Type')
call s:Link('vimString',           'String')
call s:Link('vimNumber',           'Number')
call s:Link('vimComment',          'Comment')
call s:Link('vimOper',             'Operator')
call s:Link('vimNotation',         'Special')

" Shell
call s:Link('shStatement',         'Statement')
call s:Link('shConditional',       'Conditional')
call s:Link('shLoop',              'Repeat')
call s:Link('shFunction',          'Function')
call s:Link('shVariable',          'Identifier')
call s:Link('shDeref',             'Identifier')
call s:Link('shString',            'String')
call s:Link('shNumber',            'Number')
call s:Link('shComment',           'Comment')
call s:Link('shOperator',          'Operator')

" JSON
call s:Hi('jsonKeyword',          s:ember, '', '')
call s:Link('jsonString',         'String')
call s:Link('jsonNumber',         'Number')
call s:Link('jsonBoolean',        'Boolean')
call s:Link('jsonNull',           'Constant')
call s:Link('jsonQuote',          'Delimiter')
call s:Link('jsonBraces',         'Delimiter')
call s:Link('jsonBrackets',       'Delimiter')

" JavaScript
call s:Link('javaScriptFunction',    'Keyword')
call s:Link('javaScriptIdentifier',  'Identifier')
call s:Link('javaScriptMember',      'Identifier')
call s:Link('javaScriptStatement',   'Statement')
call s:Link('javaScriptConditional', 'Conditional')
call s:Link('javaScriptRepeat',      'Repeat')
call s:Link('javaScriptOperator',    'Operator')
call s:Link('javaScriptStringS',     'String')
call s:Link('javaScriptStringD',     'String')
call s:Link('javaScriptNumber',      'Number')
call s:Link('javaScriptBoolean',     'Boolean')
call s:Link('javaScriptComment',     'Comment')

" HTML
call s:Hi('htmlTag',       s:fg_dim, '', '')
call s:Hi('htmlEndTag',    s:fg_dim, '', '')
call s:Hi('htmlTagName',   s:cinder, '', '')
call s:Hi('htmlArg',       s:ember,  '', '')
call s:Link('htmlString',  'String')
call s:Link('htmlComment', 'Comment')
call s:Link('htmlTitle',   'Title')

" CSS
call s:Hi('cssTagName',       s:cinder, '', '')
call s:Hi('cssClassName',     s:frost,  '', '')
call s:Hi('cssIdentifier',    s:frost,  '', '')
call s:Hi('cssProp',          s:ember,  '', '')
call s:Hi('cssAttr',          s:sap,    '', '')
call s:Link('cssStringQ',     'String')
call s:Link('cssStringQQ',    'String')
call s:Link('cssComment',     'Comment')
call s:Link('cssBraces',      'Delimiter')
call s:Link('cssNoise',       'Delimiter')

" ---------------------------------------------------------------------------
" Markdown and help
" ---------------------------------------------------------------------------

call s:Hi('markdownH1',        s:ember,   '', 'bold')
call s:Hi('markdownH2',        s:brass,   '', 'bold')
call s:Hi('markdownH3',        s:frost,   '', 'bold')
call s:Hi('markdownH4',        s:sap,     '', 'bold')
call s:Hi('markdownH5',        s:cinder,  '', 'bold')
call s:Hi('markdownH6',        s:fg_dim,  '', 'bold')

call s:Hi('markdownHeadingDelimiter', s:fg_dim, '', '')
call s:Hi('markdownCode',             s:sap,    '', '')
call s:Hi('markdownCodeBlock',        s:sap,    '', '')
call s:Hi('markdownCodeDelimiter',    s:ember,  '', '')
call s:Hi('markdownLinkText',         s:frost,  '', 'underline')
call s:Hi('markdownUrl',              s:comment, '', 'underline')
call s:Hi('markdownBlockquote',       s:comment, '', 'italic')
call s:Hi('markdownListMarker',       s:ember,   '', '')
call s:Hi('markdownRule',             s:bg4,     '', '')

call s:Hi('helpHyperTextJump', s:frost, '', 'underline')
call s:Hi('helpCommand',       s:brass, '', '')
call s:Hi('helpExample',       s:sap,   '', '')
call s:Hi('helpHeadline',      s:ember, '', 'bold')
call s:Hi('helpSectionDelim',  s:bg4,   '', '')

" ---------------------------------------------------------------------------
" Common plugin groups
" ---------------------------------------------------------------------------

" GitGutter
call s:Hi('GitGutterAdd',          s:ok,    s:bg0, '')
call s:Hi('GitGutterChange',       s:info,  s:bg0, '')
call s:Hi('GitGutterDelete',       s:error, s:bg0, '')
call s:Hi('GitGutterChangeDelete', s:warn,  s:bg0, '')

" Signify
call s:Hi('SignifySignAdd',        s:ok,    s:bg0, '')
call s:Hi('SignifySignChange',     s:info,  s:bg0, '')
call s:Hi('SignifySignDelete',     s:error, s:bg0, '')

" ALE
call s:Hi('ALEErrorSign',          s:error, s:bg0, '')
call s:Hi('ALEWarningSign',        s:warn,  s:bg0, '')
call s:Hi('ALEInfoSign',           s:info,  s:bg0, '')

" netrw
call s:Hi('netrwDir',              s:frost,  '', 'bold')
call s:Hi('netrwClassify',         s:ember,  '', '')
call s:Hi('netrwExe',              s:sap,    '', '')
call s:Hi('netrwLink',             s:info,   '', '')
call s:Hi('netrwSymLink',          s:info,   '', '')
call s:Hi('netrwTreeBar',          s:bg4,    '', '')
call s:Hi('netrwPlain',            s:fg,     '', '')
call s:Hi('netrwComment',          s:comment, '', 'italic')

" ---------------------------------------------------------------------------
" Terminal ANSI palette
" ---------------------------------------------------------------------------

let g:terminal_ansi_colors = [
            \ s:bg1,
            \ s:cinder,
            \ s:sap,
            \ s:brass,
            \ s:info,
            \ s:potassium,
            \ s:frost,
            \ s:fg_dim,
            \ s:comment,
            \ s:error,
            \ s:ok,
            \ s:warn,
            \ s:info_bright,
            \ s:potassium_bright,
            \ s:hint,
            \ s:fg
            \ ]

" ---------------------------------------------------------------------------
" Cursor shape
"
" The highlight colors below work in gVim. A terminal may control its own
" cursor color, although Vim can still request supported cursor shapes.
" ---------------------------------------------------------------------------

if exists('+guicursor')
    set guicursor=
    set guicursor=n-v-c:block-Cursor
    set guicursor+=i-ci:ver100-CursorIM
    set guicursor+=r-cr:hor20-Cursor
    set guicursor+=o:hor50-Cursor
    set guicursor+=a:blinkon0
endif

" ---------------------------------------------------------------------------
" Cleanup
" ---------------------------------------------------------------------------

delfunction s:Hi
delfunction s:Link

unlet s:bg_deep
unlet s:bg0
unlet s:bg1
unlet s:bg2
unlet s:bg3
unlet s:bg4
unlet s:bg5

unlet s:fg
unlet s:fg_dim
unlet s:comment
unlet s:gutter

unlet s:brass
unlet s:ember
unlet s:sap
unlet s:cinder
unlet s:frost

unlet s:error
unlet s:warn
unlet s:ok
unlet s:hint
unlet s:info

unlet s:visual
unlet s:add
unlet s:delete
unlet s:change

unlet s:potassium
unlet s:potassium_bright
unlet s:info_bright
