local utils = require('table-nvim.utils')
local MdTable = require('table-nvim.md_table')
local conf = require('table-nvim.config')
local maps = require('table-nvim.keymaps')
local TableNode = require('table-nvim.table_node')


local api = vim.api

local group_id = api.nvim_create_augroup('table-nvim', { clear = true })

local M = {}


---Format the table under the cursor.
function M.render()
  local root = TableNode.get_root(utils.get_node())
  if not root then return end

  MdTable:new(root):render()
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
