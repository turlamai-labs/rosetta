# History: what Rosetta leaves out, and why

Rosetta has no users to migrate and no code to keep compiling, so it
carries nothing for compatibility alone. This file lists what was left
out on purpose. Adding any of these needs an ADR that supersedes this
list.

## Left out of the Scheme interpreter

- `set!` and mutable pairs in the first milestone. Environments are
  immutable so a student can print one and see exactly what a closure
  captured. Mutation arrives in S1 as a clearly marked extension.
- A reader of its own. S-expression syntax is not the lesson; Racket's
  `read` is used and the manual says so.
- `define` at the top level in S0. Programs are expressions; `define`
  arrives in S1 together with a chapter on top-level environments.

## Left out of the C front end

- A preprocessor. The C subset is the translation unit after
  preprocessing, so `#include`, macros and conditional compilation do
  not exist. The manual explains what a preprocessor does in one page
  instead of implementing one.
- Legacy declarations: K&R function definitions, implicit `int`,
  old-style casts. The grammar is C23 only.
- Inline assembly and compiler builtins. There is no backend that could
  honor them.

## Left out of the repository

- A runtime library. Rosetta programs do not need one; primitives are
  Racket functions bound by name.
- Generated parser tables. Every pass is a function a reader can step
  through; parser generators are discussed in the manual, not used.
- Python, shell scripts or make. Build and checks are Racket.
