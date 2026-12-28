#lang racket/base

;; rosetta/main: the two language fronts. Nothing in here executes code by
;; itself; each sub-language owns its own pipeline.

(require "c/lexer.rkt"
         "scheme/interp.rkt")

(provide (all-from-out "c/lexer.rkt"
                       "scheme/interp.rkt"))
