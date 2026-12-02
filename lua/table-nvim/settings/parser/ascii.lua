
local M = {}

---Is the character `a`-`z`.
---@param char string The character to check.
function M.is_lowercase(char)
  return #char == 1 and char >= 'a' and char <= 'z'
end

---Is the character `A`-`Z`.
---@param char string The character to check.
function M.is_uppercase(char)
  return #char == 1 and char >= 'A' and char <= 'Z'
end

---Is the character a letter.
---@param char string The character to check.
function M.is_alphabetic(char)
  return M.is_lowercase(char) or M.is_uppercase(char)
end

---Is the character whitespace.
---@param char string The character to check.
function M.is_whitespace(char)
  return char == ' ' or char == '\t' or char == '\n' or char == '\r' or char == '\f'
end

return M
