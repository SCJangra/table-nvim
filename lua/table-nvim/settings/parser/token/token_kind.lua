---Base class of the token kinds.
---@class (exact) TokenKind
---@field name string The name of the kind, as it is written in `Token.Kind`.
---@field symbol string? The character of a single character kind, shown in messages.
local TokenKind = {}

---@diagnostic disable-next-line: inject-field
TokenKind.__index = TokenKind

---Does a token of this kind start with the character.
---@param _ string The character.
---@return boolean
function TokenKind:starts_with(_)
  return false
end

---Read a token of this kind.
---@param _ Lexer
---@return Token
function TokenKind:read(_)
  error(('%s tokens are not read from the input'):format(self.name))
end

---The kind as shown in messages.
---@return string
function TokenKind:display()
  return ('`%s`'):format(self.symbol or self.name)
end

---Does the parser skip this kind.
---@return boolean
function TokenKind:is_skipped()
  return false
end

---Value of a token from its text.
---@param text string The text of the token.
---@return string
function TokenKind:value(text)
  return text
end

---Read a one character token.
---@param lexer Lexer
---@return Token
function TokenKind:read_one(lexer)
  local first = lexer.pos
  lexer:advance()
  return lexer:token(self, first)
end

---Read while `starts_with` matches.
---@param lexer Lexer
---@return Token
function TokenKind:read_while(lexer)
  local first = lexer.pos
  local char = lexer:peek()

  while char and self:starts_with(char) do
    lexer:advance()
    char = lexer:peek()
  end

  return lexer:token(self, first)
end

return TokenKind
