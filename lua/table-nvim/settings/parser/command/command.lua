---Base class of the commands.
---@class (exact) Command
local Command = {}

---@diagnostic disable-next-line: inject-field
Command.__index = Command

---Merge a later command of the same kind into this one.
---@param _ Command
function Command:merge(_)
  error('every command implements `merge`')
end

---Apply the command to a table.
---@param _ MdTable
function Command:apply(_)
  error('every command implements `apply`')
end

return Command
