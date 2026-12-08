local opts = { noremap = true, silent = true }
-- TODO: figure out how to unpack opts into another table

local term_opts = { silent = true }

-- Shorten function name
local keymap = vim.keymap.set

--Remap space as leader key
keymap("", "<Space>", "<Nop>", opts)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Modes
--   normal_mode = "n",
--   insert_mode = "i",
--   visual_mode = "v",
--   visual_block_mode = "x",
--   term_mode = "t",
--   command_mode = "c",

-- Normal --

-- new line in normal mode
keymap('n', 'go', 'o<Esc>0"_D')
keymap('n', 'gO', 'O<Esc>0"_D')

-- better copy paste in visual mode
keymap('x', 'p', 'pgvy')

-- Better window navigation
-- keymap("n", "<C-h>", "<C-w>h", opts)
-- keymap("n", "<C-j>", "<C-w>j", opts)
-- keymap("n", "<C-k>", "<C-w>k", opts)
-- keymap("n", "<C-l>", "<C-w>l", opts)
-- keymap("n", "<C-n>", "<C-w>p", opts)
keymap("n", "<leader>v", "<C-w>v", opts)
keymap("n", "<leader>x", "<C-w>s", opts)
keymap("n", "<leader>k", "<C-w><C-q>", opts)
-- keymap("n", "<leader>k", ":ConfirmQuit<CR>", opts)
keymap("n", "<c-s-o>", "<c-^>", opts)

-- Resize window (decrease/increase height/width)
keymap('n', '<C-S-k>', '<C-w>+', { desc = 'Increase window height' })
keymap('n', '<C-S-j>', '<C-w>-', { desc = 'Decrease window height' })
keymap('n', '<C-S-l>', '<C-w>>', { desc = 'Increase window width' })
keymap('n', '<C-S-h>', '<C-w><', { desc = 'Decrease window width' })

-- better up/down
keymap({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
keymap({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
keymap({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
keymap({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
keymap("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next search result" })
keymap("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
keymap("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
keymap("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev search result" })
keymap("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev search result" })
keymap("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev search result" })

-- Resize with arrows
-- keymap("n", "<A-j>", ":resize -2<CR>", opts)
-- keymap("n", "<A-k>", ":resize +2<CR>", opts)
-- keymap("n", "<A-l>", ":vertical resize -2<CR>", opts)
-- keymap("n", "<A-h>", ":vertical resize +2<CR>", opts)
-- keymap("n", "<C-0>", ":vertical resize -2<CR>", opts)
-- keymap("n", "<C-9>", ":vertical resize +2<CR>", opts)

-- Navigate buffers
-- keymap("n", "<S-l>", ":bnext<CR>", opts)
-- keymap("n", "<S-h>", ":bprevious<CR>", opts)

-- Move text up and down
-- keymap("n", "<A-j>", ":m .+1<CR>==", opts)
-- keymap("n", "<A-k>", ":m .-2<CR>==", opts)

-- store relative line move in jump list
keymap('n', 'k', '(v:count > 5 ? "m\'" . v:count : "") . "k"', { expr = true })
keymap('n', 'j', '(v:count > 5 ? "m\'" . v:count : "") . "j"', { expr = true })

-- Text
-- silent yank messages
-- map <silent> sj :exe ":silent normal yG"<CR>
vim.keymap.set("n", "L", function()
	vim.cmd("silent normal yG")
end, { silent = true })
keymap("n", "Y", "y$", opts)
keymap("n", "D", "d$", opts)
keymap("n", "C", "c$", opts)
keymap("n", "P", "viwp", opts)
keymap('n', 'gp', 'o<Esc>0"_Dp')
keymap('n', 'gP', 'O<Esc>0"_Dp')
keymap('n', 'g$', 'A <Esc>p')
keymap("n", "<leader>w", ":wa<CR>", opts)

-- Navigation
keymap("n", "gh", "^", opts)
keymap("n", "gl", "$", opts)
keymap("v", "gh", "^", opts)
keymap("v", "gl", "$", opts)
keymap("n", "<c-d>", "<c-d>zz", opts)
keymap("n", "<c-u>", "<c-u>zz", opts)
keymap("n", "n", "nzzzv", opts)
keymap("n", "N", "Nzzzv", opts)
-- keymap("n", "G", "Gzz")
keymap("n", "gg", "ggzz")
keymap("n", "gd", "gdzz")
keymap("n", "<C-i>", "<C-i>zz")
keymap("n", "<C-o>", "<C-o>zz")
keymap("n", "%", "%zz")
keymap("n", "*", "*zz")
keymap("n", "#", "#zz")
keymap("n", "ft", "zz", opts)
keymap("n", "ff", "zt", opts)
keymap("i", "<c-l>", "<c-o>zt", opts)
keymap("n", "g<space>", "i<space><esc>", opts)

-- Tab
keymap("n", "<leader>1", "1gt", opts)
keymap("n", "<leader>2", "2gt", opts)
keymap("n", "<leader>3", "3gt", opts)
keymap("n", "<leader>4", "4gt", opts)
keymap("n", "<leader>5", "5gt", opts)
keymap("n", "<leader>6", "6gt", opts)
keymap("n", "<leader>7", "7gt", opts)
keymap("n", "<leader>8", "8gt", opts)
keymap("n", "<leader>9", "9gt", opts)
-- keymap("n", "fj", ":tab split<CR>", opts)
keymap("n", "<leader>j", ":tab split<CR>", opts)
keymap("n", "fh", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })
keymap("n", "fl", "<cmd>tabnext<cr>", { desc = "Next Tab" })
keymap("n", "fe", "<cmd>tabedit %<cr>", { desc = "Open new tab" })
keymap("n", "<c-n>", "g<tab>", { desc = "Last active tab" })
-- keymap("n", "<tab>", "g<tab>", { desc = "Last active tab" })
-- keymap("n", "<leader><space>", "g<tab>", { desc = "Last active tab" })

-- move tabs left and right
keymap("n", "<S-h>", "<Cmd>-tabmove<CR>", { desc = "Move tab left" })
keymap("n", "<S-l>", "<Cmd>+tabmove<CR>", { desc = "Move tab right" })

-- keymap("n", "<S-t>", "<cmd>vs#<cr>", { desc = "Open recently closed tab" })
-- keymap("n", "<S-L>", "<cmd>tabnext<cr>", { desc = "Next Tab" })
-- keymap("n", "<S-H>", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })

-- switching to last active tab
-- keymap("n", "<c-b>", ":exe 'tabn '.g:lasttab<CR>", opts)
-- keymap("v", "<c-b>", ":exe 'tabn '.g:lasttab<CR>", opts)
-- keymap("i", "<c-b>", ":exe 'tabn '.g:lasttab<CR>", opts)
-- vim.api.nvim_create_autocmd("TabLeave", {
--   pattern = "*",
--   callback = function()
--     -- vim.api.nvim_set_keymap('n', '<c-b>', '<cmd>tabn ' .. vim.api.nvim_tabpage_get_number(0) .. '<CR>',
--     --   { noremap = true, silent = true })
--     vim.api.nvim_set_keymap('i', '<c-b>', '<cmd>tabn ' .. vim.api.nvim_tabpage_get_number(0) .. '<CR>',
--       { noremap = true, silent = true })
--   end
-- })

-- Marks - set and goto marks
keymap("n", "mf", "mF", opts)
keymap("n", "md", "mD", opts)
keymap("n", "ms", "mS", opts)
keymap("n", "ma", "mA", opts)
keymap("n", "gmf", "`F", opts)
keymap("n", "gmd", "`D", opts)
keymap("n", "gms", "`S", opts)
keymap("n", "gma", "`A", opts)

-- open file vertically in quickfix list
vim.api.nvim_create_autocmd('FileType', {
	pattern = 'qf',
	callback = function()
		vim.keymap.set('n', '<S-CR>', '<C-w><CR><C-w>L', { buffer = true, noremap = true })
	end
})

-- incremental selection treesitter/lsp
keymap({ "n", "x", "o" }, "ss", function()
	if vim.treesitter.get_parser(nil, nil, { error = false }) then
		require("vim.treesitter._select").select_parent(vim.v.count1)
	else
		vim.lsp.buf.selection_range(vim.v.count1)
	end
end, { desc = "Select parent treesitter node or outer incremental lsp selections" })

keymap({ "n", "x", "o" }, "sd", function()
	if vim.treesitter.get_parser(nil, nil, { error = false }) then
		require("vim.treesitter._select").select_child(vim.v.count1)
	else
		vim.lsp.buf.selection_range(-vim.v.count1)
	end
end, { desc = "Select child treesitter node or inner incremental lsp selections" })

-- search and replace
keymap("n", "S", function()
	local cmd = ":%s/<C-r><C-w>/<C-r><C-w>/gI<Left><Left><Left>"
	local keys = vim.api.nvim_replace_termcodes(cmd, true, false, true)
	vim.api.nvim_feedkeys(keys, "n", false)
end)

-- Insert --
-- Press jj fast to exit insert mode
keymap("i", "jj", "<ESC>", opts)

-- Visual --
-- Stay in indent mode
keymap("v", "<", "<gv", opts)
keymap("v", ">", ">gv", opts)

-- Move text up and down
-- keymap("v", "<A-j>", ":m '>+1<CR>gv=gv", opts)
-- keymap("v", "<A-k>", ":m '<-2<CR>gv=gv", opts)
keymap("v", "p", '"_dP', opts)

-- Visual Block --
-- Move text up and down
keymap("x", "J", ":m '>+1<CR>gv=gv", opts)
keymap("x", "K", ":m '<-2<CR>gv=gv", opts)
-- keymap("x", "<A-j>", ":m '>+1<CR>gv=gv", opts)
-- keymap("x", "<A-k>", ":m '<-2<CR>gv=gv", opts)

-- Terminal --
-- Better terminal navigation
-- keymap("t", "<C-h>", "<C-\\><C-N><C-w>h", term_opts)
-- keymap("t", "<C-j>", "<C-\\><C-N><C-w>j", term_opts)
-- keymap("t", "<C-k>", "<C-\\><C-N><C-w>k", term_opts)
-- keymap("t", "<C-l>", "<C-\\><C-N><C-w>l", term_opts)

-- lsp
keymap("n", "<leader>fd", "<cmd>DeleteAllBuffers<cr>", { desc = "delete all buffers" })
-- keymap("n", "<leader>lo", "<cmd>Outline<CR>", { desc = "[O]utline symbols" })

-- count matches
keymap("n", "<S-w>", function()
	local word = vim.fn.expand("<cword>")
	vim.cmd("Count " .. word)
end, { desc = "Count matches of word under cursor" })

-- ssh picker
keymap('n', '<leader>os', '<cmd>SshPicker<cr>', { desc = 'SSH: pick server (oil)' })

keymap("n", "<leader>le", "<cmd>lua vim.diagnostic.open_float()<CR>", { desc = "diagnostics [E]rror" })
keymap("n", "]d", "<cmd>lua vim.diagnostic.goto_next({buffer=0})<cr>", { desc = "next diagnostics" })
keymap("n", "[d", "<cmd>lua vim.diagnostic.goto_prev({buffer=0})<cr>", { desc = "previous diagnostics" })
keymap("n", "<leader>lq", "<cmd>lua vim.diagnostic.setloclist()<CR>", { desc = "[Q]uick list" })

keymap("n", "K", "<cmd>lua vim.lsp.buf.hover()<CR>", { desc = "documentation" })
keymap("n", "<leader>lk", "<cmd>lua vim.lsp.buf.signature_help()<CR>", { desc = "signature help" })

keymap("n", "<leader>lr", "<cmd>lua vim.lsp.buf.rename()<cr>", { desc = "[R]ename" })
keymap("n", "<leader>lf", "<cmd>lua vim.lsp.buf.format{ async = true }<cr>", { desc = "[F]ormat" })
keymap("n", "<leader>lm", "<cmd>silent %!jq -c .<cr>", { desc = "Json minified" })

-- copy lsp diagnostics error
keymap("n", "<leader>ly", function()
	local line_diags = vim.lsp.diagnostic.get_line_diagnostics()
	if #line_diags > 0 then
		vim.fn.setreg('+', line_diags[1].message)
	end
end, { desc = "Copy diagnostic [E]rror" })

-- Debugger
-- keymap("n", "<leader>bb", "<cmd>DapToggleBreakpoint<cr>", { desc = "Toggle [B]reakpoint" })
-- keymap("n", "<leader>bc", "<cmd>DapContinue<cr>", { desc = "[C]ontinue" })
-- keymap("n", "<leader>bk", "<cmd>DapTerminate<cr>", { desc = "terminate / [K]ill" })
-- keymap("n", "<leader>bs", "<cmd>DapStepOver<cr>", { desc = "[S]tep over" })
-- keymap("n", "<leader>bi", "<cmd>DapStepInto<cr>", { desc = "Step [I]nto" })
-- keymap("n", "<leader>bo", "<cmd>DapStepOut<cr>", { desc = "Step [O]ut" })
-- keymap("n", "<leader>bt", "<cmd>lua require('dap-go').debug_test()<cr>", { desc = "[T]est" })
-- keymap("n", "<leader>bl", "<cmd>lua require('dap-go').debug_last_test()<cr>", { desc = "[L]ast test" })

-- Git
keymap("n", "<leader>gg", ":Git<CR><C-w>7-", { desc = "[G]it status" })
keymap("n", "<leader>gp", ":exe 'Git push origin ' . FugitiveHead()<cr>", { desc = "[P]ush" })
keymap("n", "<leader>gl", ":exe 'Git pull origin ' . FugitiveHead()<cr>", { desc = "pul[L]" })
keymap("n", "<leader>gB", "<cmd>Git blame<CR>", { desc = "[B]lame" })
-- keymap("n", "<leader>goo", "<cmd>Git log --stat<CR>", { desc = "l[O]g" })
-- keymap("n", "<leader>goc", "<cmd>Git log --stat -- %<CR>", { desc = "l[O]g current file" })
keymap("n", "<leader>gx", "<cmd>silent GBrowse<CR>", { desc = "Open file in browser" })
keymap("v", "<leader>gx", ":<C-u>silent '<,'>GBrowse<CR>", { desc = "Open visual selection in browser" })
-- keymap("n", "<leader>gdd", "<cmd>Gvdiffsplit<CR>", { desc = "[D]iff" })
-- keymap("n", "<leader>gdh", "<cmd>Gvdiffsplit HEAD~1<CR>", { desc = "diff [H]ead" })

-- Codediff
keymap("n", "<leader>gs", "<cmd>CodeDiff<cr>", { desc = "toggle diffview" })
keymap("n", "<leader>gd", "<cmd>CodeDiff file HEAD<cr>", { desc = "diff head" })
keymap("n", "<leader>go", "<cmd>CodeDiff history<CR>", { desc = "l[O]g" })
keymap("n", "<leader>gh", "<cmd>CodeDiff history %<cr>", { desc = "diff file [H]istory" })

keymap("n", "<leader>gf", function()
	local filepath = vim.fn.expand("%:p")
	vim.fn.system("open -R " .. vim.fn.shellescape(filepath))
end, { desc = "Reveal file in Finder" })
-- keymap("n", "<leader>gdf", "<cmd>Git difftool main<CR>", { desc = "diff [F]iles" })

-- Diffview
-- keymap("n", "<leader>gs", "<cmd>DiffviewToggle<cr>", { desc = "toggle diffview" })
-- keymap("n", "<leader>gvv", "<cmd>DiffviewOpen<cr>", { desc = "[S]tatus Open" })
-- keymap("n", "<leader>gvo", "<cmd>DiffviewClose<cr>", { desc = "status [C]lose" })
-- keymap("n", "<leader>gvh", "<cmd>DiffviewFileHistory<cr>", { desc = "diff [A]ll" })
-- keymap("n", "<leader>gvc", "<cmd>DiffviewFileHistory %<cr>", { desc = "diff file [H]istory" })


-- File explorer
-- keymap("n", "<leader>tt", ":NvimTreeToggle<CR>", { desc = "Toggle Nvim Tr[E]e" })
keymap("n", "-", ":Oil<cr>", { desc = "Open Oil" })
keymap("n", "_", ":vsp | Oil<cr>", { desc = "Open Oil" })
keymap("n", "<leader>~", ":vsp | Oil ~/<cr>", { desc = "Open Oil in home directory" })


-- -- Toggle term mapping
-- keymap("n", "<leader>tv", ":ToggleTerm size=80 direction=vertical name=vertical<CR>", { desc = "[V]ertical term" })
-- keymap("n", "<leader>th", ":ToggleTerm size=20 direction=horizontal name=horizontal<CR>", { desc = "[H]orizontal term" })
-- keymap("n", "<leader>tt", ":ToggleTerm direction=tab name=tab<CR>", { desc = "[T]ab term" })
-- keymap("n", "<leader>ts", ":TermSelect<CR>", { desc = "[S]elect term" })
-- keymap("n", "<C-b>", ":ToggleTerm direction=float name=float<CR>", { desc = "[F]loat term" })
-- keymap("i", "<C-b>", ":ToggleTerm direction=float name=float<CR>", { desc = "[F]loat term" })

-- Http rest client
-- keymap("n", "<leader>rr", "<cmd>lua require('kulala').run()<cr>", { desc = "[R]equest" })
-- keymap("n", "<leader>ro", "<cmd>lua require('kulala').open()<cr>", { desc = "[O]pen request window" })
-- keymap("n", "<leader>rf", "<cmd>lua require('kulala').search()<cr>", { desc = "[F]ind request" })
-- keymap("n", "<leader>rc", "<cmd>lua require('kulala').copy()<cr>", { desc = "Convert to curl" })
-- keymap("n", "<leader>rj", ":badd ~/Documents/docs/gist/query.jq | JqPlayground<cr>", { desc = "[J]q editor" })
keymap("n", "<leader>rr", "<cmd>Rest run<CR>", { desc = "[R]equest" })
keymap("n", "<leader>ro", "<cmd>Rest open<CR>", { desc = "[O]pen request window" })

-- -- zk cli
-- keymap("n", "<leader>zn", "<Cmd>ZkNew { dir = vim.fn.expand('%:p:h'), title = vim.fn.input('Title: ') }<CR>", opts)
-- keymap("v", "<leader>zn", ":'<,'>ZkNewFromContentSelection { dir = vim.fn.expand('%:p:h'), title = vim.fn.input('Title: ') }<CR>", opts)
-- keymap("n", "<leader>zg", "<Cmd>ZkNotes { sort = { 'modified' } }<CR>", opts)
-- keymap("n", "<leader>zf", "<Cmd>ZkNotes { sort = { 'modified' }, match = { vim.fn.input('Search: ') } }<CR>", opts)
-- keymap("v", "<leader>zf", ":'<,'>ZkMatch<CR>", opts)
-- keymap("n", "<leader>zt", "<Cmd>ZkTags<CR>", opts)
-- keymap("n", "<leader>zb", "<Cmd>ZkBacklinks<CR>", opts)
-- keymap("n", "<leader>zl", "<Cmd>ZkLinks<CR>", opts)
-- keymap("n", "<leader>zi", "<Cmd>ZkInsertLink<CR>", opts)
-- keymap("v", "<leader>zi", ":'<,'>ZkInsertLinkAtSelection<CR>", opts)

-- -- Session management
-- -- load the session for the current directory
-- keymap("n", "<leader>sc", function() require("persistence").load() end, { desc = "load session for current directory" })
-- -- select a session to load
-- keymap("n", "<leader>sl", function() require("persistence").select() end, { desc = "select session to load" })
-- -- load the last session
-- keymap("n", "<leader>ss", function() require("persistence").load({ last = true }) end, { desc = "load last session" })
-- -- stop Persistence => session won't be saved on exit
-- keymap("n", "<leader>sx", function() require("persistence").stop() end, { desc = "stop Persistence" })
--
-- yank absolute and relative path
keymap("n", "<leader>ya", "<cmd>lua vim.fn.setreg('*', vim.fn.expand('%:p'))<cr>", { desc = "Yank absolute file path" })
keymap("n", "<leader>yr",
	"<cmd>lua vim.fn.setreg('*', vim.fn.fnamemodify(vim.fn.expand('%'), ':.'))<cr>",
	{ desc = "Yank relative file path" })
keymap("n", "<leader>yf", "<cmd>lua vim.fn.setreg('*', vim.fn.expand('%:t'))<cr>", { desc = "Yank file name" })

-- Run specified commands
-- keymap("n", "<leader>ca", ":AutoRun<CR>", { desc = "[A]uto command" })
-- keymap("n", "<leader>cc", ":RunConfig<CR>", { desc = "[C]onfig command" })
-- keymap("n", "<leader>cm", ":MdEval<CR>", { desc = "Run markdown codeblock" })
-- keymap("n", "<c-b>", ":Run<CR>", { desc = "[R]un any command" })

-- toggle checked / create checkbox if it doesn't exist
keymap('n', '<leader>mc', "<cmd>lua require('markdown-togglecheck').toggle()<cr>", { desc = 'Toggle Checkmark' });
keymap('v', '<leader>mc', "<cmd>lua require('markdown-togglecheck').toggle()<cr>", { desc = 'Toggle Checkmark' });
keymap('v', '<leader>md', "<cmd>SortCheckboxes<cr>", { desc = 'Sort Checkmark' });

-- Move between colors schemes
keymap("n", "<leader>tn", ":NextColour<CR>", { desc = "Next colour scheme" })
keymap("n", "<leader>tp", ":PreviousColour<CR>", { desc = "Previous colour scheme" })

-- Bookmark file
keymap("n", "<leader>ha", ":Bookmark<CR>", { desc = "Add bookmark" })

-- Others
keymap("n", "aa", ":LeftPadding<cr>", { desc = "Add left padding" })
keymap('n', '<leader>oo', ':vsp | term<CR><cmd>lua vim.fn.getcwd()<CR>', { noremap = true, silent = true })
keymap("n", "<leader>ov", ":vsp term://", { desc = "Open vertical split terminal" })
keymap("n", "<leader>ox", ":sp term://", { desc = "Open horizontal split terminal" })
keymap("n", "<leader>od", ":Dbee toggle<cr>", { desc = "Open database connections" })
keymap("n", "<leader>/", "<cmd>noh<cr><cr>", { desc = "Clear search selection" })
-- keymap("n", "<leader>fv", ":Twilight<CR>", { desc = "twilight [V]iew" })
-- keymap("n", "<leader>c", ":DiffWindow<CR>", { desc = "Diff multiple windows" })

-- diff with codediff
keymap("n", "<leader>cd", function()
	local wins = vim.api.nvim_tabpage_list_wins(0)
	if #wins < 2 then
		vim.notify("Need at least 2 visible splits to diff", vim.log.levels.WARN)
		return
	end

	-- Get filenames from the first two windows
	local file_a = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(wins[1]))
	local file_b = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(wins[2]))

	-- Shorten paths relative to current working directory
	file_a = vim.fn.fnamemodify(file_a, ":.")
	file_b = vim.fn.fnamemodify(file_b, ":.")

	-- Populate command line without executing
	local cmd = string.format(":CodeDiff file %s %s", file_a, file_b)
	-- vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(cmd, true, false, true), 'n', false)
	vim.cmd(cmd)
end, { desc = "Diff multiple windows" })

-- scratch
keymap("n", "<leader>cc", function()
	local filename = "~/Documents/mynotes/scratch/" .. os.date("%Y-%m-%d_%H-%M-%S") .. ".md"
	local split = false

	-- Shift+Enter: remember we want a vsplit, then submit like a normal Enter
	vim.keymap.set("c", "<S-CR>", function()
		split = true
		return "<CR>"
	end, { expr = true })

	local ok, input = pcall(vim.fn.input, {
		prompt = "file: ",
		default = filename,
		completion = "file",
	})

	pcall(vim.keymap.del, "c", "<S-CR>")

	if not ok or input == "" then
		return -- cancelled
	end

	local path = vim.fn.fnameescape(vim.fn.expand(input))
	vim.cmd((split and "vsplit " or "tabnew ") .. path)
end, { desc = "[S]cratch Notes" })

keymap("n", "<leader>sq",
	":tabnew ~/Documents/mynotes/gist/quicknote.md<CR>",
	{ desc = "Quick Notes" })
-- reload neovim config
-- keymap("n", "<leader>rc", "<cmd>lua dofile(vim.fn.stdpath('config') .. '/init.lua')<cr>", { desc = "Neovim reloaded!" })

-- format sql file with sqruff
keymap("n", "<leader>sf", function()
	vim.cmd("write")
	vim.fn.system({ "sleek", vim.fn.expand("%") })
	vim.cmd("edit!")
end, { desc = "Format SQL file" })
