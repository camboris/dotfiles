-- Cooklang support: treesitter highlighting + frontmatter colours.
--
-- The cooklang grammar parses YAML frontmatter as plain `step` nodes, so there
-- are no keys/values to capture with a query. Paint them with extmarks instead.

local ns = vim.api.nvim_create_namespace('cook_metadata')

local function paint_metadata(buf)
  if not vim.api.nvim_buf_is_loaded(buf) then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  if not lines[1] or not lines[1]:match('^%-%-%-%s*$') then
    return
  end

  local in_list = false
  for i = 2, #lines do
    local line = lines[i]
    if line:match('^%-%-%-%s*$') then
      break
    end

    local indent, key = line:match('^(%s*)([%w_.-]+):')
    if key then
      local key_col = #indent
      vim.api.nvim_buf_set_extmark(buf, ns, i - 1, key_col, {
        end_col = key_col + #key,
        hl_group = '@property',
        priority = 110,
      })

      local colon = key_col + #key + 1
      local value_start = line:find('%S', colon + 1)
      if value_start then
        vim.api.nvim_buf_set_extmark(buf, ns, i - 1, value_start - 1, {
          end_col = #line,
          hl_group = '@string',
          priority = 110,
        })
        in_list = false
      else
        in_list = true
      end
    elseif in_list then
      local dash = line:find('%-%s+%S')
      if dash then
        vim.api.nvim_buf_set_extmark(buf, ns, i - 1, dash - 1, {
          end_col = dash,
          hl_group = '@punctuation.special',
          priority = 110,
        })
        local value_start = line:find('%S', dash + 1)
        if value_start then
          vim.api.nvim_buf_set_extmark(buf, ns, i - 1, value_start - 1, {
            end_col = #line,
            hl_group = '@string',
            priority = 110,
          })
        end
      else
        in_list = false
      end
    end
  end
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'cook',
  callback = function(ev)
    -- snacks.quickfile only starts treesitter for the buffer open at startup,
    -- and `cook` has no bundled ftplugin, so start it for every recipe buffer.
    local lang = vim.treesitter.language.get_lang(ev.match)
    if lang then
      pcall(vim.treesitter.start, ev.buf, lang)
    end
    paint_metadata(ev.buf)
  end,
})

vim.api.nvim_create_autocmd({ 'TextChanged', 'InsertLeave' }, {
  callback = function()
    if vim.bo.filetype == 'cook' then
      paint_metadata(0)
    end
  end,
})
