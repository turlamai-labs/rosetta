# Changelog

All notable changes to Rosetta are recorded here. The format is based on
[Keep a Changelog](https://keepachangelog.com/), and the project adheres to
[Semantic Versioning](https://semver.org/) once a public release is tagged.

## [Unreleased]

### Changed

- CI runs on GitHub's hosted Linux, macOS and Windows runners with Racket
  installed by `setup-racket`; public repositories never use self-hosted
  runners.

### Added

- `rosetta/scheme/interp`: a direct interpreter with immutable environments,
  closures, `quote`, `if`, `lambda`, `begin`, `let` (including named `let`),
  `and`, `or`, arithmetic and list primitives, and tail calls in constant
  stack.
- `rosetta/c/lexer`: a C23-subset lexer with keywords, integer and float
  literals, string and character literals with escapes, comments, longest-match
  punctuation, 1-based positions and positioned errors.
- The Scribble manual, ADR 0001, roadmap and HISTORY.
