local map = vim.keymap.set
local default_options = { silent = true }

map({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- paste over currently selected text without yanking it
map("v", "p", '"_dP', default_options)

-- esc alternaties
map('i', 'jj', '<ESC>')
map('i', 'jk', '<ESC>')

-- tabs
map('n', '<C-w>T', '<cmd>tabclose<CR>')
map('n', '<C-w>t', '<cmd>tabnew<CR>')
map('n', '<C-S-Right>', '<cmd>tabn<CR>')
map('i', '<C-S-Right>', '<ESC><cmd>tabn<CR>')
map('n', '<C-S-Left>', '<cmd>tabp<CR>')
map('i', '<C-S-Left>', '<ESC><cmd>tabp<CR>')

-- windows
map('n', '<S-Down>', '<C-w>2-')
map('n', '<S-Left>', '<C-w>2<')
map('n', '<S-Right>', '<C-w>2>')
map('n', '<S-Up>', '<C-w>2+')
--
-- Better window navigation
map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
map('n', '<C-l>', '<C-w>l')


-- windows
map("n", "<leader>ww", "<C-W>p", { desc = "Other window" })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete window" })
map("n", "<leader>w-", "<C-W>s", { desc = "Split window below" })
map("n", "<leader>w|", "<C-W>v", { desc = "Split window right" })
map("n", "<leader>-", "<C-W>s", { desc = "Split window below" })
map("n", "<leader>|", "<C-W>v", { desc = "Split window right" })

-- terminal
map('n', '<leader>tt', '<cmd>terminal<CR>')

-- Tab to switch buffers in Normal mode
-- map("n", "<Tab>", ":bnext<CR>")
-- map("n", "<S-Tab>", ":bprevious<CR>")

-- Easier file save
-- map("n", "<Leader>w", "<cd>:w<CR>")
map('n', '<C-s>', '<cmd>silent w<CR>', { silent = true })
map('i', '<C-s>', '<ESC>:silent w<CR>')
map("n", "<leader>wq", ":wq<CR>", { desc = "Save and quit" })

-- Move selected line / block of text in visual mode
map("x", "K", ":move '<-2<CR>gv-gv", default_options)
map("x", "J", ":move '>+1<CR>gv-gv", default_options)

map('n', '<leader>tq', '<cmd>lua require("functions").toggle_qf()<CR>', default_options)


-- tabs
map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Last Tab" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "First Tab" })
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New Tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close Tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })
map("n", "<leader><tab>n", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>p", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })


-- clear highlight search
map("n", "<leader>cs", "<cmd>noh<cr>", { silent = true, desc = "Clear Search highlight" })

-- format json files with jq
map("n", "<leader>jf", "<cmd>%!jq '.' <cr>", { silent = true, desc = "Format JSON" })
-- format markdown files with mdformat (GFM)
map("n", "<leader>mf", "<cmd>%!mdformat -<cr>", { silent = true, desc = "Format Markdown (GFM)" })
-- completion
-- Tab to go down the menu (if visible), otherwise insert a normal tab
vim.keymap.set("i", "<Tab>", function()
  return vim.fn.pumvisible() ~= 0 and "<C-n>" or "<Tab>"
end, { expr = true, desc = "Next completion item / Tab" })

-- Shift-Tab to go up the menu
vim.keymap.set("i", "<S-Tab>", function()
  return vim.fn.pumvisible() ~= 0 and "<C-p>" or "<S-Tab>"
end, { expr = true, desc = "Previous completion item" })

vim.keymap.set("i", "<CR>", function()
  if vim.fn.pumvisible() ~= 0 then
    -- If an item is actively highlighted, confirm with Ctrl-Y
    if vim.fn.complete_info()["selected"] ~= -1 then
      return "<C-y>"
    else
      -- If menu is open but nothing is chosen, close menu and insert newline
      return "<C-e><CR>"
    end
  end
  return "<CR>"
end, { expr = true, desc = "Confirm completion / Newline" })

-- this is to export the recipes on the recetario project
vim.keymap.set('n', '<leader>re', function()
  local current_file = vim.fn.expand('%:p')
  local file_name = vim.fn.expand('%:t:r') 
  local ft = vim.bo.filetype

  if ft ~= 'markdown' and ft ~= 'org' then
    vim.notify('Not a Markdown or Org file!', vim.log.levels.WARN)
    return
  end

  -- FIX: Force search upward explicitly from the current file's absolute path
  -- If current_file is empty (new buffer), it falls back to the Editor CWD
  local search_start = (current_file ~= "") and current_file or vim.fn.getcwd()
  
  local project_root = vim.fs.root(search_start, { '.git', 'pyproject.toml', 'requirements.txt' })
  
  -- Fallback 1: Try the directory of the current file if no project root marker matches
  if not project_root and current_file ~= "" then
    project_root = vim.fn.expand('%:p:h')
  end
  
  -- Fallback 2: Ultimate fallback to Neovim's working directory
  if not project_root then
    project_root = vim.fn.getcwd()
  end

  local output_dir = project_root .. '/recetas/PDFs/'

  -- CRITICAL SAFETY CHECK: Bail out if directory doesn't exist
  if vim.fn.isdirectory(output_dir) == 0 then
    vim.notify('Aborted: "PDFs/" directory not found in project root!', vim.log.levels.ERROR)
    return
  end

  -- Double Check: Bail out if styles.typ is missing from root
  local styles_path = project_root .. '/styles.typ'
  if vim.fn.filereadable(styles_path) == 0 then
    vim.notify('Aborted: "styles.typ" not found at root: ' .. project_root, vim.log.levels.ERROR)
    return
  end

  local output_file = output_dir .. file_name .. '.pdf'

  -- Build and execute the command safely with the modern citations filter
  local cmd = string.format('pandoc "%s" --from markdown-yaml_metadata_block-citations -o "%s" --pdf-engine=typst -H "%s"', current_file, output_file, styles_path)
  
  vim.notify('Compiling to Project PDFs Folder...')
  
  vim.fn.jobstart(cmd, {
    on_exit = function(_, exit_code)
      if exit_code == 0 then
        local relative_path = vim.fn.fnamemodify(output_file, ':.')
        vim.notify('PDF saved to: ' .. relative_path, vim.log.levels.INFO)
      else
        vim.notify('PDF generation failed.', vim.log.levels.ERROR)
      end
    end
  })
end, { desc = 'Compile Markdown/Org to Project PDFs folder safely' })
