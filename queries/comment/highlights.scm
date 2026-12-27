; Set priority of 150 to prevent being overridden by LSP semantic highlighting.
; `(#set! "priority" 150)` added to each paragraph.
; https://github.com/neovim/neovim/pull/15114
; https://github.com/nvim-treesitter/nvim-treesitter/blob/main/runtime/queries/comment/highlights.scm
; Derived from nvim-treesitter, licensed under the Apache License 2.0:
; https://github.com/nvim-treesitter/nvim-treesitter/blob/master/LICENSE

((name) @comment.todo @nospell
  (#any-of? @comment.todo "TODO" "WIP")
  (#set! "priority" 150))

((name) @comment.note @nospell
  (#any-of? @comment.note "NOTE" "XXX" "INFO" "DOCS" "PERF" "TEST")
  (#set! "priority" 150))

((name) @comment.warning @nospell
  (#any-of? @comment.warning "HACK" "WARNING" "WARN" "FIX")
  (#set! "priority" 150))

((name) @comment.error @nospell
  (#any-of? @comment.error "FIXME" "BUG" "ERROR")
  (#set! "priority" 150))

((tag
  (name) @_name
  ("(" @punctuation.bracket
    (user) @constant
    ")" @punctuation.bracket)?
  ":" @punctuation.delimiter)
  (#any-of? @_name
    "TODO" "WIP" "NOTE" "XXX" "INFO" "DOCS" "PERF" "TEST" "HACK" "WARNING" "WARN" "FIX" "FIXME"
    "BUG" "ERROR")
  (#set! "priority" 150))

((issue) @number
  (#set! "priority" 150))

((uri) @string.special.url @nospell
  (#set! "priority" 150))
