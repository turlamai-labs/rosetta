#lang racket/base

;; Lexer tests: every token class, positions and errors.

(require rackunit racket/list
         "../rosetta/c/lexer.rkt")

(check-equal? (map token-text (tokenize "int main(void) { return 0; }"))
              '("int" "main" "(" "void" ")" "{" "return" "0" ";" "}" ""))

(check-equal? (map token-kind (tokenize "int main(void) { return 0; }"))
              '(keyword ident punct keyword punct punct keyword int punct punct eof))

(check-equal? (map token-text (tokenize "x <<= 0x10u; s = \"a\\\"b\"; c = '\\n';"))
              '("x" "<<=" "0x10u" ";" "s" "=" "\"a\\\"b\"" ";" "c" "=" "'\\n'" ";" ""))

(check-equal? (map token-kind (tokenize "0x10 1.5 42"))
              '(int float int eof))

;; Comments vanish; a token after a newline carries the new line number.
(define toks (tokenize "a // comment\nb /* multi\nline */ c"))
(check-equal? (map token-text toks) '("a" "b" "c" ""))
(check-equal? (map token-line toks) '(1 2 3 3))

(define pos (first (tokenize "  ab")))
(check-equal? (list (token-line pos) (token-column pos)) '(1 3))

;; Errors carry a position.
(define (lex-error s)
  (with-handlers ([exn:fail:rosetta? (lambda (e) (list (exn:fail:rosetta-line e)
                                                       (exn:fail:rosetta-column e)))])
    (tokenize s)
    'no-error))
(check-equal? (lex-error "a @") '(1 3))
(check-equal? (lex-error "\"unterminated") '(1 1))
(check-equal? (lex-error "\"a\\\"") '(1 1))
