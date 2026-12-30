
<!-- fpmx ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# fpmx

[F]unctional [P]rogramming [M]ath e[X]tension for hy-lang.

**fpmx** is an opinionated language extension for Hy and Python that brings the ergonomics
of *Mathematica*, *APL*, *Haskell*, and similar FP/math-heavy languages to the Hy/Python runtime.

fpmx is implemented as a two-tier system:
1. **prelude** — the stable heart of the library, meant to be used as `from fpmx.prelude import *`.
   It includes over 250 functions, macros and types that define the "batteries-included" fpmx functional vocabulary.
2. **extras** — a collection of modules that contain specialized, domain-specific, or experimental FP/math features.

fpmx ships with an agent skill (**skills/fpmx**) — instructions for AI coding assistants on the fpmx API.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Prelude ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Prelude

## Features highlight

Expressive vocabulary for functional composition:
```hy
(lmap (partial plus 3) [1 2 3]) ; result: [4 5 6]
```

Reimport of popular math functions, nice-to-have math helpers:
```hy
(print (sqrt (sin 3)))  
(round_to 7.53 0.1)     ; 7.5
(clip (half 7) 1.0 3.0) ; 3.0
```

Functional wrappers for IO, regex and other everyday helpers:
```hy
(setv x (read_file "file1.txt"))
(write_to_file "file2.txt" x)

(re_sub "1*" "x" "1hey111hey") ; result: "xheyxhye"

(lprint [1 2 3]) ; prints every elem of list on new line
```

Buffered threaders (`=>` and `=>>` macros):
```hy
                         ; ↓ get 1st elem of list  
(setv extra_vx (=>> balls [0] (.get_vel) .x (inc)))
                         ;     ↑          ↑ attribute access
                         ;     method access 
```

Haskellish function signature (`def::` macro):
```hy
(def:: int -> int => (of Optional float)
       safe_div [x y] (if (zeroQ y) None (div x y)))
```

And many more.

## Docs

| Link | Description |
| ---  | ---         |
| [Cheatsheet (full ref)](<docs/01_prelude_full_ref (autogend).md>) | **Start with this one. It will give you a good overview of the whole prelude**. Full doc, clickable table, has limited description of prelude macros.
| [fpmx macros](docs/02_prelude_macros.md)                          | Detailed description of prelude macros

See also: [Dev cheatsheet (one-liners form)](<docs/03_prelude_oneliners_ref (autogend).hy>) —
shortened doc, also lists hy/python built-ins for the big picture, useful for quick reference

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Extras ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Extras

Docs:

| Link | Description |
| ---  | ---         |
| [utils for terminal](docs/terminal.md) | ANSI-escape-style coloring, quick plotting, etc. |
| [strict typing](docs/strict_typing.md) | Offers some helpers for strict type checking. Requires [pydantic](https://github.com/pydantic/pydantic) |
| [monads](docs/monads.md)               | Maybe and Result monads, WriterMaybe transformer. It has an opinionated function-first API (contrast it with a "method chaining" API). It is implemented in normal and strict (requiring [pydantic](https://github.com/pydantic/pydantic)) variants. |
| [lenses](docs/lenses.md)               | Macros for nicer lens syntax. Uses [lenses](https://github.com/ingolemo/python-lenses) (a Haskellish library for working with deeply nested structures). |

> Modules that require `pydantic` may be slower to load; this is one of the reasons for excluding them from Prelude.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Loader ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Loading fpmx

fpmx, being a *language extension* rather than just a collection of utils, is encouraged to be imported via a loader macro.

> The reason the loader exists is:
> 1. hy-lang has a different syntax for importing functions (via `import`) and macros (via `require`) —
>    the loader removes the necessity to remember which one is which
> 2. you can combine loading of multiple modules of fpmx into one expression (see below)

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
> since fpmx internally replicates some of its macros (like `->`, `case` and others).
> This is done to increase fpmx startup speed.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Project status ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Project status

Prelude:
- functionality is at 90% of the way to a stable release
- some API-breaking changes may still happen, although they will be very minimal and focused
- sequence processing functions require polishing in the following aspects:
  - clear distinction between lazy and eager functions
  - make type annotations more honest (like List vs Iterable issues)

Extra modules:
- they are considered experimental
- stable API is not guaranteed

LLM skill:
- currently implemented only for `prelude` and `term` modules 
- may be overblown a little 

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Installation ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Installation

```
pip install git+https://github.com/rmnavr/fpmx.git@main
```

<!-- __________________________________________________________________________/ }}}1 -->

