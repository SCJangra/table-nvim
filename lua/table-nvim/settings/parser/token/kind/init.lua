---All token kinds, by name.
return {
  Word = require('table-nvim.settings.parser.token.kind.word'),
  LeftParen = require('table-nvim.settings.parser.token.kind.left_paren'),
  RightParen = require('table-nvim.settings.parser.token.kind.right_paren'),
  Comma = require('table-nvim.settings.parser.token.kind.comma'),
  Semicolon = require('table-nvim.settings.parser.token.kind.semicolon'),
  Newline = require('table-nvim.settings.parser.token.kind.newline'),
  String = require('table-nvim.settings.parser.token.kind.string'),
  Whitespace = require('table-nvim.settings.parser.token.kind.whitespace'),
  Invalid = require('table-nvim.settings.parser.token.kind.invalid'),
  End = require('table-nvim.settings.parser.token.kind.end'),
}
