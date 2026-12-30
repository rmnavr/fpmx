---
name: fpmx
description: Reference for the fpmx library — an opinionated
             functional-programming and math extension for Hy and Python.
             Use when writing, reading, or reviewing Hy code that uses fpmx,
             when you need its prelude vocabulary (funcs/macros/types),
             or its extra modules (terminal, monads, lenses, strict types).
---

<!-- fpmx ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# fpmx

fpmx is a functional-programming / math extension for Hy and Python
implemented as 2 tier-system:
1. **Prelude** — heart of the library, around 250 funcs/macros/types,
   including reimports from `typing`, `funcy` and `hyrule`
2. **Extras** — experimental modules, rarely used

Supposed everyday usage is "import everything from prelude" via loader macro: 
```hy
(require fpmx.loader [load_fpmx])
(load_fpmx "prelude")   ; funcs, macros, types
```

Extras can be loaded via the same loader:
```hy
(require fpmx.loader [load_fpmx])
(load_fpmx "prelude"
           "term"
           "lenses"
           "strict_types"
           "maybeM" "resultM" "writerMaybeT"                        ; monad modules
           "strict_maybeM" "strict_resultM" "strict_writerMaybeT")  ; strict monad modules
```


<!-- __________________________________________________________________________/ }}}1 -->
<!-- Limitations ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Skill limitations

CURRENTLY FPMX SKILL ONLY IMLEMENTS `prelude` AND `term` MODULES,
although fpmx lib contains all the modules listed above.

When docs are lacking on inconsistent — just notify the user,
don't try workarounds to find better docs
(like reading fpmx from github or trying to find it on the user's PC).

When you encounter obvious bug or severe inconsistency in fpmx — notify the user.
User is the author of fpmx lib and needs to know such things so he will fix them.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- References ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# References

Read on demand:

Prelude:
1. `references/03_prelude_oneliners_ref (autogend).hy`:
   - start here
   - every prelude name (func/macro/type) with signature and short one-liner description
   - has poor description for macros
2. `references/02_prelude_macros.md`:
   - lists `hyrule` macros that prelude reimports
   - fpmx-native macros with expansions and examples
   - read before writing macros
3. `references/01_prelude_full_ref (autogend).md`
   - full-detail per item
   - has help output for each prelude object
   - use when `references/03_prelude_oneliners_ref (autogend).hy` is not enough
   - large, so don't read it end-to-end

Extras:
- `references/terminal.md` — the `term` module, most important are `clrz` and `dotPlot` functions
- other extra modules are not implemented in the skill

<!-- __________________________________________________________________________/ }}}1 -->

