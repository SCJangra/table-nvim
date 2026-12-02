local ParseError = require('table-nvim.settings.parser.error')
local Token = require('table-nvim.settings.parser.token')

---Splits the input into tokens.
---@class (exact) Lexer
---@field input string The input text.
---@field pos number Position of the next character to read.
local Lexer = {}

---@diagnostic disable-next-line: inject-field
Lexer.__index = Lexer

---@param input string The text to split into tokens.
---@return Lexer
function Lexer:new(input)
  local m = { input = input, pos = 1 }
  return setmetatable(m, self)
end

---Current character.
---@return string?
function Lexer:peek()
  local char = self.input:sub(self.pos, self.pos)
  if char == '' then return nil end
  return char
end

function Lexer:advance()
  self.pos = self.pos + 1
end

---Token from `first` to the current character.
---@param kind TokenKind The kind of the token.
---@param first number Position of the first character of the token.
---@return Token
function Lexer:token(kind, first)
  return Token:new(kind, self.input:sub(first, self.pos - 1), first)
end

---Next token.
---@return Token
function Lexer:next()
  local char = self:peek()

  if not char then return Token:new(Token.Kind.End, '', self.pos) end

  for _, kind in pairs(Token.Kind) do
    if kind:starts_with(char) then return kind:read(self) end
  end

  -- Whole UTF-8 character
  local text = self.input:match('^[%z\1-\127\194-\244][\128-\191]*', self.pos) or char
  local token = Token:new(Token.Kind.Invalid, text, self.pos)
  error(ParseError:new(ParseError.Kind.InvalidChar, token))
end

return Lexer
