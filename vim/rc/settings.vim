set encoding=utf-8
set fileencoding=utf-8

set number
set relativenumber
set hidden
set splitright
set splitbelow
set tabstop=2
set softtabstop=2
set shiftwidth=2
set expandtab
set laststatus=2
set noshowmode
set completeopt-=preview

if has('persistent_undo')
  if isdirectory($HOME . '/.vim/undo')
    set undofile
    let &undodir = $HOME . '/.vim/undo'
  endif
endif
