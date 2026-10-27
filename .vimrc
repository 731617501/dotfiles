" 单文件 Vim 配置；无需安装第三方插件。普通模式按 Space ? 查看快捷键。

" ---------- 基础显示 ----------
set number relativenumber  " 当前行显示绝对行号，其他行显示相对行号
set numberwidth=6          " 留出较宽的行号栏
set cursorline             " 高亮当前行
set showcmd wildmenu       " 显示未完成的命令和命令行补全候选

" ---------- 编辑与搜索 ----------
" 两者同时开启：macOS 使用系统剪贴板；Linux 使用常规剪贴板，复制也更新主选择区。
set clipboard=unnamed,unnamedplus
set hidden                 " 切换文件时允许保留未保存的修改
set backspace=indent,eol,start
set incsearch hlsearch     " 输入时预览搜索，确认后高亮匹配
set ignorecase smartcase   " 默认忽略大小写；关键词含大写时区分大小写
set scrolloff=3            " 光标上下尽量保留三行
set whichwrap+=h,l         " h,l可以跨行移动

" ---------- 缩进 ----------
set expandtab              " Tab 转为空格
set tabstop=4 shiftwidth=4 softtabstop=4
set autoindent

" ---------- 快捷键 ----------
let mapleader = " "        " Space 是前缀键，后面的按键依次输入

" 清除本次搜索高亮，不清除搜索词；n / N 仍可继续搜索。
nnoremap <silent> <Esc> :nohlsearch<CR>
" Kitty 协议在启动后才协商完成；搜索结束时按当前协议重绑 Esc。
augroup search_escape
  autocmd!
  autocmd CmdlineLeave [/?] nnoremap <silent> <Esc> :nohlsearch<CR>
augroup END
" 普通模式 U 重做，Ctrl-r 仍可用；可视模式 U 保留转大写。
nnoremap U <C-r>
inoremap jk <Esc>
tnoremap <Esc><Esc> <C-\><C-N>

nnoremap <silent> <Leader>? :call <SID>KeyHelp()<CR>
" 复制当前文件的完整路径。
nnoremap <silent> <Leader>cp :call <SID>CopyPath()<CR>
" 当前窗口内分屏打开终端；或新建标签页让终端占满内容区。
nnoremap <silent> <Leader>t :terminal<CR>
nnoremap <silent> <Leader>ft :tabnew <Bar> terminal ++curwin<CR>
" 切换 buffer；有修改则先保存，保存成功后再关闭。
nnoremap <silent> <Leader>[ :bprevious<CR>
nnoremap <silent> <Leader>] :bnext<CR>
nnoremap <silent> <Leader>bd :update <Bar> bdelete<CR>
" 可视模式：将选区端点移动到当前行最后一个非空白字符。
xnoremap <silent> <Leader>e g_
nnoremap - :Explore<CR>

function! s:CopyPath() abort
  let l:path = expand('%:p')
  " 显式写入系统剪贴板；macOS 中 + 与 * 对应同一个剪贴板寄存器。
  call setreg('+', l:path)
  echo '已复制路径: ' . l:path
endfunction

" 快捷键帮助：增删上面的绑定时，同步修改这里的说明。
function! s:KeyHelp() abort
  " 临时帮助窗口：不保存为文件、不进入 buffer 列表，关闭后销毁。
  botright 18new
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  setlocal nonumber norelativenumber nocursorline
  call setline(1, [
        \ '快捷键（Space is <leader>, press q to close this page）', '',
        \ 'normal',
        \ '  Space ?    快捷键帮助',
        \ '  Space cp   复制文件完整路径',
        \ '  Space t    在当前窗口分屏打开终端',
        \ '  Space ft   新标签页打开全屏终端',
        \ '  Space [ / ]  上一个 / 下一个 buffer',
        \ '  Space bd   保存成功后关闭 buffer',
        \ '  -          浏览当前文件所在目录',
        \ '  Esc        清除搜索高亮；n / N 继续搜索', '',
        \ '其他模式',
        \ '  插入模式 jk       返回普通模式',
        \ '  可视模式 Space e  选到当前行最后一个非空白字符',
        \ '  终端模式 Esc Esc  返回普通模式，不退出终端进程'])
  setlocal nomodifiable
  nnoremap <silent><buffer> q :close<CR>
endfunction

" ---------- 文件浏览器（内置 netrw） ----------
let g:netrw_banner = 0       " 隐藏帮助横幅
let g:netrw_liststyle = 3    " 树形目录
let g:netrw_browse_split = 0 " 在当前窗口打开文件
let g:netrw_winsize = 25

" ---------- 配色 ----------
" 固定使用深色配色，禁用终端颜色自动检测，避免启动后重置自定义高亮。
let g:loaded_colorresp = 1
syntax enable
set background=dark
if has('termguicolors')
  set termguicolors
endif
colorscheme default

" 语法颜色：gui 用于真彩色，cterm 用于不支持真彩色的终端。
highlight Normal       guifg=#CDD6F4 guibg=#1E1E2E ctermfg=189 ctermbg=234
highlight Comment      guifg=#7F849C guibg=NONE    ctermfg=102 ctermbg=NONE gui=italic cterm=italic
highlight Constant     guifg=#FAB387 guibg=NONE    ctermfg=216 ctermbg=NONE
highlight String       guifg=#A6E3A1 guibg=NONE    ctermfg=151 ctermbg=NONE
highlight Identifier   guifg=#89B4FA guibg=NONE    ctermfg=117 ctermbg=NONE
highlight Function     guifg=#89B4FA guibg=NONE    ctermfg=117 ctermbg=NONE
highlight Statement    guifg=#CBA6F7 guibg=NONE    ctermfg=183 ctermbg=NONE
highlight Operator     guifg=#89DCEB guibg=NONE    ctermfg=117 ctermbg=NONE
highlight PreProc      guifg=#F5C2E7 guibg=NONE    ctermfg=218 ctermbg=NONE
highlight Type         guifg=#94E2D5 guibg=NONE    ctermfg=116 ctermbg=NONE
highlight Special      guifg=#F2CDCD guibg=NONE    ctermfg=224 ctermbg=NONE
highlight Underlined   guifg=#89B4FA guibg=NONE    ctermfg=117 ctermbg=NONE gui=underline cterm=underline
highlight Todo         guifg=#1E1E2E guibg=#F9E2AF ctermfg=234 ctermbg=223 gui=bold cterm=bold
highlight Error        guifg=#F38BA8 guibg=#3B2230 ctermfg=210 ctermbg=52

" 编辑器界面：光标行、行号、搜索、状态栏和顶部栏。
highlight CursorLine   guibg=#28283D ctermbg=236 term=none cterm=none gui=none
highlight LineNr       guifg=#585B70 guibg=#1E1E2E ctermfg=240 ctermbg=234
highlight CursorLineNr guifg=#F9E2AF guibg=#28283D ctermfg=223 ctermbg=236 gui=bold cterm=bold
highlight Visual       guifg=NONE    guibg=#45475A ctermfg=NONE ctermbg=238
highlight Search       guifg=#1E1E2E guibg=#F9E2AF ctermfg=234 ctermbg=223
highlight IncSearch    guifg=#1E1E2E guibg=#FAB387 ctermfg=234 ctermbg=216
highlight MatchParen   guifg=#1E1E2E guibg=#89DCEB ctermfg=234 ctermbg=117 gui=bold cterm=bold
highlight StatusLine   guifg=#CDD6F4 guibg=#45475A ctermfg=189 ctermbg=238 gui=bold cterm=bold
highlight StatusLineNC guifg=#7F849C guibg=#313244 ctermfg=102 ctermbg=236
highlight TabLine      guifg=#7F849C guibg=#313244 ctermfg=102 ctermbg=236
highlight TabLineSel   guifg=#1E1E2E guibg=#89DCEB ctermfg=234 ctermbg=117 gui=bold cterm=bold
highlight TabLineFill  guifg=#45475A guibg=#1E1E2E ctermfg=238 ctermbg=234
highlight VertSplit    guifg=#45475A guibg=#1E1E2E ctermfg=238 ctermbg=234
highlight Pmenu        guifg=#CDD6F4 guibg=#313244 ctermfg=189 ctermbg=236
highlight PmenuSel     guifg=#1E1E2E guibg=#89B4FA ctermfg=234 ctermbg=117
highlight Directory    guifg=#89DCEB guibg=NONE    ctermfg=117 ctermbg=NONE
highlight NonText      guifg=#45475A guibg=NONE    ctermfg=238 ctermbg=NONE

" 帮助页按键提示与 Markdown 标题。
highlight helpSpecial  guifg=#F9E2AF guibg=NONE    ctermfg=223 ctermbg=NONE gui=bold cterm=bold
highlight MarkdownHeading guifg=#F9E2AF guibg=NONE ctermfg=223 ctermbg=NONE gui=bold cterm=bold
augroup custom_filetype_colors
  autocmd!
  autocmd FileType markdown highlight! link markdownH1 MarkdownHeading
        \ | highlight! link markdownH2 MarkdownHeading
        \ | highlight! link markdownH3 MarkdownHeading
        \ | highlight! link markdownH4 MarkdownHeading
        \ | highlight! link markdownH5 MarkdownHeading
        \ | highlight! link markdownH6 MarkdownHeading
        \ | highlight! link markdownHeadingDelimiter MarkdownHeading
  autocmd FileType help highlight helpSpecial guifg=#F9E2AF guibg=NONE ctermfg=223 ctermbg=NONE gui=bold cterm=bold
augroup END
" 内置终端的 ANSI 调色板，与编辑器的深色主题协调。
if exists('+termguicolors')
  let g:terminal_ansi_colors = [
        \ '#45475A', '#F38BA8', '#A6E3A1', '#F9E2AF',
        \ '#89DCEB', '#F2CDCD', '#94E2D5', '#BAC2DE',
        \ '#585B70', '#F38BA8', '#A6E3A1', '#F9E2AF',
        \ '#89DCEB', '#F2CDCD', '#94E2D5', '#CDD6F4']
endif

" ---------- 顶部 Buffer 栏 ----------
" 借用原生 tabline 显示文件列表，而不是标签页列表。
" 保留 buffer 编号、当前项高亮和未保存标记 +。
function! BufferTabline() abort
  let l:line = ''
  for l:buffer in getbufinfo({'buflisted': 1})
    let l:name = fnamemodify(l:buffer.name, ':t')
    if empty(l:name)
      let l:name = '[No Name]'
    endif
    " 文件名中的 % 在 tabline 中必须转义，避免被当作格式指令。
    let l:name = substitute(l:name, '%', '%%', 'g')
    let l:highlight = l:buffer.bufnr == bufnr('%') ? '%#TabLineSel#' : '%#TabLine#'
    let l:modified = l:buffer.changed ? '+' : ''
    let l:line .= l:highlight . ' ' . l:buffer.bufnr . ':' . l:name . l:modified . ' '
  endfor
  return l:line . '%#TabLineFill#%='
endfunction
set showtabline=2
set tabline=%!BufferTabline()

" ---------- 复制高亮（Vim 自带 hlyank） ----------
" 只在复制时短暂闪烁；颜色与原配置一致，持续时间单位为毫秒。
highlight YankHighlight guifg=#1E1E2E guibg=#A6E3A1 ctermfg=234 ctermbg=151
let g:hlyank_hlgroup = 'YankHighlight'
let g:hlyank_duration = 180
packadd hlyank

" ---------- 原生状态栏 ----------
set laststatus=2            " 始终显示状态栏
set noshowmode              " 模式已在状态栏显示，不重复提示
function! ModeName() abort
  return get({'n': 'NORMAL', 'i': 'INSERT', 'R': 'REPLACE', 'v': 'VISUAL',
        \ 'V': 'V-LINE', "\<C-v>": 'V-BLOCK', 'c': 'COMMAND'}, mode(), mode())
endfunction

" 模式、文件、修改/只读标记；右侧显示类型、编码、行列与进度。
set statusline=%#StatusLine#\ %{ModeName()}\ %f%m%r%=%y\ [%{&fileencoding==#''?&encoding:&fileencoding}]\ %l:%c\ %p%%\

" 启用文件类型识别、内置文件类型插件和缩进规则。
filetype plugin indent on
