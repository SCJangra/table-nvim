local TokenKind = require('table-nvim.settings.parser.token.token_kind')
local ascii = require('table-nvim.settings.parser.ascii')

---A run of letters.
---@class (exact) Word : TokenKind
local Word = setmetatable({ name = 'Word' }, TokenKind)

function Word:starts_with(char)
  return ascii.is_alphabetic(char)
end

function Word:read(lexer)
  return self:read_while(lexer)
end

return Word
