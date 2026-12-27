
<!-- Intro ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# fpmx

[F]unctional [P]rogramming [M]ath e[X]tension for hy-lang.

**fpmx** is an opinionated language extension for Hy and Python that brings ergonomics
of *Mathematica*, *APL*, *Haskell*, and similar FP/math-heavy languages
directly to the Hy/Python runtime.

fpmx is implemented as a two-tier system:
1. **prelude** — the stable heart of the library optimized for everyday use.
   It includes over 250 functions, macros and types that define the *fpmx experience*.
   By importing whole prelude namespace you gain immediate access to a "batteries-included" functional vocabulary.
   > This is the recommended entry point for all projects
2. **extras** — a collection of modules that contain specialized, domain-specific, or experimental FP/math features.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Features Highlight ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Features highlight

## Prelude

Functions:
* sequence processing with lazy/earger variants: `cycle`/`lcycle`, `partition`/`lpartition`, `lbisect_by`, `starmap`, `lfilter`, `lreversed`, ...
* buffed getters: `first`/`second`/`last`, `drop`/`take`, `nth`, ...
* functional wrappers for basic IO: `read_file`, `write_to_file`, ...
* functional wrappers for regex: `re_sub`, `re_find`, ...
* functional composition: `compose`, `partial`, `flip`, ...
* general checkers: `zeroQ`, `negativeQ`, `noneQ`, ...
* duplicated names for `*` and `+` for intent clarification: `mul`, `smul` (use with strings), `lmul` (use with lists), ...
* basic operators (like `+`, `/`, `@`, etc.) as functions: `plus`, `div`, `matmul`, ...
* math-vocabulary: `inc`/`dec`, `half`, `round_to`, `approx_eq`, `exp`, `sin`, `pi`, `rand_float`, ...
* various helpers: `lprint`, `cur_time`, ...

Types:
* re-export of everyday FP types: `List`, `Dict`, `Enum`, `dataclass`, ...

Macros:
* classic utilities from `hyrule`: `case`, `unless`, `->`/`->>`, ...
* lambdas and lambda-variants of popular FP functions: `fm`, `f>`, `lmapm`, `lfilterm`, ...
* buffed threaders (they combine: getters, `.` and `->`/`->>` macros): `=>`/`=>>`
* special treat for Haskellers — function annotation macros: `def::` and `f::`
* various helpers: `assertm`, `timing`, ...

Prelude docs:

| Link | Description |
| --- | --- |
| [Cheatsheet (table form)](docs/00_prelude_cheatsheet_table_view.md) | full doc, clickable table, gives you overview of whole Prelude (prefer this one), has limited description of macros
| [fpmx macros](docs/02_prelude_macros.md) | more details on prelude macros

See also: [Dev cheatsheet (one-liners form)](docs/01_prelude_cheatsheet_list_view.hy) — shortened doc, maybe usefull for quick glance

## Extras

| Link | Description |
| --- | --- |
| [utils for terminal](docs/terminal.md) | ANSI-escape-style coloring, quick plotting, etc.
| [strict typing](docs/strict_typing.md) | Offers some helpers for strict type checking. Requires [pydantic](https://github.com/pydantic/pydantic)
| [monads](docs/monads.md)               | Maybe and Result monad, WriterMaybe transformer. Have opinionated function-first API (contrast it with "method chaining" API). Implemented in normal and strict (requiring [pydantic](https://github.com/pydantic/pydantic)) variants
| [lenses](docs/lenses.md)               | Macros for nicer lens syntax. Uses [lenses](https://github.com/ingolemo/python-lenses) (Haskellish library for working with deeply nested structures)

> Modules that require `pydantic` may be slower to load, this is one of the reasons for excluding them from Prelude.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Loader ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Loading fpmx

fpmx, being *language extension* rather than just collection of utils,
is encouraged to be imported via loader macro.

> The reason loader exists is:
> - hy-lang has different syntax for importing functions (via `import`) and macros (via `require`) —
>   loader removes necessity to remember which one is which
> - you can combine loading of multiple parts of fpmx in one expression (see below)

Load prelude only:
```hy
(require fpmx.loader [load_fpmx])
(load_fpmx "prelude")
```

Example of loading every fpmx module:
```hy
(require fpmx.loader [load_fpmx])
(load_fpmx "prelude"
           "term"
           "lenses"
           "strict_types"
           "maybeM" "resultM" "writerMaybeT"                        ; monad modules
           "strict_maybeM" "strict_resultM" "strict_writerMaybeT")  ; strict monad modules
```

Internally this will be expanded to:
```hy
; prelude:
(import  fpmx.prelude *) ; ~220 function and other objects
(require fpmx.prelude *) ; ~30 macros

; term:
(import fpmx.term.colors  *) ; clrz clrz_term_test
(import fpmx.term.dotplot *) ; dotPlot 

; lenses:
(import fpmx.lenses *) ; lens        
(require fpmx *)       ; lns l> l>= &+ &+>

; strict types: 
(import fpmx.strict.types *) ; ~10 pydantic-related helpers

; normal monads:
(import fpmx.monads.maybeM       *) ; Maybe, Just, Nothing, ...
(import fpmx.monads.resultM      *) ; Result, Success, Failure, ...
(import fpmx.monads.writerMaybeT *) ; WriterMaybe, WJust, WNothing, ...

; strict monads:
(import fpmx.strict.maybeM       *)
(import fpmx.strict.resultM      *)
(import fpmx.strict.writerMaybeT *)
```

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Dependencies ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Dependencies

Tested with versions:
* Prelude requires:
  * [hy](https://github.com/hylang/hy) 1.0.0
  * [funcy](https://github.com/Suor/funcy/) 2.0
  * termcolor 3.2.0
* Extras also require:
  * [lenses](https://github.com/ingolemo/python-lenses) 1.2
  * [pydantic](https://github.com/pydantic/pydantic) 2.12.3

> `hyrule` lib is not in the dependencies list,
> since fpmx internally replicates some of it's macros (like `->`, `case` and others).
> This is done to increase fpmx startup speed.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Project status ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Project status

Prelude:
- functionality is at 90% of reaching stable release
- some API-breaking changes may still happen, although will probably be very minimal
- sequence processing functions require polishing in following aspects:
  - clear distinction between lazy and eager functions
  - make type annotations more honest (like List vs Iterable issues)

Extra modules:
- most of them are considered experimental
- stable API is not guaranteed

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Installation ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Installation

```
pip install git+https://github.com/rmnavr/fpmx.git@main
```

<!-- __________________________________________________________________________/ }}}1 -->

