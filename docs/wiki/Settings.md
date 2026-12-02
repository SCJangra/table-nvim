# Settings

A table can have settings, written in an HTML comment on the line right above
it.

```markdown
<!-- table-nvim: sort(Price, desc) -->
| Item   | Price |
| ------ | ----- |
| Coffee | 4.5   |
| Tea    | 3     |
```

## Defining settings

The settings comment starts with `<!-- table-nvim:` and ends with `-->`. There
must be no blank line between the comment and the table. The comment can span
several lines:

```markdown
<!-- table-nvim:
sort(Name)
sort(Price, desc)
-->
| Name | Price |
| ---- | ----- |
```

The settings are applied every time the table is formatted.

## Syntax

Settings are a list of commands, separated by `;` or line breaks:

```markdown
<!-- table-nvim: sort(Name); sort(Price, desc) -->
```

A command is a lowercase name followed by its arguments in parentheses, like
`sort(Name, desc)`. Arguments are separated by `,`.

Column names must match the header exactly, including case. Names with anything
other than the letters `a`-`z` and `A`-`Z` must be put in double quotes:

```markdown
<!-- table-nvim: sort("Unit price", desc) -->
```

A quoted name must end on the line it starts on, and can't contain `"`.

## Commands

### `sort(column, ...[, order])`

Sorts the body rows by the columns, the first one first. `order` is `asc` (the
default) or `desc`, and applies to all columns of the command:

```markdown
<!-- table-nvim: sort(Price, Name, desc) -->
```

With multiple `sort` commands, the first one decides the order, and each later
one orders the rows that are equal in the ones before it:

```markdown
<!-- table-nvim: sort(Price, desc); sort(Name) -->
```

This sorts by `Price` in descending order, then by `Name` in ascending order.

A column named `asc` or `desc` must be quoted when it comes last, after other
columns.
