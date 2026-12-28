# almighty-bolt Genera

A design system: the Dynamic Windows of a Symbolics Lisp Machine, for
[almighty-bolt](https://github.com/killianarts/almighty-bolt), the GUI library
for Common Lisp.

- Everything has square corners, whatever a theme's or a panel's `:radius` is.
- What can be pressed or dragged has a light, shaded face over a stippled
  shadow, and sinks when it is pressed.
- Menus and dialogs have two hairline frames; what has the keyboard has brackets
  at its corners; the caret is a hollow block.
- Radio buttons are diamonds, a slider's track is a ruler, and wide scrollbars
  have a thumb with a grip. There is shade at an edge that what scrolls goes on
  past.
- Words are in Times and code is in Courier.

## Use it

Say where it and the library are in a file called `.vend-registry` at the root
of your project:

```
almighty-bolt https://github.com/killianarts/almighty-bolt.git
almighty-bolt-genera https://github.com/killianarts/almighty-bolt-genera.git
```

Name both in your system, and fetch them into `vendored/` with `vend get`
([vend](https://github.com/fosskers/vend) 0.4 or later):

```lisp
(defsystem "my-app"
  :depends-on ("almighty-bolt" "almighty-bolt-genera")
  ...)
```

Loaded first, it is what windows are drawn in, whether the system is light or
dark, if the app gives no theme. A part of a window, or all of it, can be in it
by name, and `set-window-themes` says which themes windows are in:

```lisp
(bolt:with-theme (:genera) ...)
(bolt:set-window-themes :light :genera :dark :genera)
```

To see every widget in it, add `almighty-bolt-almighty` too, which the library's
examples are drawn in, load `almighty-bolt-examples`, and pick it at the top of
the gallery: `(bolt:open-app 'almighty-bolt-examples/gallery:make-gallery :width
960 :height 760)`.

## A theme of your own

```lisp
(bolt:define-theme :gray-genera (:base :genera) :background "#d8d8d4")
```

The style draws from the theme's `:text` and `:panel`. A theme can name some of
its colors itself, in its `:extra`: `:diamond-shade`, `:diamond-shade-soft`,
`:face-light-top`, `:field-invalid-border`, `:field-invalid-stipple`, `:groove`,
`:groove-lit`, `:line`, `:page-stipple`, `:progress-stipple`, `:rule`,
`:secondary`, `:slider-stipple`, `:track-fill`, `:track-stipple`.

[The library's
reference](https://github.com/killianarts/almighty-bolt/blob/master/docs/reference.md#themes)
has what else a theme sets.

## A style of your own

The package `almighty-bolt-genera` exports `genera-style`, and what it draws
with, for a style made from it to use: `ink`, `paper`, `shade`, `outline`,
`field-border`, `extra-color`, `invalid-stipple`, `draw-stipple-shadow`,
`draw-groove`, `draw-track`, `draw-grip`, `draw-ruler`, `draw-diamond`,
`draw-diamond-shade`, `draw-triangle-down`, `draw-chosen-tab`,
`draw-split-lines`, `draw-split-grooves` and `+bar-width+`. `(bolt:define-style
my-look-style (almighty-bolt-genera:genera-style))` makes a style that draws all
that this one does but what it has a method for.

## Work on it

`make deps` puts the library in `vendored/`: a link to the checkout beside this
one (`../almighty-bolt`) if there is one, or else a clone. `make test` compiles
the design system without a warning and works apps drawn in it, with no window.

It is released under the [MIT license](LICENSE).
