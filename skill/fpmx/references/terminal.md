
Utils for terminal.

<!-- Loading ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Loading

Loading the module:
```hy
(require fpmx.loader [load_fpmx])
(load_fpmx "term")
```

This will expose the following functions:
* `clrz`
* `clrz_term_test`
* `dotPlot`

<!-- __________________________________________________________________________/ }}}1 -->
<!-- colors ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Colors

## `clrz`

```python
clrz(instructions: List[str], text: str, *, force_color: bool = False) -> str
```

`clrz` is an adapter for the `termcolor.colored` function,
which wraps a string with ANSI-escape chars responsible for coloring in terminals.
Instructions can be given in arbitrary order.

`force_color` option (`False` by default) is inherited from termcolor.
When `True`, it will spit ANSI chars into text files; when `False` it will write normal text only (no ANSI chars).

Examples:
```python
clrz(['on_red', 'blue', 'reverse'], 'text')
clrz(['blue'], 'text')
clrz(['on_red'], 'text', force_color=True)
```

Available instructions are the same as for the original `termcolor.colored`:
```
FG            | BG               | Attrs
--------------+------------------+----------
black         | on_black         | bold
red           | on_red           | dark
green         | on_green         | underline
yellow        | on_yellow        | blink
blue          | on_blue          | reverse
magenta       | on_magenta       | concealed
cyan          | on_cyan          | strike
light_grey    | on_light_grey    |
dark_grey     | on_dark_grey     |
light_red     | on_light_red     |
light_green   | on_light_green   |
light_yellow  | on_light_yellow  |
light_blue    | on_light_blue    |
light_magenta | on_light_magenta |
light_cyan    | on_light_cyan    |
white         | on_white         |
```

## `clrz_term_test`

Call `clrz_term_test()` to print some predefined color-check lines into the terminal.

<!-- __________________________________________________________________________/ }}}1 -->
<!-- plotting ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1 -->

# Plotting in terminal

Only one function is used — `dotPlot`:
```python
dotPlot(
    pts: List[List[float]],
    *,
    xsize: int = 60,
    ysize: int = 30,
    xmin: Optional[number] = None,
    xmax: Optional[number] = None,
    ymin: Optional[number] = None,
    ymax: Optional[number] = None,
    color: TermcolorForeColor = "red",      # use FG colors of `clrz`
    frame: bool = True,
    minmax_labels: bool = True,
) -> str
```

Function `dotPlot` uses Braille dots to produce simple dot-plots (individual points are NOT drawn as connected).

Example usage:
```hy
(setv plot 
    (dotPlot [[1 2] [3 4] [3 7]]
             :xsize 10    ; size is measured in term chars
             :ysize 5     ; size is measured in term chars
             :frame True  ; adds rectangle frame with min-max ranges
             :xmin  None  ; None means it will be auto-calculated
             :xmax  None
             :ymin  0.
             :ymax  10.)) ; returns multiline string

(print plot)
```

Example drawing of the Sin function (GitHub renders Braille not as monospace lol, but in a real terminal everything should look aligned):
```
 __________
⎟⢠⠋⡇    ⡎⢣ ⎜
⎟⡜ ⢸   ⢸ ⠈⡆⎜
⎟⠁  ⡇  ⡇  ⢣⎜
⎟   ⢱ ⢰⠁  ⠸⎜
⎟   ⠈⣆⡞    ⎜
 ‾‾‾‾‾‾‾‾‾‾
```

<!-- __________________________________________________________________________/ }}}1 -->

