local Lexer = require('table-nvim.settings.parser.lexer')
local ParseError = require('table-nvim.settings.parser.error')
local Token = require('table-nvim.settings.parser.token')

local Kind = Token.Kind

---Tokens without whitespace.
---@class (exact) TokenStream
---@field lexer Lexer The lexer the tokens are read from.
local TokenStream = {}

---@diagnostic disable-next-line: inject-field
TokenStream.__index = TokenStream

---@param input string The text to read tokens from.
---@return TokenStream
function TokenStream:new(input)
  local m = {
    lexer = Lexer:new(input),
  }

  return setmetatable(m, self)
end

---@return Token
function TokenStream:next_token()
  local token = self.lexer:next()

  if token.kind:is_skipped() then return self:next_token() end

  return token
end

---Next token, which must be one of the given kinds.
---@param ... TokenKind The kinds of token that are valid here.
---@return Token
function TokenStream:next(...)
  local expected = { ... }
  local token = self:next_token()

  for _, kind in ipairs(expected) do
    if token.kind == kind then return token end
  end

  error(ParseError:new(ParseError.Kind.UnexpectedToken, token, expected))
end

---Arguments in parentheses, `(arg, arg, ...)`, each one of the given kinds.
---@param ... TokenKind The kinds of token an argument can be.
---@return Token[]
function TokenStream:arguments(...)
  self:next(Kind.LeftParen)
  local args = { self:next(...) }

  while self:next(Kind.Comma, Kind.RightParen).kind == Kind.Comma do
    table.insert(args, self:next(...))
  end

  return args
end

return TokenStream
