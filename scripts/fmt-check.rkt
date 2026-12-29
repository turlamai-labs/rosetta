#lang racket/base

;; Format gate: formats every .rkt file with `raco fmt` and fails if any file
;; changes. Run from the repository root.

(require racket/system racket/file racket/string)

(define files
  (for/list ([f (in-directory ".")]
             #:when (let ([p (path->string f)])
                      (and (string-suffix? p ".rkt")
                           (not (regexp-match? #rx"(^|[\\\\/])(compiled|\\.git)([\\\\/]|$)" p)))))
    f))

(define changed
  (for/fold ([acc '()]) ([f (in-list files)])
    (define tmp (make-temporary-file "fmt~a"))
    (copy-file f tmp #t)
    (unless (system* (find-executable-path "raco") "fmt" (path->string tmp))
      (eprintf "raco fmt failed on ~a\n" f)
      (delete-directory/files tmp)
      (exit 1))
    (define before (file->bytes f))
    (define after (file->bytes tmp))
    (delete-directory/files tmp)
    (if (equal? before after) acc (cons f acc))))

(if (null? changed)
    (printf "format ok (~a files)\n" (length files))
    (begin
      (for ([f (in-list changed)]) (eprintf "not formatted: ~a\n" f))
      (exit 1)))
