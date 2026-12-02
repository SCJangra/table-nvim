local TokenKind = require('table-nvim.settings.parser.token.token_kind')
local ascii = require('table-nvim.settings.parser.ascii')

---A run of whitespace other than newlines.
---@class (exact) Whitespace : TokenKind
local Whitespace = setmetatable({ name = 'Whitespace' }, TokenKind)

function Whitespace:starts_with(char)
  return char ~= '\n' and ascii.is_whitespace(char)
end

function Whitespace:read(lexer)
  return self:read_while(lexer)
end

function Whitespace:is_skipped()
  return true
end

return Whitespace
