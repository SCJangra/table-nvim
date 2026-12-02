;; extends

; Same as the markdown one, for when the html parser highlights the comment.
((comment) @injection.content
  (#lua-match? @injection.content "^<!%-%- table%-nvim:.*%-%->")
  (#offset! @injection.content 0 16 0 0)
  (#set! injection.language "lua"))
