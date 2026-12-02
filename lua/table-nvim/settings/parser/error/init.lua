local fn = vim.fn

---An error in the settings.
---@class (exact) ParseError
---@field kind ParseErrorKind The kind of error.
---@field token Token The token that caused the error. Its position is the position of the error.
---@field expected TokenKind[]? The kinds of token that would have been valid instead.
---@field Kind table<string, ParseErrorKind> All error kinds.
local ParseError = {
  Kind = require('table-nvim.settings.parser.error.kind'),
}

---@diagnostic disable-next-line: inject-field
ParseError.__index = ParseError

---@param kind ParseErrorKind The kind of error.
---@param token Token The token that caused the error.
---@param expected TokenKind[]? The kinds of token that would have been valid instead.
---@return ParseError
function ParseError:new(kind, token, expected)
  local m = {
    kind = kind,
    token = token,
    expected = expected,
  }

  return setmetatable(m, self)
end

---@return string
function ParseError:describe()
  return self.kind:describe(self)
end

---Format the error like a Rust compiler error.
---@param line string The line of text with the error.
---@param lnum number The line number to show.
---@param col number The 0-based byte column of the token in `line`.
---@return string
function ParseError:format(line, lnum, col)
  local number = tostring(lnum)
  local gutter = (' '):rep(#number)
  -- Pad by display width and keep tabs, so `^` lines up
  local padding = line:sub(1, col):gsub('[^\t]+', function(text) return (' '):rep(fn.strwidth(text)) end)
  local marker = ('^'):rep(math.max(fn.strwidth(self.token.text), 1))

  return table.concat({
    ('%s |'):format(gutter),
    ('%s | %s'):format(number, line),
    ('%s | %s%s %s'):format(gutter, padding, marker, self:describe()),
  }, '\n')
end

return ParseError
