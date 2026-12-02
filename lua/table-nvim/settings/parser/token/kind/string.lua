local TokenKind = require('table-nvim.settings.parser.token.token_kind')
local ParseError = require('table-nvim.settings.parser.error')

---Text in double quotes, like `"Unit price"`.
---@class (exact) String : TokenKind
local String = setmetatable({ name = 'String' }, TokenKind)

function String:starts_with(char)
  return char == '"'
end

---@param lexer Lexer
---@return Token
function String:read(lexer)
  local first = lexer.pos

  lexer:advance()
  local char = lexer:peek()

  while char and char ~= '"' and char ~= '\n' do
    lexer:advance()
    char = lexer:peek()
  end

  if char ~= '"' then
    error(ParseError:new(ParseError.Kind.UnterminatedString, lexer:token(self, first)))
  end

  lexer:advance()
  return lexer:token(self, first)
end

function String:value(text)
  return text:sub(2, -2)
end

return String
