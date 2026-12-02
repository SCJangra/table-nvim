---A piece of the input.
---@class (exact) Token
---@field kind TokenKind Kind of the token.
---@field text string The token text.
---@field pos number Token position in the input string.
---@field Kind table<string, TokenKind> All token kinds.
local Token = {
  Kind = require('table-nvim.settings.parser.token.kind'),
}

---@diagnostic disable-next-line: inject-field
Token.__index = Token

---@param kind TokenKind Kind of the token.
---@param text string The token text.
---@param pos number Token position in the input string.
---@return Token
function Token:new(kind, text, pos)
  local m = {
    kind = kind,
    text = text,
    pos = pos,
  }

  return setmetatable(m, self)
end

---@return string
function Token:value()
  return self.kind:value(self.text)
end

return Token
