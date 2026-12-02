local TokenKind = require('table-nvim.settings.parser.token.token_kind')

---A newline, separates commands.
---@class (exact) Newline : TokenKind
local Newline = setmetatable({ name = 'Newline' }, TokenKind)

function Newline:starts_with(char)
  return char == '\n'
end

function Newline:read(lexer)
  return self:read_one(lexer)
end

return Newline
