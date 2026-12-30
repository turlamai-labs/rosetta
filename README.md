# Rosetta

**English** · [简体中文](README.zh-CN.md)

The C and Scheme languages, each implemented in Racket: a reference lexer and
parser for a C subset, and a reference interpreter for Scheme. Written to be
read: every pass is a plain function, nothing is generated.

**Status: skeleton.** The Scheme interpreter runs programs with closures,
named `let`, tail calls and arithmetic. The C front end tokenizes; the
parser, type checker and code generator are the next milestones.

## Install and run

```
raco pkg install --auto --link
racket -i -e '(require rosetta/main)'
```

```
> (scheme-run "(let loop ((i 0) (acc 0))
                (if (= i 10) acc (loop (+ i 1) (+ acc i))))")
'(45)
> (map token-text (tokenize "int main(void) { return 0; }"))
'("int" "main" "(" "void" ")" "{" "return" "0" ";" "}" "")
```

## Two languages, one discipline

| Front end | Pipeline | Status |
|---|---|---|
| Scheme | read → evaluate | interpreter with closures, tail calls |
| C | lex → parse → type → emit | lexer done; parser next |

```
rosetta/scheme/   interpreter over immutable environments
rosetta/c/        lexer (done), parser, types, code generation
rosetta-test/     rackunit tests for every pass
rosetta-doc/scribblings  the manual (Scribble)
docs/             roadmap, ADRs, HISTORY
```

## Scope and limits

| Area | Current evidence | Boundary |
|---|---|---|
| Scheme | Closures, named let, tail calls in constant stack | No `define`, `letrec*`, strings, vectors, continuations |
| C | Tokens with positions and comments | No parser, types, or code generation yet |
| Build | `raco test -p rosetta` | CI runs the same on Linux and Windows |

## Direction

Each language is implemented in the same style: immutable data, one
function per pass, contracts on public entry points, every pass tested
against its own invariant. The C subset is what a compiler sees after
preprocessing, so there is no preprocessor to learn around. See the
[roadmap](docs/ROADMAP.md) and [what was left out](docs/HISTORY.md).

Rosetta is a companion to [Anvil](https://github.com/turlamai-labs/anvil):
the languages it explains are the ones Anvil's kernels are written in.

## Contribute

See [CONTRIBUTING](CONTRIBUTING.md) and [SECURITY](SECURITY.md).

[MIT](LICENSE).
