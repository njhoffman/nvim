; extends

; A lone `-` under a list item is a list item being typed, not a heading underline
; (lua/modules/markdown/pending_item.lua)
((list_item
  (setext_heading
    (paragraph) @markup.list.pending
    (setext_h2_underline) @markup.list))
  (#lua-match? @markup.list "^%s*%-%s*$")
  (#set! priority 110))
