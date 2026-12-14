local buf_repl_map = {}

local function open_repl(repl_cmd)
    return function()
        local buf = vim.fn.bufnr()
        local repl_height = math.floor(vim.fn.winheight(0) / 3)
        vim.cmd(repl_height .. 'new')
        buf_repl_map[buf] = vim.fn.termopen(repl_cmd)
        vim.cmd 'wincmd k'
    end
end

local function get_selection(motion_type)
    local first, last, region_type
    if motion_type == 'visual' then
        first, last = 'v', '.'
        region_type = vim.fn.mode()
    else
        first, last = "'[", "']"
        region_type = ({ char = 'v', line = 'V', block = '\22' })[motion_type]
    end
    return vim.fn.getregion(vim.fn.getpos(first), vim.fn.getpos(last), { type = region_type })
end

local function send_to_repl(mode)
    local lines = get_selection(mode)
    table.insert(lines, '')
    vim.fn.chansend(buf_repl_map[vim.fn.bufnr()], lines) -- :h nvim_list_chans()
end

vim.api.nvim_create_user_command('Sterminal', 'horizontal terminal', {})
vim.api.nvim_create_user_command('Vterminal', 'vertical terminal', {})

vim.keymap.set('n', '<leader>e', function()
    vim.o.operatorfunc = send_to_repl
    return 'g@'
end, { expr = true, silent = true })

vim.keymap.set('v', '<leader>e', function() send_to_repl 'visual' end, { silent = true })

vim.keymap.set('n', '<leader>jl', open_repl { 'julia', '--project', '--startup-file=no', '-q' })
vim.keymap.set('n', '<leader>js', open_repl { 'node' })
vim.keymap.set('n', '<leader>py', open_repl { 'uv', 'run', 'python3', '-q' })
vim.keymap.set('n', '<leader>sh', open_repl { vim.opt.shell:get() })
vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]])

vim.api.nvim_create_autocmd('TermOpen', { pattern = '*', command = 'setlocal nospell' })
