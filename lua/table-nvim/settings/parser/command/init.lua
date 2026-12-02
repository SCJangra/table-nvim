local Sort = require('table-nvim.settings.parser.command.sort')
local ParseError = require('table-nvim.settings.parser.error')

---All commands.
local M = {}

M.Sort = Sort

M.by_name = {
  sort = M.Sort,
}

---Command named by a word.
---@param token Token The name of the command.
---@return Sort
function M.from_token(token)
  local command = M.by_name[token.text]
  if not command then error(ParseError:new(ParseError.Kind.UnknownCommand, token)) end

  return command
end

return M
