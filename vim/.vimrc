" Uramix — One Dark for Vim
set nocompatible
syntax on
set termguicolors
set background=dark
set number
set relativenumber
set cursorline
set scrolloff=8
set signcolumn=yes
set showmatch
set incsearch
set hlsearch
set ignorecase
set smartcase
set tabstop=4
set shiftwidth=4
set expandtab
set smartindent
set autoindent
set wrap
set linebreak
set mouse=a
set encoding=utf-8
set fileencoding=utf-8
set laststatus=2
set ruler
set wildmenu
set wildmode=longest:full,full
set updatetime=300
set ttimeoutlen=10
set noshowmode

" One Dark palette
let s:bg       = '#1e1f21'
let s:fg       = '#abb2bf'
let s:red      = '#e06c75'
let s:green    = '#98c379'
let s:yellow   = '#e5c07b'
let s:blue     = '#61afef'
let s:magenta  = '#c678dd'
let s:cyan     = '#56b6c2'
let s:gutter   = '#5c6370'
let s:comment  = '#5c6370'
let s:selection= '#3e4452'
let s:line     = '#2c313a'
let s:orange   = '#d19a66'

exe 'hi Normal       guifg='.s:fg.' guibg='.s:bg
exe 'hi CursorLine   guibg='.s:line.' cterm=NONE'
exe 'hi CursorLineNr guifg='.s:fg.' guibg='.s:line.' gui=bold'
exe 'hi LineNr       guifg='.s:gutter.' guibg='.s:bg
exe 'hi SignColumn   guibg='.s:bg
exe 'hi VertSplit    guifg='.s:selection.' guibg='.s:bg
exe 'hi StatusLine   guifg='.s:fg.' guibg=#21252b gui=NONE'
exe 'hi StatusLineNC guifg='.s:gutter.' guibg=#21252b gui=NONE'
exe 'hi Pmenu        guifg='.s:fg.' guibg=#21252b'
exe 'hi PmenuSel     guifg='.s:fg.' guibg='.s:selection
exe 'hi PmenuSbar    guibg=#21252b'
exe 'hi PmenuThumb   guibg='.s:selection
exe 'hi Visual       guibg='.s:selection
exe 'hi Search       guifg='.s:bg.' guibg='.s:yellow
exe 'hi IncSearch    guifg='.s:bg.' guibg='.s:blue
exe 'hi MatchParen   guifg='.s:blue.' guibg='.s:selection.' gui=bold'
exe 'hi NonText      guifg='.s:selection
exe 'hi SpecialKey   guifg='.s:selection
exe 'hi TabLine      guifg='.s:gutter.' guibg=#21252b gui=NONE'
exe 'hi TabLineFill  guibg=#21252b'
exe 'hi TabLineSel   guifg='.s:fg.' guibg='.s:bg.' gui=bold'
exe 'hi WildMenu     guifg='.s:bg.' guibg='.s:blue

" Syntax
exe 'hi Comment      guifg='.s:comment.' gui=italic'
exe 'hi String       guifg='.s:green
exe 'hi Character    guifg='.s:green
exe 'hi Number       guifg='.s:orange
exe 'hi Float        guifg='.s:orange
exe 'hi Boolean      guifg='.s:orange
exe 'hi Constant     guifg='.s:orange
exe 'hi Identifier   guifg='.s:red
exe 'hi Function     guifg='.s:blue
exe 'hi Statement    guifg='.s:magenta
exe 'hi Conditional  guifg='.s:magenta
exe 'hi Repeat       guifg='.s:magenta
exe 'hi Operator     guifg='.s:magenta
exe 'hi Keyword      guifg='.s:magenta
exe 'hi Exception    guifg='.s:magenta
exe 'hi PreProc      guifg='.s:yellow
exe 'hi Include      guifg='.s:magenta
exe 'hi Define       guifg='.s:magenta
exe 'hi Macro        guifg='.s:magenta
exe 'hi Type         guifg='.s:yellow
exe 'hi StorageClass guifg='.s:magenta
exe 'hi Structure    guifg='.s:yellow
exe 'hi Typedef      guifg='.s:yellow
exe 'hi Special      guifg='.s:cyan
exe 'hi SpecialChar  guifg='.s:cyan
exe 'hi Tag          guifg='.s:red
exe 'hi Delimiter    guifg='.s:fg
exe 'hi Title        guifg='.s:blue.' gui=bold'
exe 'hi Todo         guifg='.s:magenta.' guibg=NONE gui=bold'
exe 'hi Error        guifg='.s:red.' guibg=NONE gui=bold'
exe 'hi ErrorMsg     guifg='.s:red.' guibg=NONE'
exe 'hi WarningMsg   guifg='.s:yellow
exe 'hi Directory    guifg='.s:blue
exe 'hi DiffAdd      guifg='.s:green.' guibg=#2a3429'
exe 'hi DiffChange   guifg='.s:yellow.' guibg=#2a2d25'
exe 'hi DiffDelete   guifg='.s:red.' guibg=#3c2729'
exe 'hi DiffText     guifg='.s:yellow.' guibg=#3a3425 gui=bold'
exe 'hi FoldColumn   guifg='.s:gutter.' guibg='.s:bg
exe 'hi Folded       guifg='.s:comment.' guibg=#2c313a'

" Statusline
set statusline=
set statusline+=%#StatusLine#
set statusline+=\ %f
set statusline+=\ %m%r
set statusline+=%=
set statusline+=%y
set statusline+=\ %l:%c
set statusline+=\ %p%%\
