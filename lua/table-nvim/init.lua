local utils = require('table-nvim.utils')
local MdTable = require('table-nvim.md_table')
local conf = require('table-nvim.config')
local maps = require('table-nvim.keymaps')
local settings = require('table-nvim.settings')
local SortOrder = require('table-nvim.settings.parser.command.sort.order.sort_order')

local api = vim.api

local group_id = api.nvim_create_augroup('table-nvim', { clear = true })

local M = {}

---The highlight of the sort symbols in headers.
function M.set_highlights()
  api.nvim_set_hl(0, SortOrder.highlight, { link = 'Special', default = true })
end

M.set_highlights()
-- A color scheme clears it
api.nvim_create_autocmd('ColorScheme', { group = group_id, callback = M.set_highlights })

---Format the table under the cursor and apply its settings.
function M.render()
  local root = settings.find_table(utils.get_node())
  if not root then return end

  local t = MdTable:new(root)

  local comment = settings.Comment:from_table(root)

  if comment then
    local commands, err = comment:parse()
    if commands then err = settings.apply(t, commands) end

    if err then
      vim.notify(comment:format_error(err), vim.log.levels.ERROR)
      -- Render without settings
      t = MdTable:new(root)
    end
  end

  t:render()
end

api.nvim_create_autocmd({ 'FileType' }, {
  group = group_id,
  callback = function(opts)
    if vim.bo[opts.buf].buftype ~= '' or not conf.supports_ft(vim.bo[opts.buf].filetype) then return end

    api.nvim_clear_autocmds({ group = group_id, buffer = opts.buf })
    api.nvim_create_autocmd({ 'InsertLeave' }, {
      group = group_id,
      buffer = opts.buf,
      callback = function() M.render() end,
    })
    maps.set_keymaps(opts.buf)
  end
})

---Setup the plugin.
---@param config TableNvimConfig?
function M.setup(config)
  conf.set_config(config)
end

return M
