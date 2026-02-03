" ==========================================
" Air-gapped Vim config for Python + Ansible
" - No plugins required
" - Uses grep (no ripgrep)
" - Uses ctags for jump-to-definition
" ==========================================

set nocompatible
set encoding=utf-8

" ----- UI / usability -----
set number
set relativenumber
set cursorline
set signcolumn=yes
set colorcolumn=100
set hidden
set splitbelow
set splitright
set backspace=indent,eol,start
set updatetime=300
set timeoutlen=400

" Mouse if your terminal supports it (safe)
set mouse=a

" ----- Search -----
set ignorecase
set smartcase
set incsearch
set hlsearch

" ----- Indentation (global defaults; filetypes override below) -----
set expandtab
set shiftwidth=4
set tabstop=4
set softtabstop=4
set autoindent
set smartindent

" ----- Enable filetype plugins/indent + syntax -----
filetype plugin indent on
syntax on

" ----- Leader -----
let mapleader=" "

" Clear search highlight
nnoremap <leader>h :nohlsearch<CR>

" Save / Quit
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>

" ----- Built-in file explorer (netrw) -----
" Vertical explorer like a tree pane
nnoremap <leader>e :Vexplore<CR>

" ----- Window navigation (Neovim-ish) -----
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Resize splits
nnoremap <leader><left>  :vertical resize -5<CR>
nnoremap <leader><right> :vertical resize +5<CR>
nnoremap <leader><up>    :resize +2<CR>
nnoremap <leader><down>  :resize -2<CR>

" ----- Buffers (file switching) -----
nnoremap <leader>bn :bnext<CR>
nnoremap <leader>bp :bprevious<CR>
nnoremap <leader>bd :bdelete<CR>
nnoremap <leader>bl :ls<CR>

" ----- Quickfix shortcuts (IDE-like errors/results panel) -----
nnoremap <leader>co :copen<CR>
nnoremap <leader>cc :cclose<CR>
nnoremap <leader>cn :cnext<CR>
nnoremap <leader>cp :cprev<CR>

" ==========================================
" Project search (NO ripgrep) -> quickfix
" ==========================================
if executable("grep")
  " -R recursive, -n line numbers, -I ignore binaries
  " Exclude common noise dirs
  set grepprg=grep\ -RInI\ --exclude-dir=.git\ --exclude-dir=.venv\ --exclude-dir=venv\ --exclude-dir=__pycache__\ --exclude=tags
  set grepformat=%f:%l:%m
endif

" Search word under cursor in project -> quickfix
nnoremap <leader>fg :silent grep! <C-r><C-w> .<CR>:copen<CR>

" Prompted search in project -> quickfix
nnoremap <leader>fG :silent grep! <C-r>=input("Grep> ")<CR> .<CR>:copen<CR>

" ==========================================
" Tags (ctags) for jump-to-definition
" ==========================================
set tags=./tags,tags;

" Generate tags from project root
nnoremap <leader>tt :!ctags -R .<CR>

" Jump to definition / back (also available as Ctrl-] and Ctrl-t)
nnoremap <leader>jd <C-]>
nnoremap <leader>jb <C-t>

" ==========================================
" Language-specific settings
" ==========================================

" Python: 4 spaces, nice folding
autocmd FileType python setlocal expandtab shiftwidth=4 tabstop=4 softtabstop=4
autocmd FileType python setlocal textwidth=100
autocmd FileType python setlocal foldmethod=indent foldlevel=99

" YAML: 2 spaces (includes most Ansible files)
autocmd FileType yaml setlocal expandtab shiftwidth=2 tabstop=2 softtabstop=2

" Heuristics for common Ansible paths (still YAML but enforces 2 spaces)
autocmd BufNewFile,BufRead */playbooks/*.yml,*/playbooks/*.yaml setlocal shiftwidth=2 tabstop=2 softtabstop=2
autocmd BufNewFile,BufRead */roles/*/tasks/*.yml,*/roles/*/tasks/*.yaml setlocal shiftwidth=2 tabstop=2 softtabstop=2
autocmd BufNewFile,BufRead */roles/*/handlers/*.yml,*/roles/*/handlers/*.yaml setlocal shiftwidth=2 tabstop=2 softtabstop=2
autocmd BufNewFile,BufRead */group_vars/*.yml,*/group_vars/*.yaml setlocal shiftwidth=2 tabstop=2 softtabstop=2
autocmd BufNewFile,BufRead */host_vars/*.yml,*/host_vars/*.yaml setlocal shiftwidth=2 tabstop=2 softtabstop=2

" ==========================================
" Run / lint / test helpers (optional)
" ==========================================

" Run current Python file
nnoremap <leader>rp :w<CR>:!python3 %<CR>

" Run pytest (if installed)
nnoremap <leader>rt :w<CR>:!pytest -q<CR>

" Python format with black if installed
nnoremap <leader>rf :w<CR>:call RunBlack()<CR>
function! RunBlack()
  if executable("black")
    execute "!black " . shellescape(expand("%"))
    edit
  else
    echo "black not found"
  endif
endfunction

" Python lint: prefer ruff, fall back to flake8, then pylint
nnoremap <leader>rl :w<CR>:call RunPyLint()<CR>
function! RunPyLint()
  if executable("ruff")
    execute "!ruff check " . shellescape(expand("%"))
  elseif executable("flake8")
    execute "!flake8 " . shellescape(expand("%"))
  elseif executable("pylint")
    execute "!pylint " . shellescape(expand("%"))
  else
    echo "No ruff/flake8/pylint found"
  endif
endfunction

" YAML / Ansible lint (if installed)
nnoremap <leader>ay :w<CR>:call RunYamlLint()<CR>
function! RunYamlLint()
  if executable("yamllint")
    execute "!yamllint " . shellescape(expand("%"))
  else
    echo "yamllint not found"
  endif
endfunction

nnoremap <leader>al :w<CR>:call RunAnsibleLint()<CR>
function! RunAnsibleLint()
  if executable("ansible-lint")
    execute "!ansible-lint " . shellescape(expand("%"))
  else
    echo "ansible-lint not found"
  endif
endfunction
