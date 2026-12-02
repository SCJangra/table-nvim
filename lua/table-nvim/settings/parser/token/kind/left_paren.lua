local TokenKind = require('table-nvim.settings.parser.token.token_kind')

---`(`, opens the arguments of a command.
---@class (exact) LeftParen : TokenKind
local LeftParen = setmetatable({ name = 'LeftParen', symbol = '(' }, TokenKind)

function LeftParen:starts_with(char)
  return char == '('
end

function LeftParen:read(lexer)
  return self:read_one(lexer)
end

return LeftParen
