" General Settings
set nocompatible
set modeline modelines=5
set mouse=a
set number  " Show line numbers
set encoding=utf-8
set fileencodings=utf-8,euc-cn
set list  " Show tabs, spaces, etc.
set incsearch  " Incremental search
set clipboard+=unnamed  " Shared clipboard
set ttimeoutlen=10  " Reduce delay when exiting insert mode
set updatetime=300
syntax sync minlines=256
set t_Co=256

" GUI Font Settings
set guifont=Fira\ Code\ 18

" Folding Settings
set foldmethod=syntax
set foldlevelstart=99

" File Writing Settings
set nobackup
set nowritebackup

" Indentation and Tabs
set backspace=indent,eol,start  " Backspace behavior
set ttyfast  " Fast terminal connection
set colorcolumn=79,120  " Color column
set tabstop=4  " Tab stop
set shiftwidth=4  " Shift width
set softtabstop=4  " Soft tab stop
set autoindent  " Auto indent
set expandtab  " Expand tab
set showmatch

" Window Navigation
noremap <C-Left> <C-w>h
noremap <C-Down> <C-w>j
noremap <C-Up> <C-w>k
noremap <C-Right> <C-w>l

" Window Resizing
nnoremap <M-Up> :resize +2<CR>
nnoremap <M-Down> :resize -2<CR>
nnoremap <M-Left> :vertical resize -2<CR>
nnoremap <M-Right> :vertical resize +2<CR>

" Shortcut for <Esc>
inoremap fd <Esc>
vnoremap fd <Esc>

" FileType Specific Settings
filetype on
filetype plugin on
filetype indent on
syntax on

augroup local_filetypes
    autocmd!
    autocmd BufRead,BufNewFile *.j2,*.jinja,*.jinja2 setfiletype jinja
    autocmd FileType c,cpp      setlocal tabstop=8 cindent foldmethod=syntax
    autocmd FileType html       setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType json       setlocal tabstop=2 shiftwidth=2 softtabstop=2 foldmethod=indent
    autocmd FileType yaml       setlocal tabstop=2 shiftwidth=2 softtabstop=2 foldmethod=indent
    autocmd FileType javascript setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType typescript setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType css        setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType scss       setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType python     setlocal foldmethod=indent
    autocmd FileType tex        setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType bib        setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType gitconfig  setlocal noexpandtab
    autocmd FileType make       setlocal noexpandtab
augroup END

" Cursor
let &t_EI = "\e[2 q" " normal/visual
let &t_SI = "\e[6 q" " insert
let &t_SR = "\e[4 q" " replace
augroup local_cursor
    autocmd!
    autocmd VimLeave * silent !echo -ne "\e[2 q"
augroup END

" Enable automatic header/source switching
augroup local_header_switch
    autocmd!
    autocmd BufEnter *.cpp,*.c,*.h nnoremap <silent> <F4> :edit %:p:s,.h$,.X123X,:s,.cpp$,.h,:s,.c$,.h,:s,.X123X$,.cpp,<CR>
augroup END

" Color Scheme
if has('termguicolors')
    set termguicolors
endif

function! s:apply_theme() abort
    let g:airline_theme = g:theme_mode ==# 'dark' ? 'base16_monokai' : 'warm_editorial'
    execute 'colorscheme ' . (g:theme_mode ==# 'dark' ? 'monokai' : 'warm_editorial')
    if exists(':AirlineTheme')
        execute 'AirlineTheme ' . g:airline_theme
    endif
endfunction

function! s:theme_mode(preference) abort
    return a:preference ==# "'prefer-dark'" ? 'dark' : 'light'
endfunction

function! s:set_theme(mode) abort
    if a:mode !=# g:theme_mode
        let g:theme_mode = a:mode
        call s:apply_theme()
        redraw
    endif
endfunction

function! s:on_theme_changed(channel, message) abort
    call s:set_theme(s:theme_mode(substitute(a:message, '^color-scheme: ', '', '')))
endfunction

function! s:read_theme_mode_file() abort
    if filereadable(s:theme_mode_file)
        let l:mode = get(readfile(s:theme_mode_file, '', 1), 0, '')
        if l:mode ==# 'light' || l:mode ==# 'dark'
            return l:mode
        endif
    endif
    return g:theme_mode
endfunction

function! s:on_theme_mode_timer(timer) abort
    call s:set_theme(s:read_theme_mode_file())
endfunction

let g:theme_mode = 'light'
if $XDG_CURRENT_DESKTOP =~? '\%(^\|:\)GNOME\%(:\|$\)' && executable('gsettings')
    let s:theme_setting = 'org.gnome.desktop.interface color-scheme'
    if exists('*job_start') && (!exists('s:theme_monitor') || job_status(s:theme_monitor) !=# 'run')
        let s:theme_monitor = job_start('gsettings monitor ' . s:theme_setting, {
            \ 'out_cb': function('s:on_theme_changed'),
            \ })
    endif
    let s:theme_preference = system('gsettings get ' . s:theme_setting)
    if v:shell_error == 0
        let g:theme_mode = s:theme_mode(trim(s:theme_preference))
    else
        echomsg 'gsettings: ' . trim(s:theme_preference)
    endif
elseif !empty($TERMUX_VERSION) || !empty($THEME_MODE_FILE)
    let s:theme_mode_file = empty($THEME_MODE_FILE) ? expand('~/.termux/themes/mode') : $THEME_MODE_FILE
    let g:theme_mode = !empty($TERMUX_VERSION) ? 'dark' : &background
    let g:theme_mode = s:read_theme_mode_file()
    if exists('*timer_start') && !exists('s:theme_timer')
        let s:theme_timer = timer_start(1000, function('s:on_theme_mode_timer'), {'repeat': -1})
    endif
endif
call s:apply_theme()

" Misc
if executable('rg')
    set grepprg=rg\ --vimgrep\ $*
    set grepformat=%f:%l:%c:%m
endif

augroup local_quickfix
    autocmd!
    autocmd QuickFixCmdPost grep copen
augroup END
nnoremap <Leader>co :copen<CR>
nnoremap <Leader>ccl :cclose<CR>

" Custom Functions
function! s:syntax_query() abort
    for id in synstack(line('.'), col('.'))
        echo synIDattr(id, 'name')
    endfor
endfunction
command! SyntaxQuery call s:syntax_query()

nnoremap <Leader>sv :source $MYVIMRC<CR>
nnoremap <Leader>" viw<Esc>a"<Esc>bi"<Esc>lel
nnoremap <Leader>' viw<Esc>a'<Esc>bi'<Esc>lel

for f in globpath('~/.vim/vimrc.d', '*.vim', 0, 1)
    if filereadable(f)
        execute 'source ' . fnameescape(f)
    endif
endfor

" Temporary Vim Scripts
augroup local_temporary
    autocmd!
    if filereadable(expand('~/.vim/tmprc'))
        autocmd BufRead,BufNewFile tmprc set filetype=vim
    endif
augroup END
if filereadable(expand('~/.vim/tmprc'))
    source $HOME/.vim/tmprc
endif

" vim:autoindent:expandtab:tabstop=4:shiftwidth=4:softtabstop=4:fileformat=unix:
