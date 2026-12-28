# Contributing

**English** · [简体中文](CONTRIBUTING.zh-CN.md)

## Ground rules

- Read `docs/adr/` and `docs/HISTORY.md` before adding anything. If a
  decision changes, write a new ADR; do not edit history.
- Every pass is a function over immutable data with a contract. The only
  mutation allowed is the knot for named `let`, and it is commented.
- Code comments are in English. A comment restates the invariant next to
  the code that maintains it.
- A change to a public function updates its contract, manual section and
  tests in the same change.
- Errors carry positions. A new error path needs a test that asserts the
  position.

## Workflow

1. Open an issue naming the milestone in `docs/ROADMAP.md`.
2. Branch from `main`. Add the pass, its tests and its manual section.
3. Run `raco test -p rosetta` and `racket scripts/fmt-check.rkt`.
4. Open a pull request. CI must pass before merge.

## Reports

Include the Racket version, the input that failed and the full error
message with its position.
