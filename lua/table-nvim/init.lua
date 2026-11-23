local utils = require('table-nvim.utils')
local MdTable = require('table-nvim.md_table')
local conf = require('table-nvim.config')
local maps = require('table-nvim.keymaps')

local api = vim.api

local group_id = api.nvim_create_augroup('table-nvim', { clear = true })

local function render()
  local root = utils.get_tbl_root(utils.get_node());
  if not root then return end

  MdTable:new(root):render()
end

---Returns `true` if any part of the (possibly compound) filetype is one of the configured filetypes.
---@param ft string The filetype to check, e.g. `mail.markdown`.
local function is_supported_ft(ft)
  local fts = conf.get_config().filetypes
  return vim.iter(vim.split(ft, '.', { plain = true })):any(function(part)
    return vim.tbl_contains(fts, part)
  end)
end

api.nvim_create_autocmd({ 'FileType' }, {
  group = group_id,
  callback = function(opts)
    if vim.bo[opts.buf].buftype ~= '' or not is_supported_ft(vim.bo[opts.buf].filetype) then return end

    api.nvim_clear_autocmds({ group = group_id, buffer = opts.buf })
    api.nvim_create_autocmd({ 'InsertLeave' }, { group = group_id, buffer = opts.buf, callback = render })
    maps.set_keymaps(opts.buf)
  end
})

---Setup the plugin.
---@param config TableNvimConfig
local setup = function(config)
  conf.set_config(config)
end

return {
  setup = setup
}
