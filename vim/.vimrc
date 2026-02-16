set nocompatible
scriptencoding utf-8
filetype off

let s:vimrc_realpath = resolve(expand('<sfile>:p'))
let g:dotfiles_vim_dir = fnamemodify(s:vimrc_realpath, ':h')

function! s:SourceDotfile(relative_path) abort
  let l:path = g:dotfiles_vim_dir . '/' . a:relative_path
  if filereadable(l:path)
    execute 'source' fnameescape(l:path)
    return
  endif
  echomsg 'warn: missing vim config file: ' . l:path
endfunction

call s:SourceDotfile('rc/settings.vim')
call s:SourceDotfile('rc/keymaps.vim')
call s:SourceDotfile('rc/local.vim')

filetype plugin indent on

unlet s:vimrc_realpath
" delfunction is only valid if the function exists
if exists('*s:SourceDotfile')
  delfunction s:SourceDotfile
endif
