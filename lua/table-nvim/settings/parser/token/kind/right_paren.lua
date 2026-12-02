local TokenKind = require('table-nvim.settings.parser.token.token_kind')

---`)`, closes the arguments of a command.
---@class (exact) RightParen : TokenKind
local RightParen = setmetatable({ name = 'RightParen', symbol = ')' }, TokenKind)

function RightParen:starts_with(char)
  return char == ')'
end

function RightParen:read(lexer)
  return self:read_one(lexer)
end

return RightParen
