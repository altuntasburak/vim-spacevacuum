" Implementation of spacevacuum.vim, loaded on first use

let s:pattern = '\s\+$'

function! s:Option(name, default) abort
  return get(b:, 'spacevacuum_' . a:name, get(g:, 'spacevacuum_' . a:name, a:default))
endfunction

" Why the current buffer must not be cleaned on save, or '' if it can be
function! s:SkipReason() abort
  if &binary || !&modifiable || &buftype !=# ''
    return 'buffer is not a regular editable file'
  endif
  let l:filetypes = s:Option('exclude_filetypes', ['markdown', 'diff', 'mail'])
  for l:ft in split(&filetype, '\.')
    if index(l:filetypes, l:ft) >= 0
      return 'filetype ' . l:ft . ' is excluded'
    endif
  endfor
  let l:file = substitute(expand('%:p'), '\\', '/', 'g')
  for l:glob in s:Option('exclude_paths', [])
    if l:file =~# glob2regpat(substitute(l:glob, '\\', '/', 'g'))
      return 'path matches ' . l:glob
    endif
  endfor
  return ''
endfunction

function! s:Trim(first, last) abort
  let l:count = len(filter(getline(a:first, a:last), 'v:val =~# s:pattern'))
  if l:count > 0
    silent execute 'keeppatterns keepjumps' a:first . ',' . a:last . 's/' . s:pattern . '//e'
  endif
  return l:count
endfunction

" Delete empty lines at the end of the buffer, keeping at least one line
function! s:TrimEndLines() abort
  let l:last = line('$')
  let l:keep = l:last
  while l:keep > 1 && getline(l:keep) =~# '^\s*$'
    let l:keep -= 1
  endwhile
  if l:keep < l:last
    silent execute 'keepjumps' (l:keep + 1) . ',$delete _'
  endif
  return l:last - l:keep
endfunction

function! spacevacuum#clean(first, last, verbose) abort
  if !&modifiable
    if a:verbose
      echohl WarningMsg | echomsg 'SpaceVacuum: buffer is not modifiable' | echohl None
    endif
    return
  endif
  let l:view = winsaveview()
  let l:lines = 0
  let l:ends = 0
  " Skip the work entirely when there is nothing to clean
  if search(s:pattern, 'nw') > 0
    let l:lines = s:Trim(a:first, a:last)
  endif
  if s:Option('trim_end_lines', 0) && a:last == line('$')
    let l:ends = s:TrimEndLines()
  endif
  call winrestview(l:view)
  if a:verbose
    echomsg printf('SpaceVacuum: %d line%s cleaned%s', l:lines, l:lines == 1 ? '' : 's',
          \ l:ends ? printf(', %d empty end line%s removed', l:ends, l:ends == 1 ? '' : 's') : '')
  endif
endfunction

function! spacevacuum#on_save() abort
  if !s:Option('on_save', 0) || s:SkipReason() !=# ''
    return
  endif
  call spacevacuum#clean(1, line('$'), 0)
endfunction

" Toggle cleaning on save, for this buffer with ! or globally without it
function! spacevacuum#toggle(buffer_only) abort
  if a:buffer_only
    let b:spacevacuum_on_save = !s:Option('on_save', 0)
  else
    let g:spacevacuum_on_save = !get(g:, 'spacevacuum_on_save', 0)
    unlet! b:spacevacuum_on_save
  endif
  call spacevacuum#status()
endfunction

function! spacevacuum#status() abort
  let l:on = s:Option('on_save', 0)
  let l:scope = exists('b:spacevacuum_on_save') ? ' (this buffer)' : ''
  let l:reason = s:SkipReason()
  echomsg 'SpaceVacuum on save: ' . (l:on ? 'ON' : 'OFF') . l:scope
        \ . (l:on && l:reason !=# '' ? ', skipped here: ' . l:reason : '')
endfunction
