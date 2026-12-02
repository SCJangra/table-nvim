---All kinds of `ParseError`, by name.
return {
  UnexpectedToken = require('table-nvim.settings.parser.error.kind.unexpected_token'),
  InvalidChar = require('table-nvim.settings.parser.error.kind.invalid_char'),
  UnterminatedString = require('table-nvim.settings.parser.error.kind.unterminated_string'),
  UnknownCommand = require('table-nvim.settings.parser.error.kind.unknown_command'),
  UnknownColumn = require('table-nvim.settings.parser.error.kind.unknown_column'),
}
