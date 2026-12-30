
<!-- Overview ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Full list of fpmx prelude macros

Reimports of macros from `hyrule` lib:
* `of`
* `comment`
* `ncut`
* `case`, `unless`, `lif`, `branch`
* `do_n`, `list_n`
* `->`, `->>`, `as->`, `doto`

fpmx-native macros:
| Group                             | Macros |
| ---                               | ---    |
| Lambdas                           | `fm`, `f>`, `(l)mapm`, `(l)filterm`
| Getters/Threaders                 | `=>`, `=>>`, `p:`, `getattrm`, `(l)pluckm`
| Haskellish function annotators    | `f::`, `def::`
| For tests                         | `assertm`, `gives_error_typeQ`

This doc focuses only on fpmx-native macros.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Lambdas:           fm, f>, (l)mapm, (l)filterm ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Lambda macros

`fm`, `f>`, `(l)mapm`, `(l)filterm` — macros for writing lambdas.

All of those macros have the same argument-recognition schema:
- either `it` as a solo-argument
- or `%i` for multi-arguments (from `%1` to `%9`)
- those 2 approaches cannot be mixed

`fm` macro — lambda:
```hy
(fm (* it 2))           ; -> (fn [it] (* it 2))
(fm (* it %1 2))        ; -> error, can't mix "it" with "%1"

; works with non-() forms and multi-forms:
(fm abs)                ; -> (fn [] abs)
(fm [%1 (str %2)])      ; -> (fn [%1 %2] [%1 (str %2)])
(fm (print it) it)      ; -> (fn [it] (print it) it)

; fm will be able to find "it" or "%n" in formatted strings:
(fm f"value = {it}")    ; -> (fn [it] f"value = {it}")

; LIMITATION: fm will NOT be able to find "it" or "%n" inside py expression:
(fm (py "print(it)"))   ; -> (fn [] (py "print(it)"))
```

`f>` macro — lambda with immediate application, useful with threaders (see further):
```hy
(f> (print it) 3)           ; -> ((fn [it] (print it)) 3)
(f> (* %1 %2) 3 7)          ; -> ((fn [%1 %2] (* %1 %2)) 3 7)

; use "do" for multiforms:
(f> (do (print it) it) 3)   ; -> ((fn [it] (print it) it) 3)
```

`(l)mapm` and `(l)filterm` macros:
```hy
(mapm (pow %1 2) [1 2 3])   ; -> (map (fn [%1] (pow %1 2)) [1 2 3])
(lmapm (pow %1 2) [1 2 3])  ; -> (list (map (fn [%1] (pow %1 2)) [1 2 3]))
(filterm (> it 1) [1 2 3])  ; -> (filter (fn [it] (> it 1)) [1 2 3])
(lfilterm (> %1 1) [1 2 3]) ; -> (list (filter (fn [%1] (> %1 1)) [1 2 3]))

; use "do" for multiforms:
(mapm (do (print it) it) [1 2 3])   ; -> (map (fn [it] (do (print it) (it))) [1 2 3])

; CAVEAT: 0-arg form (when no `it` or `%n` is used) is possible, but useless:
(mapm abs [1 2 3])          ; -> (map (fn [] abs) [1 2 3])
; use basic `map` instead:
(map abs [1 2 3])
```

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Threaders/Getters: =>/=>>, p:, (l)pluckm, getattrm ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Threaders and getters

Macros in this group consistently use syntax `.attr` for attribute access and `(.method)` for method calls.
> This is in contrast with hyrule's macro `->` where both `.smth` and `(.smth)` are seen as method calls.

<!-- ■ => and =>> ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{2 -->

## `=>` and `=>>` — buffed threaders

Macro `=>` (`=>>`) combines functions of `.` and `->` (`->>`) macros by:
* recognizing **[NEW]** syntax elements ("new" with regard to basic syntax of `->`/`->>`)
* modifying (**[MOD]**) the .attr/.mth syntax of `->` (`->>`)
* modifying (**[MOD]**) the expected recognition of `f>` macro

```hy
; - SLOT is position where arg will be placed
; - notice that when => sees "-2" it sees it as integer,
;   but "n" (even if n==-2) will be seen as function

(=>  obj
     -2                     ; [NEW] integer ; (get SLOT -2)
     "key"                  ; [NEW] string  ; (get SLOT "key")
     [0 "key"]              ; [NEW] list    ; (get SLOT 0 "key")
     .attr                  ; [MOD]         ; SLOT.attr
     (.mth a1 a2 ...)       ;               ; (.mth SLOT a1 a2 ...)
     function               ;               ; (function SLOT)
     (function a1 a2 ...)   ;               ; (function SLOT a1 a2 ...)
     ((fn [x y] (* x y)) 2) ;               ; ((fn [x y] (* x y)) SLOT 2)
     ((fm (* %1 %2)) 2)     ;               ; ((fm (* %1 %2)) SLOT 2)
     (f> (* %1 %2) 2)       ; [MOD]         ; (f> (* %1 %2) SLOT 2) 
     )

(=>> obj
     -2                     ; [NEW] integer ; (get SLOT -2)
     "key"                  ; [NEW] string  ; (get SLOT "key")
     [0 "key"]              ; [NEW] list    ; (get SLOT 0 "key")
     .attr                  ; [MOD]         ; SLOT.attr
     (.mth a1 a2 ...)       ; [MOD]         ; (.mth SLOT a1 a2 ...) 
     function               ;               ; (function SLOT)
     (function a1 a2)       ;               ; (function a1 a2 SLOT)
     ((fn [x y] (* x y)) 1) ;               ; ((fn [x y] (* x y)) 1 SLOT)
     ((fm (* %1 %2)) 1)     ;               ; ((fm (* %1 %2)) 1 SLOT)
     (f> (* %1 %2) 1)       ;               ; (f> (* %1 %2) 1 SLOT) 
     )
```

Notice what `=>`/`=>>` modified:

```hy
(->> obj (.mth a1 a2))  ; (a1.mth a2 obj), originally not useful
(=>> obj (.mth a1 a2))  ; (obj.mth a1 a2), now very useful

(-> 3 (f> (* it 2)))    ; (f> 3 (* it 2)), originally would give error
(=> 3 (f> (* it 2)))    ; (f> (* it 2) 3), now very useful
```

<!-- _____________________________________________________________________/ }}}2 -->
<!-- ■ p: ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{2 -->

## `p:` — pipe of partials

`p:` has syntax similar to the `=>>` macro, but does not need to be called immediately.
> Internally piping is implemented via partial application with
> [funcy.partial](https://funcy.readthedocs.io/en/stable/funcs.html#partial).

```hy
(p:  -2                     ; integer       ; (get SLOT -2)
     "key"                  ; string        ; (get SLOT "key")
     [0 "key"]              ; list          ; (get SLOT 0 "key")
     .attr                  ;               ; SLOT.attr
     (.mth a1 a2 ...)       ;               ; (SLOT.mth a1 a2 ...)
     function               ;               ; (function SLOT)
     (function a1 a2)       ;               ; (function a1 a2 SLOT)
     ((fn [x y] (* x y)) 1) ;               ; ((fn [x y] (* x y)) 1 SLOT)
     ((fm (* %1 %2)) 1)     ;               ; ((fm (* %1 %2)) 1 SLOT)
     (f> (* %1 %2) 1)       ;               ; (f> (* %1 %2) 1 SLOT) 
     )
```

Example:
```hy
(import operator)
(setv x 4)
                                     ; after application to x will produce at each step:
(setv pipe (p: operator.neg          ; -4
               ((fm it))             ; -4     // fm macro can be used with p:
               (f> it)               ; -4     // f> macro can be used with p:
               (abs)                 ; 4
               (operator.add 4)      ; 8
               str                   ; '8'
               (.__contains__ "8")   ; True   // demonstration of method call
               .__class__            ; 'bool' // demonstration of attribute access
               ))

(print (pipe x))                     ; returns <class 'bool'>
```

<!-- _____________________________________________________________________/ }}}2 -->
<!-- ■ (l)pluckm, getattrm ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{2 -->

## `(l)pluckm` and `getattrm` — getters with .attr syntax recognition

Macro `pluckm` extends [funcy.pluck](https://funcy.readthedocs.io/en/stable/colls.html#pluck)
to be able to recognize `(pluckm .attr xs)` syntax for accessing attributes.
> `lpluckm` is just calling list on top of `pluckm`

```hy
; pluck by index/key:
(pluckm (+ i 3) xs) ; (pluck (+ i 3) xs)
(pluckm "key" xs)   ; (pluck "key" xs)

; pluck by attr:
(pluckm .attr xs)   ; (pluck_attr "attr" xs)

; to pass attr as string, use basic pluck_attr:
(pluck_attr "attr" cs)
```

Macro `getattrm` has a single purpose: allow `.attr` syntax for getattr:

```hy
(getattrm Point "x")     ; -> (getattr Point "x")
(getattrm Point .x)      ; -> (getattr Point "x")
```

<!-- _____________________________________________________________________/ }}}2 -->

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Typing:            f::, def:: ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Typing

<!-- ■ f:: ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{2 -->

## `f::` — annotator for Callables

`f::` macro is expanded into a `Callable` annotation (with args and return types).
One possible usage might be defining interfaces (when functions are used in that role).

```hy
(setv ICaller (f:: int -> int -> float => (of Tuple int str)))
; equivalent py-code: ICaller = Callable[[int, int, float], Tuple[int, str]]
```

<!-- _____________________________________________________________________/ }}}2 -->
<!-- ■ def:: ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{2 -->

## `def::` — Haskellish function definition

Macro `def::` defines functions with a Haskellish signature.
Similar to `defn`, docstring is optional.

Basic example:
```hy
; basic example:
(def:: int -> int => int
    f [a b] "docstring" (setv c (+ a b)) (return c))
; it will be expanded to:
(defn #^ int f
    [#^ int a #^ int b] "docstring" (setv c (+ a b)) (return c))
```

Zero-args function:
```hy
(def:: => int
    f [] "docstring" (print "hello"))
```

Using decorators:
```hy
(def:: int -> int => int
    [decorator1 decorator2] f "docstring" [a b] (+ a b))
```

Full annotations (relying on basic `/`, `*`, `#*` and `#**` hy symbols):
```hy
(def:: int -> int -> / -> int -> * -> int -> #** dict => int
    f [a b / c * d #** kwargs] (+ a b c d))

(def:: int -> int -> / -> int -> #* int -> #** dict => int
    f [a b / c #* args #** kwargs] (+ a b c))
```

Skip annotations (use `@`):
```hy
(def:: @ -> int => @
    f [x y] (+ x y))

(def:: @ -> @ -> / -> @ -> #* @ -> #** @ => @
    f [a b / c #* args #** kwargs] (+ a b c))
```

Traditional hy syntax for types applies as usual:
```hy
(def:: (of List int) -> (of Optional float) => (f:: int => float)
    f [xs t] (defn innerF [n] (+ (get xs n) (if (= t None) 0 t))))
```

<!-- _____________________________________________________________________/ }}}2 -->

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Testing:           assertm, gives_error_typeQ ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Testing

## `assertm`

```hy
assertm(op, arg1, arg2) -> bool | Error
```

Checks if `(op arg1 arg2)` returns True and also:
1. **Prints** source expressions when check fails
2. Will return:
   - True when the check is True
   - False when the check is False
   - an Error object when the check could not be calculated

```hy
(assertm = (+ 1 2) (- 3 10))
; Error in '(= (+ 1 2) (- 3 10)) | <class 'AssertionError'> : False
; >> '(+ 1 2) = 3
; >> '(- 3 10) = -7

(assertm = (+ z1z) (- 7))
; Error in '(= (+ z1z) (- 7)) | <class 'NameError'> : name 'z1z' is not defined
; >> Can't calc '(+ z1z) | <class 'NameError'> : name 'z1z' is not defined
; >> '(- 7) = -7
```

## `gives_error_typeQ`

```hy
gives_error_typeQ(expr, error_type) -> bool
```

Returns True when calculating `expr` produces error of `error_type`.
Returns False otherwise (either when `expr` calculates without error, or when the error type does not match).

Examples:
```hy
(gives_error_typeQ (get [1 2 3] 10) IndexError)
; True

(gives_error_typeQ (get [1 2 3] 1) IndexError)
; False
```

Best used with `assertm`:
```hy
(assertm gives_error_typeQ (get [1 2 3] 1) IndexError)
; Error in '(gives_error_typeQ (get [1 2 3] 1) IndexError) | <class 'AssertionError'> : False
; >> '(get [1 2 3] 1) = 2
; >> 'IndexError = <class 'IndexError'>
```

<!-- __________________________________________________________________________/ }}}1 -->

