(defpackage #:almighty-bolt-genera/themes
  (:use #:cl)
  (:local-nicknames (#:bolt #:almighty-bolt)))

(in-package #:almighty-bolt-genera/themes)

;;; Symbolics Genera (1985-1993): Dynamic Windows monochrome Lisp Machine aesthetic with sharp
;;; orthogonal double-hairline frames, 50% checkerboard stipple shadows, inverted command bars,
;;; diamond radio buttons, hollow block cursors, margin scrollbars, and Times/Courier typography.
(bolt:define-theme :genera (:base nil)
  :style :genera
  :background (bolt:pack-color 242 242 238)
  :text (bolt:pack-color 0 0 0)
  :accent (bolt:pack-color 0 0 0)
  :panel (bolt:pack-color 255 255 255)
  :dim-text (bolt:pack-color 82 82 78)
  :button-text (bolt:pack-color 255 255 255)
  :ring (bolt:pack-color 0 0 0)
  :field-border (bolt:pack-color 0 0 0)
  :field-fill (bolt:pack-color 255 255 255)
  :field-invalid (bolt:pack-color 230 230 224)
  :field-disabled (bolt:pack-color 236 236 232)
  :selection (bolt:pack-color 200 200 194)
  :caret (bolt:pack-color 0 0 0)
  :track (bolt:pack-color 255 255 255)
  :thumb (bolt:pack-color 0 0 0)
  :row-selected (bolt:pack-color 0 0 0)
  :row-hover (bolt:pack-color 226 226 220)
  :scrim (bolt:pack-color 0 0 0 112)
  :tooltip (bolt:pack-color 255 255 255)
  :tooltip-text (bolt:pack-color 0 0 0)
  :button (bolt:pack-color 0 0 0)
  :button-hover (bolt:pack-color 38 38 36)
  :button-pressed (bolt:pack-color 0 0 0)
  :button-disabled (bolt:pack-color 158 158 152)
  :font-name "Times"
  :font-size 14
  :heading-font '("Times" :weight :bold :size 19)
  :button-font '("Times" :weight :bold :size 13)
  :code-font '("Courier" :size 13)
  :radius 0
  :button-padding-x 14
  :button-padding-y 5
  :field-padding-x 6
  :field-padding-y 5
  :row-height 21
  :control-height 22
  :slider-height 24
  :progress-height 14)

;;; A window whose app gives no theme is drawn in this one, unless a design system loaded before this one, or
;;; the app, has said otherwise.
(bolt:set-window-themes :light :genera :dark :genera :if-set :keep)
