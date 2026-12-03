# vim-spacevacuum

Remove trailing whitespace from the current file, on demand or every time you save.

## Features

- Cleans the whole file or a selected range
- Optional cleaning on save, which you can toggle globally or per buffer
- Skips files where trailing spaces matter, such as Markdown and diffs
- Skips paths you choose, such as vendor code
- Keeps the cursor, the view and the last search pattern untouched
- No default key mappings

## Installation

With [Vundle](https://github.com/VundleVim/Vundle.vim), add this to your vimrc
and run `:PluginInstall`:

```vim
Plugin 'altuntasburak/vim-spacevacuum'
```

With [vim-plug](https://github.com/junegunn/vim-plug):

```vim
Plug 'altuntasburak/vim-spacevacuum'
```

## Usage

| Command                | What it does                                   |
|------------------------|------------------------------------------------|
| `:SpaceVacuum`         | Clean the whole file                           |
| `:'<,'>SpaceVacuum`    | Clean the selected lines                       |
| `:SpaceVacuumToggle`   | Turn cleaning on save on or off everywhere     |
| `:SpaceVacuumToggle!`  | Turn cleaning on save on or off for this file  |
| `:SpaceVacuumStatus`   | Show whether cleaning on save is on            |

Map the commands to keys if you like:

```vim
nmap <leader>w  <Plug>(SpaceVacuum)
xmap <leader>w  <Plug>(SpaceVacuum)
nmap <leader>tw <Plug>(SpaceVacuumToggle)
```

## Configuration

All options are optional.

```vim
" Clean every file before it is saved (off by default)
let g:spacevacuum_on_save = 1

" Filetypes never cleaned on save
let g:spacevacuum_exclude_filetypes = ['markdown', 'diff', 'mail']

" Paths never cleaned on save, such as vendor code
let g:spacevacuum_exclude_paths = ['*/Drivers/*', '*/Middlewares/*', '*/third_party/*']

" Also remove empty lines at the end of the file
let g:spacevacuum_trim_end_lines = 1
```

Cleaning a file you did not write turns every changed line into a diff.
`g:spacevacuum_exclude_paths` keeps vendor and generated code as it is.

See `:help spacevacuum` for details.

## License

[MIT](LICENSE)
