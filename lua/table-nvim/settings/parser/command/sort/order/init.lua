local M = {
  Asc = require('table-nvim.settings.parser.command.sort.order.asc'),
  Desc = require('table-nvim.settings.parser.command.sort.order.desc'),
}

M.by_name = {
  asc = M.Asc,
  desc = M.Desc,
}

return M
