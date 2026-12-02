local Token = require('table-nvim.settings.parser.token')
local ParseError = require('table-nvim.settings.parser.error')
local Command = require('table-nvim.settings.parser.command.command')
local Order = require('table-nvim.settings.parser.command.sort.order')

local Kind = Token.Kind

---A column to sort by.
---@class (exact) SortKey
---@field column Token The name of the column, as it is written in the settings.
---@field order SortOrder The order to sort the column in.

---A `sort(column, ...[, order])` command. All sorts merge into one.
---@class (exact) Sort : Command
---@field keys SortKey[] The columns to sort by, the first one first.
---@field Order table All sort orders, with `by_name` to find one by name.
---@field parse fun(stream: TokenStream): Sort Parse the arguments of a `sort` command.
local Sort = setmetatable({
  Order = Order,
}, Command)

---@diagnostic disable-next-line: inject-field
Sort.__index = Sort

---@param keys SortKey[] The columns to sort by, the first one first.
---@return Sort
function Sort:new(keys)
  local m = {
    keys = keys,
  }

  return setmetatable(m, self)
end

---Parse `(column, ...[, order])` and the separator after it.
---@param stream TokenStream
---@return Sort
function Sort.parse(stream)
  local columns = stream:arguments(Kind.Word, Kind.String)
  local last = columns[#columns]
  local order = Order.Asc

  -- A last unquoted `asc` or `desc` is the order
  if #columns > 1 and last.kind == Kind.Word and Order.by_name[last.text] then
    order = Order.by_name[table.remove(columns).text]
  end

  stream:next(Kind.Semicolon, Kind.Newline, Kind.End)

  local keys = {}
  for i, column in ipairs(columns) do keys[i] = { column = column, order = order } end

  return Sort:new(keys)
end

---Merge a later sort into this one, so its columns are sorted by after these.
---@param other Sort
function Sort:merge(other)
  vim.list_extend(self.keys, other.keys)
end

---Sort the table by the columns.
---@param t MdTable
function Sort:apply(t)
  local keys = {}

  for i, key in ipairs(self.keys) do
    local col = t:find_column(key.column:value())
    if not col then error(ParseError:new(ParseError.Kind.UnknownColumn, key.column)) end

    keys[i] = { col = col, order = key.order }
  end

  t:sort(keys)
end

return Sort
