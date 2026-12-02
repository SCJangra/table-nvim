local Command = require('table-nvim.settings.parser.command')
local Token = require('table-nvim.settings.parser.token')
local TokenStream = require('table-nvim.settings.parser.stream')
local ParseError = require('table-nvim.settings.parser.error')

local Kind = Token.Kind

local M = {}

---Parse all commands.
---@param stream TokenStream
---@return Command[]
function M.parse_commands(stream)
  local commands = {}

  local token = stream:next(Kind.Word, Kind.End, Kind.Semicolon, Kind.Newline)

  while token.kind ~= Kind.End do
    if token.kind == Kind.Word then table.insert(commands, Command.from_token(token).parse(stream)) end
    token = stream:next(Kind.Word, Kind.End, Kind.Semicolon, Kind.Newline)
  end

  return commands
end

---Parse the settings. Returns the error instead of throwing it.
---@param input string The text between the comment markers.
---@return Command[]? commands The commands, or `nil` if the input is not valid.
---@return ParseError? error Why the input is not valid.
function M.parse(input)
  local ok, result = pcall(M.parse_commands, TokenStream:new(input))

  if ok then return result end

  -- Not a parse error, rethrow
  if getmetatable(result) ~= ParseError then error(result, 0) end

  return nil, result
end

return M
