---@class (exact) TableNvimConfig Configuration of this plugin.
---@field padd_column_separators boolean Insert a space around column separators.
---@field filetypes string[] Filetypes to attach to. Compound filetypes match if any part is listed.
---@field mappings TableNvimMappings Keymappings. `next` and `prev` work in Normal and Insert mode. All other mappings work in Normal mode.
---@field sort_symbols TableNvimSortSymbols Shown in the header of a sorted column.

---@class (exact) TableNvimSortSymbols Symbols shown in the header of a sorted column.
---@field asc string Sorted in ascending order.
---@field desc string Sorted in descending order.

---@class (exact) TableNvimMappings Keymappings used in this plugin.
---@field next string Go to next cell.
---@field prev string Go to previous cell.
---@field insert_row_up string Insert a row above the current row.
---@field insert_row_down string Insert a row below the current row.
---@field move_row_up string Move the current row up.
---@field move_row_down string Move the current row down.
---@field insert_column_left string Insert a column to the left of current column.
---@field insert_column_right string Insert a column to the right of current column.
---@field move_column_left string Move the current column to the left.
---@field move_column_right string Move the current column to the right.
---@field insert_table string Insert a new table.
---@field insert_table_alt string Insert a new table that is not surrounded by pipes.
---@field delete_column string Delete the column under cursor.

local M = {}

---@type TableNvimConfig
local uconf = {
  padd_column_separators = true,
  filetypes = { 'markdown', 'mdx' },
  sort_symbols = {
    asc = '↑ ',
    desc = '↓ ',
  },
  mappings = {
    next = '<TAB>',
    prev = '<S-TAB>',
    insert_row_up = '<A-k>',
    insert_row_down = '<A-j>',
    move_row_up = '<A-S-k>',
    move_row_down = '<A-S-j>',
    insert_column_left = '<A-h>',
    insert_column_right = '<A-l>',
    move_column_left = '<A-S-h>',
    move_column_right = '<A-S-l>',
    insert_table = '<A-t>',
    insert_table_alt = '<A-S-t>',
    delete_column = '<A-d>',
  }
}

---Configure the plugin.
---@param config TableNvimConfig? Options to change; the defaults are used for the rest.
function M.set_config(config)
  uconf = vim.tbl_deep_extend('force', uconf, config or {})
end

---Returns the current configuration
---@return TableNvimConfig
function M.get_config()
  return uconf
end

---Is any part of the (possibly compound) filetype supported.
---@param ft string The filetype to check, e.g. `mail.markdown`.
---@return boolean
function M.supports_ft(ft)
  return vim.iter(vim.split(ft, '.', { plain = true })):any(function(part)
    return vim.tbl_contains(uconf.filetypes, part)
  end)
end

return M
