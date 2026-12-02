;; extends

; The settings comment is a comment, like the closing `-->` that the Lua injection sees. Its settings
; are highlighted as Lua on top of it.
((html_block) @comment
  (#lua-match? @comment "^<!%-%- table%-nvim:.*%-%->"))
