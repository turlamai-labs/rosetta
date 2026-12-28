#lang racket/base

;; Lexer for the C subset. Produces a flat list of tokens ending in 'eof'; the
;; parser turns them into a tree. There is no preprocessor: rosetta's C is the
;; language as the compiler sees it after preprocessing, so no macros and no
;; "#" directives. Positions are 1-based and point at the first character of
;; the token.

(require racket/contract racket/set racket/string)

(provide
 (contract-out
  [token? (-> any/c boolean?)]
  [token-kind (-> token? (or/c 'ident 'keyword 'int 'float 'string 'char 'punct 'eof))]
  [token-text (-> token? string?)]
  [token-line (-> token? exact-positive-integer?)]
  [token-column (-> token? exact-positive-integer?)]
  [tokenize (-> string? (listof token?))]
  [exn:fail:rosetta? (-> any/c boolean?)]
  [exn:fail:rosetta-line (-> exn:fail:rosetta? exact-positive-integer?)]
  [exn:fail:rosetta-column (-> exn:fail:rosetta? exact-positive-integer?)]))

(struct token (kind text line column) #:transparent)

;; Lexical errors carry the position so a driver can print a caret.
(struct exn:fail:rosetta exn:fail (line column)
  #:extra-constructor-name exn:fail:rosetta
  #:transparent)

(define c-keywords
  (set "auto" "break" "case" "char" "const" "continue" "default" "do" "double"
       "else" "enum" "extern" "float" "for" "goto" "if" "inline" "int" "long"
       "register" "restrict" "return" "short" "signed" "sizeof" "static"
       "struct" "switch" "typedef" "union" "unsigned" "void" "volatile"
       "_Bool" "_Alignof" "while" "true" "false" "nullptr"))

;; Longest match first: three characters, then two, then one.
(define punct3 '("..." "<<=" ">>="))
(define punct2 '("->" "++" "--" "<<" ">>" "<=" ">=" "==" "!=" "&&" "||"
                 "+=" "-=" "*=" "/=" "%=" "&=" "|=" "^="))
(define punct1 (string->list "+-*/%&|^~!<>=?:;,.()[]{}"))

(define (ident-start? c) (or (char-alphabetic? c) (char=? c #\_)))
(define (ident-part? c)  (or (char-alphabetic? c) (char-numeric? c) (char=? c #\_)))
(define (digit? c) (and c (char-numeric? c)))
(define (hex-digit? c)
  (or (digit? c) (memv c '(#\a #\b #\c #\d #\e #\f #\A #\B #\C #\D #\E #\F))))

;; -- position bookkeeping -------------------------------------------------

;; Index of the first character of each line; the vector is the source of
;; truth for line and column, so the scanner never mutates a counter.
(define (line-starts src)
  (define n (string-length src))
  (for/fold ([acc '(0)] #:result (list->vector (reverse acc)))
          ([i (in-range 0 n)])
    (if (char=? (string-ref src i) #\newline)
        (cons (add1 i) acc)
        acc)))

(define (line-of starts i)
  (for/sum ([s (in-vector starts)] #:when (<= s i)) 1))

(define (column-of starts i)
  (define ls (for/last ([s (in-vector starts)] #:when (<= s i)) s))
  (add1 (- i ls)))

;; -- scanner ----------------------------------------------------------------

(define (tokenize src)
  (define n (string-length src))
  (define starts (line-starts src))

  (define (ref i) (string-ref src i))
  (define (at i expected)
    (and (< i n) (if (char? expected) (char=? (ref i) expected) (memv (ref i) expected))))
  (define (matches? i s)
    (and (<= (+ i (string-length s)) n)
         (for/and ([k (in-range 0 (string-length s))])
           (char=? (ref (+ i k)) (string-ref s k)))))

  (define (fail i msg)
    (raise (exn:fail:rosetta
            (format "tokenize: ~a at line ~a, column ~a"
                    msg (line-of starts i) (column-of starts i))
            (current-continuation-marks)
            (line-of starts i)
            (column-of starts i))))

  (define (push kind start end out)
    (cons (token kind (substring src start end)
                 (line-of starts start) (column-of starts start))
          out))

  (define (skip-while pred i)
    (if (and (< i n) (pred (ref i))) (skip-while pred (add1 i)) i))

  (define (skip-line-comment i)
    (if (or (>= i n) (char=? (ref i) #\newline)) i (skip-line-comment (add1 i))))

  (define (skip-block-comment i)
    (cond
      [(>= i n) (fail i "unterminated block comment")]
      [(and (at i #\*) (at (add1 i) #\/)) (+ i 2)]
      [else (skip-block-comment (add1 i))]))

  ;; Shared by string and character literals: backslash escapes the next
  ;; character, so "\\" or '\"' never ends the literal. An unterminated
  ;; literal is reported at its opening quote.
  (define (skip-quoted i closer start)
    (cond
      [(>= i n) (fail start (format "unterminated ~a literal" (if (eq? closer #\") "string" "character")))]
      [(at i #\\) (skip-quoted (+ i 2) closer start)]
      [(at i closer) (add1 i)]
      [else (skip-quoted (add1 i) closer start)]))

  (define (scan-ident i out)
    (define j (skip-while ident-part? (add1 i)))
    (define text (substring src i j))
    (push (if (set-member? c-keywords text) 'keyword 'ident) i j out))

  (define (number-end i)
    (define hex? (and (at i #\0) (at (add1 i) '(#\x #\X))))
    (define digits-end
      (if hex?
          (skip-while hex-digit? (+ i 2))
          (skip-while (lambda (c) (or (digit? c) (char=? c #\.))) (add1 i))))
    (skip-while (lambda (c) (memv c '(#\u #\U #\l #\L))) digits-end))

  (define (scan-number i out)
    (define j (number-end i))
    (define text (substring src i j))
    (define float? (and (not (string-prefix? "0x" text))
                        (not (string-prefix? "0X" text))
                        (string-contains? text ".")))
    (push (if float? 'float 'int) i j out))

  ;; Returns (cons length new-out), so the caller can advance past the token.
  (define (scan-punct i out)
    (define three (findf (lambda (s) (matches? i s)) punct3))
    (define two   (findf (lambda (s) (matches? i s)) punct2))
    (cond
      [three (cons 3 (push 'punct i (+ i 3) out))]
      [two   (cons 2 (push 'punct i (+ i 2) out))]
      [(memv (ref i) punct1) (cons 1 (push 'punct i (add1 i) out))]
      [else (fail i (format "unexpected character ~s" (ref i)))]))

  (let loop ([i 0] [out '()])
    (cond
      [(>= i n)
       (reverse (cons (token 'eof "" (line-of starts n) (column-of starts n)) out))]
      [(char-whitespace? (ref i)) (loop (add1 i) out)]
      [(matches? i "//") (loop (skip-line-comment (+ i 2)) out)]
      [(matches? i "/*") (loop (skip-block-comment (+ i 2)) out)]
      [(ident-start? (ref i)) (loop (skip-while ident-part? (add1 i)) (scan-ident i out))]
      [(digit? (ref i)) (loop (number-end i) (scan-number i out))]
      [(at i #\") (define j (skip-quoted (add1 i) #\" i)) (loop j (push 'string i j out))]
      [(at i #\') (define j (skip-quoted (add1 i) #\' i)) (loop j (push 'char i j out))]
      [else (define r (scan-punct i out)) (loop (+ i (car r)) (cdr r))])))
