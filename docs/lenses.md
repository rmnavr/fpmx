
<!-- Intro ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# fpmx lenses

Lenses macros should be used together with the [lenses](https://github.com/ingolemo/python-lenses) library.
They simplify lens definition, composition and application.

> Lenses is a Haskell-inspired library for working with deeply nested immutable data.
> Lenses can be seen as buffed getters and setters.

Loading the module:
```hy
; via loader:
(require fpmx.loader [load_fpmx])
(load_fpmx "prelude")

; or directly:
(import fpmx.lenses [lens])        ; main object (lens) from original lenses library
(require fpmx [lns l> l>= &+ &+>]) ; macros

; you won't need to interact with `lens` directly, but fpmx-lenses macros require it to be loaded
```

<!-- __________________________________________________________________________/ }}}1 -->
<!-- Cheatsheet ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Cheatsheet

In order to see what role fpmx-lenses macros play,
the cheatsheet below is given for the lenses library as a whole, not just for fpmx macros.

## lenses cheatsheet (for the original lenses library)

The most important objects in lenses are UL (UnboundLens) and SF (StateFunction),
which will be further referred to as UL and SF.

Also, in examples below, the `lens` object is the one you import from the lenses library:
```hy
(import lenses [lens])

; or use fpmx reimport:
(import fpmx.lenses [lens])
```

UL/SF definition, application and composition:
```hy
(. lens [-2] ["key"] [idx] attr)         ; define UL
(. lens [-2] ["key"] [idx] attr (set 3)) ; define SF

((. lens [1] (get)) data)                ; SF application

(&  (. lens [1]) (. lens [2]))                       ; composing ULs
(&  (. lens [1]) (. lens [2]) (. lens [2] (set 3)))  ; composing ULs and SF (SF can be only at last position)
(&  xs (. lens [1] (get)) (. lens [2] (get)))        ; SFs application (one after another)
(&= xs (. lens (Each) (modify sqrt)))                ; SF application and rebinding xs to result

(. lens [1] (bitwise_and 5))            ; since «&» is taken, this is how bitwise_and should be done
```

SF ("final" getters/setters):
```hy
(. lens [1] (Each) (get))                       ; returns 1st focused elem // not the best combination with Each
(. lens [1] (Each) (collect))                   ; returns all focused elems
(. lens [1] (Each) (get_monoid))                ; returns as 1-lvl-deep list

(. lens [1] (Each) (set "here"))                ; returns full data
(. lens [1] (Each) (set_many (cycle ["here"]))) ; returns full data, sets foci to values via iterator
(. lens [1] (Each) (modify str))                ; \ returns full data, applies function to focus
(. lens [1] (Each) (modify (fn [x] (str x))))   ; /
```

Calling methods on the focus:
```hy
(. lens [1] [2] (call "__mul__" 10)) ; returns full data, calls method of focused object
                                     ; (avoid usage of mutating methods);
(. lens [0] [2] (call___mul__ 10))   ; <- alternative syntax
; most dunders (except &) also have another syntax alternative:
(* (. lens [0] [2]) 10)

(. lens [1] (call_mut "sort" :shallow True)))   ; this is proper way to call mutating methods,
(. lens [1] (call_mut "sort" :shallow False)))  ; shallow=False will use deepcopy internally;
(. lens [1] (call_mut_sort   :shallow True)))   ; <- alternative syntax
```

Important lens methods (short info):
```hy
; can work with both getters and setters:
(Each)
(Recur int)         ; recursively finds all ints
(Values)            ; \ for dicts
(Item)              ; | <- returns tuple of key and value
(Keys)              ; /
(Filter (fn [x] (< x 100)))
(Instance str)      ; checks if focus is str
(Contains "item")   ; with (get) will return True/False, with (set) True/False will add/remove to data

; work only with getter:
(Fold ...)               ; getter with multiple foci
(F (fn [x] (* x 10)))    ; wrapper for getter

; work only with setter:
(Fork (lns 0 1) (lns 1))
```

Helpers:
```hy
(. lens [1] (Fold str) (kind))  ; shows kind of UL (will not work with SF)

; note that if your data has field "kind",
; you should use (GetAttr "kind") to not get
; into the shadow of the lens inner "kind" method
```

## fpmx lenses macros

### lns syntax (fpmx)

`lns` macro offers a new syntax for the lens object:

```hy
; standalone numbers, strings and variables are recognized as index access:
(lns 1 -2 (- 7) "key" idx)  ; (. lens [1] [-2] [- 7] ["key"] [idx])

; attribute access:
(lns .attr)                 ; (. lens attr)
                            ; (. lens (GetAttr "attr"))

; expressions surrounded by parentheses are seen as is:
(lns (Each) (set 3))        ; (. lens (Each) (set 3))

; to ensure arbitrary expression is recognized as index, use square brackets:
(lns (+ i 3))               ; (. lens (+ i 3))   // will give error
(lns [(+ i 3)])             ; (. lens [(+ i 3)]) // works ok

; lns macro recognizes 4 special forms:
(lns 1 (mth> .sort))                ; (. lens (call "sort"))
(lns 1 (mut> .copy :shallow True))  ; (. lens (call_mut "copy" :shallow True))
(lns 1 (dndr>  / 3))                ; (/ (. lens [1]) 3)
(lns 1 (dndr>> / 3))                ; (/ 3 (. lens [1]))
```

### Usage of fpmx lenses macros

All fpmx macros recognize `lns` syntax described above.

```hy
; lns-macro is used to define UL or SF in alternative syntax:
(lns -2 "key" idx .attr (dndr> / 3))    ; (/ (. lens [-2] ["key"] [idx] attr (set 3)) 3)    

; l> is used to define and apply SF to data:
(l> xs 1 (Each) (modify sqrt))          ; ((. lens [1] (Each) (modify sqrt)) xs)

; l>= also rebinds result to same name:
(l>= xs 1 (Each) (modify sqrt))         ; (setv xs ((. lens [1] (Each) (modify sqrt)) xs))

; &+ is used to define SF via a combination of ULs and an obligatory getter/setter at the end:
(&+ (lns 1) (. lens [2]) (set "here"))  ; (& (. lens [1]) (. lens [2] (set "here")))

; &+> also applies composed SF:
(&+> xs (lns 1) (mut> .sort))           ; ((& (. lens [1] (call_mut "sort"))) xs)
```

<!-- __________________________________________________________________________/ }}}1 -->

