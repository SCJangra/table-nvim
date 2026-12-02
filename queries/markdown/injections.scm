;; extends

; Highlight the settings comment as Lua, which its syntax is valid as. The closing `-->` is a
; Lua comment.
((html_block) @injection.content
  (#lua-match? @injection.content "^<!%-%- table%-nvim:.*%-%->")
  (#offset! @injection.content 0 16 0 0)
  (#set! injection.language "lua"))
