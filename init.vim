let mapleader="\<space>"

"""""" START OF PLUG CONFIGURATION """"""""""""""""""""""""
" Loads vim-plug.
if empty(glob("~/.local/share/nvim/site/autoload/plug.vim"))
  execute '!curl -fLo ~/.local/share/nvim/site/autoload/plug.vim --create-dirs
    \ https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
endif

" :PlugInstall, :PlugClean
call plug#begin()
Plug 'christoomey/vim-tmux-navigator'  " <ctrl-hjkl> for splits and panes
Plug 'dyng/ctrlsf.vim'                 " Wrapper around Ack
Plug 'elubow/cql-vim'                  " CQL syntax
Plug 'epeli/slimux'                    " Sends lines to tmux panes
Plug 'farmergreg/vim-lastplace'        " Restores last cursor position
Plug 'flazz/vim-colorschemes'          " Additional colorschemes
Plug 'junegunn/fzf.vim'                " Integration with fzf.
Plug 'lervag/vimtex'                   " Latex, <leader>l mappings
Plug 'majutsushi/tagbar'               " Tags for code summary
Plug 'mhinz/vim-signify'               " Diff signs.
Plug 'motus/pig.vim'                   " Pig syntax
Plug 'NLKNguyen/papercolor-theme'      " PaperColor colorscheme
Plug 'tpope/vim-fugitive'              " Github
Plug 'vim-airline/vim-airline'         " Status line
Plug 'vim-airline/vim-airline-themes'  " Status line theme
Plug 'vim-scripts/LargeFile'           " Disables features for large files
Plug 'Julian/lean.nvim'
Plug 'neovim/nvim-lspconfig'

call plug#end()
"""""" END OF PLUG CONFIGURATION """""""""""""""
" Background
set bg=light
colorscheme PaperColor

set ts=2
set sw=2
set softtabstop=-1
set expandtab
augroup style
  autocmd!
  au FileType make setlocal noexpandtab
  au FileType go setlocal noexpandtab ts=2 sw=2
  au FileType python setlocal ts=2 sts=2 sw=2 expandtab ff=unix
  au FileType text setlocal syntax=conf
augroup END

" Highlight long lines.
augroup highlight_max_length
  autocmd!
  autocmd BufEnter,FileType * let &l:colorcolumn = get(
        \ {'scala': '120', 'c': '80', 'cpp': '80', 'python': '80'},
        \ &filetype, '')
augroup END

" Searching
set ignorecase
set smartcase
set incsearch
set hlsearch

" Display
set number
set ruler
set textwidth=80

" Enable copying
set clipboard+=unnamedplus

" Dictates where split windows appear.
set splitright
set splitbelow

" Preserve undo history.
set undofile

" Folding
set foldmethod=syntax
set foldnestmax=10
set nofoldenable
set foldlevel=2

"""""""" START OF CUSTOM SHORTCUTS """"""""""""""""""""""
" Adds new file in the same directory as current file.
nnoremap <leader>e :e <C-R>=expand("%:p:h") . "/" <CR>

" Window diff
nnoremap <leader>d :windo diffthis<CR>
nnoremap <leader>dw :set diffopt+=iwhite<CR>
nnoremap <leader>du :diffupdate<CR>

" Sync file if modified outside of vim.
augroup file_updates
  autocmd!
  autocmd FocusGained,BufEnter,CursorHold * checktime
  autocmd BufWritePost * if &diff | diffupdate | endif
augroup END

" Allows code navigation when { appears at the end of a line.
augroup cpp_navigation
  autocmd!
  autocmd FileType c,cpp nnoremap <buffer> ]] :call search('^\(\w.*\)\?{', 'W')<CR>
  autocmd FileType c,cpp nnoremap <buffer> [[ :call search('^\(\w.*\)\?{', 'bW')<CR>
  autocmd FileType c,cpp nnoremap <buffer> ][ :call search('^}', 'W')<CR>
  autocmd FileType c,cpp nnoremap <buffer> [] :call search('^}', 'bW')<CR>
augroup END
"""""""" END OF CUSTOM SHORTCUTS """"""""""""""""""""""

"""""""" START OF FUNCTIONS  """""""""""""""""""""""""
" Sets up diff with a wider screen.
function! DiffSetup()
  if &diff
    windo setlocal foldcolumn=0 number
    wincmd =
  endif
endfunction

augroup diff_setup
  autocmd!
  autocmd VimEnter * call DiffSetup()
augroup END

" Highlights all instances of word under cursor, when idle.
" Type z/ to toggle highlighting on/off.
function! AutoHighlightToggle()
  let @/ = ''
  if exists('#auto_highlight')
    au! auto_highlight
    augroup! auto_highlight
    setl updatetime=4000
    echo 'Highlight current word: off'
    return 0
  else
    augroup auto_highlight
      au!
      au CursorHold * let @/ = '\V\<'.escape(expand('<cword>'), '\').'\>'
    augroup end
    setl updatetime=500
    echo 'Highlight current word: ON'
    return 1
  endif
endfunction

nnoremap z/ :if AutoHighlightToggle()<Bar>set hls<Bar>endif<CR>

" Trims trailing whitespace.
function! TrimWhitespace()
  let l:view = winsaveview()
  keeppatterns %s/\s\+$//e
  call winrestview(l:view)
endfunction

command! TrimWhitespace call TrimWhitespace()
nnoremap <leader>ws <cmd>TrimWhitespace<CR>

"""""""" START OF PLUGIN SETTINGS """""""""""""""""
" Uses ripgrep if available.
if executable('rg')
  " Use rg over grep.
  set grepprg=rg\ --vimgrep\ --no-heading\ --smart-case
endif

" FZF.
set rtp+=~/.fzf
if filereadable('WORKSPACE') && exists('g:g3_directories')
  let $FZF_DEFAULT_COMMAND = join(map(copy(g:g3_directories),
        \ '''rg --files '' . shellescape(v:val)'), ' ; ')
elseif executable('rg')
  let $FZF_DEFAULT_COMMAND = 'rg --files'
endif
let $FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
nnoremap <leader>f :Files <CR>
nnoremap <leader>fb :Buffers <CR>
nnoremap <leader>b :Buffers <CR>

" CtrlSF.
nmap <leader>s <Plug>CtrlSFPrompt -R 
nmap <leader>sw <Plug>CtrlSFCwordPath<CR>
nnoremap <leader>ss :CtrlSFToggle<CR>
let g:ctrlsf_indent=2
let g:ctrlsf_ignore_dir = ['blaze-bin', 'blaze-genfiles', 'blaze-google3',
                           \'blaze-out', 'blaze-testlogs']
let g:ctrlsf_search_mode = 'async'
let g:ctrlsf_default_root = 'cwd'
let g:ctrlsf_position = 'bottom'

" Slimux shortcuts.
nnoremap <leader>t :SlimuxREPLSendLine<CR>
vnoremap <leader>t :SlimuxREPLSendSelection<CR>

" Enables airline all the time.
set laststatus=2
let g:airline_theme='papercolor'
let g:airline#extensions#hunks#enabled = 0

" Git gutter shortcuts.
nnoremap <leader>ga :Git add %:p<CR><CR>
nnoremap <leader>gs :Git<CR>

" Signify.
let g:signify_skip = {'vcs': {'allow': ['git', 'hg']}}
let g:signify_against_master = 0
let g:signify_vcs_cmds = {
      \ 'hg': 'hg diff --color=never --config aliases.diff= --nodates -U0 -- %f'
      \ }
function! SignifyMaster()
  let g:signify_against_master = !g:signify_against_master

  if g:signify_against_master
    let g:signify_vcs_cmds.hg = 'hg pdiff --color=never --config aliases.diff= --nodates -U0 -- %f'
  else
    let g:signify_vcs_cmds.hg = 'hg diff --color=never --config aliases.diff= --nodates -U0 -- %f'
  endif

  SignifyRefresh
endfunction

nnoremap <leader>hd <cmd>call SignifyMaster()<CR>

" Tagbar.
nmap <F8> :TagbarToggle<CR>
nnoremap <leader>tb :TagbarToggle<CR>
let g:tagbar_left=1

" LSP and autocompletion settings.
lua << EOF
vim.lsp.enable({'pyright', 'clangd', 'gopls'})
EOF

set autocomplete
set complete+=o
set completeopt=menu,menuone,noselect
nnoremap gd <cmd>lua vim.lsp.buf.definition()<CR>
" """"""""" END OF PLUGIN SETTINGS """"""""""""""""""""""""""""
