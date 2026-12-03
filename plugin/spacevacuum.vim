" spacevacuum.vim - remove trailing whitespace
" Maintainer: Burak Altuntaş
" License:    MIT

if exists('g:loaded_spacevacuum') || &compatible
  finish
endif
let g:loaded_spacevacuum = 1

command! -bar -range=% SpaceVacuum call spacevacuum#clean(<line1>, <line2>, 1)
command! -bar -bang SpaceVacuumToggle call spacevacuum#toggle(<bang>0)
command! -bar SpaceVacuumStatus call spacevacuum#status()

nnoremap <silent> <Plug>(SpaceVacuum) :<C-u>SpaceVacuum<CR>
xnoremap <silent> <Plug>(SpaceVacuum) :SpaceVacuum<CR>
nnoremap <silent> <Plug>(SpaceVacuumToggle) :<C-u>SpaceVacuumToggle<CR>

augroup spacevacuum
  autocmd!
  autocmd BufWritePre * call spacevacuum#on_save()
augroup END
