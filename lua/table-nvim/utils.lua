local M = {}

---Returns the markdown node under the cursor.
---@param opts? vim.treesitter.get_node.Opts
---@return TSNode?
function M.get_node(opts)
  local parser = vim.treesitter.get_parser(0, 'markdown', { error = false })
  if not parser then return nil end

  parser:parse()

  return vim.treesitter.get_node(vim.tbl_extend('force', { lang = 'markdown' }, opts or {}))
end

---Iterate over all children of a treesitter node.
---@param node TSNode
---@return fun(): integer?, TSNode?
function M.iter_children(node)
  local n = node:child_count()
  local i = -1
  return function()
    i = i + 1
    if i < n then return i + 1, node:child(i) end
  end
end

---Iterate over all named children of a treesitter node.
---@param node TSNode
---@return fun(): integer?, TSNode?
function M.iter_named_children(node)
  local n = node:named_child_count()
  local i = -1
  return function()
    i = i + 1
    if i < n then return i + 1, node:named_child(i) end
  end
end

return M
