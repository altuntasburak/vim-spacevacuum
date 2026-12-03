" Run from the repository root: vim -Nu NONE -i NONE -es -S test/run.vim
set nocompatible
filetype on
let s:repo = fnamemodify(expand('<sfile>:p'), ':h:h')
execute 'set runtimepath^=' . fnameescape(s:repo)
runtime plugin/spacevacuum.vim

let s:tmp = resolve(tempname())
call mkdir(s:tmp . '/Drivers', 'p')
let s:dirty = ['int a;  ', "\tint b;\t", 'int c;', '   ', '']

function! s:Save(name) abort
  let l:path = s:tmp . '/' . a:name
  call writefile(s:dirty, l:path)
  execute 'edit!' fnameescape(l:path)
  write
  return readfile(l:path)
endfunction

" Off by default
call assert_equal(s:dirty, s:Save('off.c'))

" On save
let g:spacevacuum_on_save = 1
call assert_equal(['int a;', "\tint b;", 'int c;', '', ''], s:Save('on.c'))

" Excluded filetype and path
call assert_equal(s:dirty, s:Save('notes.md'))
let g:spacevacuum_exclude_paths = ['*/Drivers/*']
call assert_equal(s:dirty, s:Save('Drivers/hal.c'))

" Empty end lines
let g:spacevacuum_trim_end_lines = 1
call assert_equal(['int a;', "\tint b;", 'int c;'], s:Save('end.c'))
unlet g:spacevacuum_trim_end_lines

" Buffer toggle overrides the global setting
call writefile(s:dirty, s:tmp . '/buf.c')
execute 'edit!' fnameescape(s:tmp . '/buf.c')
SpaceVacuumToggle!
write
call assert_equal(s:dirty, readfile(s:tmp . '/buf.c'))
call assert_true(g:spacevacuum_on_save)

" Global toggle
SpaceVacuumToggle
call assert_false(g:spacevacuum_on_save)
call assert_equal(s:dirty, s:Save('toggled.c'))

" Manual command with a range keeps the cursor and the search pattern
call writefile(s:dirty, s:tmp . '/range.c')
execute 'edit!' fnameescape(s:tmp . '/range.c')
let @/ = 'keepme'
call cursor(3, 2)
2,3SpaceVacuum
call assert_equal(['int a;  ', "\tint b;", 'int c;', '   ', ''], getline(1, '$'))
call assert_equal([3, 2], [line('.'), col('.')])
call assert_equal('keepme', @/)

" Manual command works on excluded filetypes
execute 'edit!' fnameescape(s:tmp . '/notes.md')
SpaceVacuum
call assert_equal('int a;', getline(1))

" A clean file is not marked as modified
call writefile(['clean'], s:tmp . '/clean.c')
execute 'edit!' fnameescape(s:tmp . '/clean.c')
SpaceVacuum
call assert_false(&modified)

execute 'helptags' fnameescape(s:repo . '/doc')
call delete(s:repo . '/doc/tags')
call delete(s:tmp, 'rf')

if empty(v:errors)
  call writefile(['All tests passed'], '/dev/stdout')
  qall!
endif
call writefile(v:errors, '/dev/stdout')
cquit
