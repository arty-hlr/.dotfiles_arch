" Plugins are managed by vim-plug (https://github.com/junegunn/vim-plug)
" Install/update with :PlugInstall / :PlugUpdate
call plug#begin('~/.vim/plugged')

Plug 'tmhedberg/SimpylFold'
Plug 'vim-scripts/indentpython.vim'
Plug 'neoclide/coc.nvim', { 'branch': 'release' }
Plug 'nvie/vim-flake8'
Plug 'jnurmine/Zenburn'
Plug 'scrooloose/nerdtree'
Plug 'Xuyuanp/nerdtree-git-plugin'
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-eunuch'
Plug 'tpope/vim-obsession'
Plug 'tpope/vim-unimpaired'
Plug 'djoshea/vim-autoread'
Plug 'jlanzarotta/bufexplorer'
Plug 'JamshedVesuna/vim-markdown-preview'

call plug#end()
filetype plugin indent on

"let python_highlight_all=1
syntax on

set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4

set noswapfile

set encoding=utf-8
filetype on
set nu
set ruler
set mouse=a
set listchars=tab:\|\

"split navigations
nnoremap <C-J> <C-W><C-J>
nnoremap <C-K> <C-W><C-K>
nnoremap <C-L> <C-W><C-L>
nnoremap <C-H> <C-W><C-H>
" Enable folding
set foldmethod=indent
set foldlevel=99
" Enable folding with the spacebar
nnoremap <space> za
" Enable yanking/pasting to/from clipboard
vnoremap <C-y> "yy <BAR> :call system('xclip -sel c', @y)<CR>
" noremap <C-p> :r !xclip -o -sel clipboard<CR>o<ESC>
" inoremap <C-p> <C-r>= system('xclip -o -sel c')<CR>

" NERDtree toggle
nnoremap <C-\> :NERDTreeToggle<CR>

" nerdtree git plugin
let g:NERDTreeGitStatusIndicatorMapCustom = {
                \ 'Modified'  :'*',
                \ 'Staged'    :'+',
                \ 'Untracked' :'-',
                \ 'Renamed'   :'$',
                \ 'Unmerged'  :'═',
                \ 'Deleted'   :'X',
                \ 'Dirty'     :'~',
                \ 'Ignored'   :'0',
                \ 'Clean'     :'k',
                \ 'Unknown'   :'?',
                \ }

" fugitive
nnoremap <leader>g :Git<CR>

let vim_markdown_preview_browser='chromium'
let vim_markdown_preview_github=1
let vim_markdown_preview_use_xdg_open=1

" coc.nvim — LSP diagnostics, completion, go-to-definition
" Extensions auto-install on first launch; add more with :CocInstall <name>
let g:coc_global_extensions = ['coc-pyright', 'coc-sh', 'coc-json', 'coc-clangd', 'coc-rust-analyzer', 'coc-yaml', 'coc-json']
set nobackup
set nowritebackup
set updatetime=300
set signcolumn=yes

function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1] =~# '\s'
endfunction

" Trigger completion with Tab and navigate the completion menu
inoremap <silent><expr> <TAB>
      \ coc#pum#visible() ? coc#pum#next(1) :
      \ CheckBackspace() ? "\<Tab>" :
      \ coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"

" Diagnostics and code navigation
nmap <silent> [c <Plug>(coc-diagnostic-prev)
nmap <silent> ]c <Plug>(coc-diagnostic-next)
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)
nmap <leader>rn <Plug>(coc-rename)

" highlight colors
highlight CocFloating ctermbg=Black
highlight CocMenuSel ctermbg=DarkBlue
highlight CocMenuSel ctermfg=Green
highlight SignColumn ctermbg=Black
highlight CocInlayHint ctermbg=Black
