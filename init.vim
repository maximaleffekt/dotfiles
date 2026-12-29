"Max' neovim config

"Setting Options:
set nu
set splitbelow
set mouse=a
set undofile
set undodir=~/.local/share/nvim/backups/undo/
set clipboard=unnamedplus
set termguicolors
set ignorecase
set smartcase
set signcolumn=yes "relevant for lsp integration
set completeopt=menu,menuone,noinsert

"Shortcuts:
let mapleader = ' '

"Disables spacebar in normal mode, to allow for easier leader key usage
noremap <Space> <NOP> 

noremap ä }
noremap ö {
noremap U <c-r>

"Allows easy switching between splits
noremap <leader>h <c-w>h
noremap <leader>j <c-w>j
noremap <leader>k <c-w>k
noremap <leader>l <c-w>l

"Disables highlighting from searches when pressing escape
map <esc> <esc>:noh<CR>

"Quickly creates split
noremap <leader>sv :vsplit<CR><c-w>l
noremap <leader>sh :split<CR><c-w>l

"Toggles various plugins
noremap <leader>gg :Goyo<CR> :set linebreak<CR>
noremap <leader>gd :Goyo<CR> :set nolinebreak<CR>

"Opens DiffOrig
noremap <leader>w :DiffOrig<CR>

"Quickly open this file
noremap <leader>c :vsplit $MYVIMRC<CR>

if has('nvim')
"Toggle multicursor follow mode
noremap <leader>q q=

noremap <leader>d :lua vim.diagnostic.open_float()<CR>
noremap <leader>f :lua vim.lsp.buf.format()<CR>

autocmd TextYankPost * silent! lua vim.hl.hl_op {higroup='Visual', timeout=300}
autocmd TextPutPost  * silent! lua vim.hl.hl_op {higroup='Visual', timeout=300}
endif

"Miscellaneous:

"translates W to w in exec mode to prevent annoying error
"https://stackoverflow.com/questions/3878692/how-to-create-an-alias-for-a-command-in-vim
cnoreabbrev <expr> W ((getcmdtype() is# ':' && getcmdline() is# 'W')?('w'):('W'))

"Set scrolloff to 25% of the window height. Thanks koala#8944
augroup VCenterCursor
  au!
  au BufEnter,WinEnter,WinNew,VimResized *,*.*
        \ let &scrolloff=winheight(win_getid())/4
augroup END

"Associate .typ ending with typst
autocmd BufRead,BufNewFile *.typ setfiletype typst

"Plugins:
call plug#begin('~/.vim/plugged')
Plug 'tpope/vim-sensible'
Plug 'tpope/vim-commentary'
Plug 'vim-airline/vim-airline'
Plug 'sheerun/vim-polyglot'
Plug 'junegunn/goyo.vim'
Plug 'sainnhe/gruvbox-material'
Plug 'phanen/vbi.nvim'
Plug 'MeanderingProgrammer/render-markdown.nvim'
Plug 'neovim/nvim-lspconfig'
Plug 'NStefan002/screenkey.nvim'
call plug#end()

"Gruvbox:
let g:gruvbox_material_background = 'medium'
colorscheme gruvbox-material
let g:airline_theme = "gruvbox_material"
let g:airline#extensions#wordcount#enabled = 1
let g:airline#extensions#wordcount#filetypes = '\vasciidoc|help|mail|markdown|markdown.pandoc|org|rst|tex|text'

"Lua Stuff:
if has('nvim')
lua << EOF
vim.lsp.enable("tinymist")
vim.lsp.enable("pyright")

vim.diagnostic.enable(true)
vim.diagnostic.config({
        virtual_lines = true,
      })

-- vim.keymap.set('n','<leader>d', function() vim.diagnostic.open_float() end)
-- vim.keymap.set('n','<leader>f', function() vim.lsp.buf.format() end)

vim.api.nvim_create_autocmd('LspAttach', { -- taken straight from :h lsp-attach
  group = vim.api.nvim_create_augroup('my.lsp'),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client:supports_method('textDocument/completion') then
      local chars = {}; for i = 32, 126 do table.insert(chars, string.char(i)) end
      client.server_capabilities.completionProvider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, ev.buf, {autotrigger = true})
    end
  end,
})
EOF
endif
