(defpackage #:almighty-bolt-genera/style
  (:use #:cl)
  (:local-nicknames (#:bolt #:almighty-bolt))
  (:export #:genera-style
           ;; What a style built on this one draws with.
           #:+bar-width+
           #:ink
           #:paper
           #:shade
           #:extra-color
           #:outline
           #:field-border
           #:invalid-stipple
           #:draw-stipple-shadow
           #:draw-groove
           #:draw-track
           #:draw-grip
           #:draw-diamond
           #:draw-diamond-shade
           #:draw-triangle-down
           #:draw-chosen-tab
           #:draw-ruler
           #:draw-split-lines
           #:draw-split-grooves))

(in-package #:almighty-bolt-genera/style)

;;; Symbolics Genera (1985-1993) Dynamic Windows monochrome Lisp Machine style. Zero rounded corners
;;; and zero blurred GPU shadows: uses translucent 50% checkerboard stipple drop shadows, corner
;;; L-bracket focus indicators, hollow block cursors, diamond radio buttons, inset-square
;;; checkboxes, ruler-ticked sliders and double-hairline frames round what floats. What can be pressed
;;; or dragged has a shape: a light face lit from the top left (a gradient, a white highlight, a shaded
;;; far edge) over a shadow, and sunk into the page while it is pressed; what can be dragged has a
;;; grip cut into it. A track, a checkbox and a radio button are sunk. What scrolls is in shade at an
;;; edge that it goes on past.

(defconstant +bar-width+ 16f0 "How wide a scrollbar is.")
(defconstant +menu-bar-width+ 8f0 "How wide the bar of a long menu is, which shows a place and is not dragged.")

(defun ink (&optional (theme (bolt:current-theme)))
  (bolt:theme-setting theme :text))

(defun paper (&optional (theme (bolt:current-theme)))
  (bolt:theme-setting theme :panel))

(defun extra-color (key &optional fallback (theme (bolt:current-theme)))
  "The color THEME's :EXTRA has for KEY, or FALLBACK, which is what is drawn there if it has none. Ink and
paper alone will not do for a theme whose words are light on the page and dark on what is pressed: such a
theme names the colors that it wants otherwise."
  (getf (bolt:theme-extra theme) key fallback))

(defun outline ()
  "The color of the outline of a track, of what is pressed or dragged, and of what floats."
  (extra-color :line (ink)))

(defun draw-stipple-shadow (canvas x y w h offset)
  (bolt:push-pattern canvas :checkerboard (+ x offset) (+ y offset) w h 0f0 #x00000000 (outline)))

(defun shade (alpha)
  (bolt:with-alpha (ink) alpha))

(defun face (&optional (depth 0.08))
  "The color of the face of something that can be pressed: paper, DEPTH of the way to ink, so that a
white highlight shows on it."
  (bolt:mix-colors (paper) (ink) depth))

(defun primary-face ()
  "The face of a primary button: the theme's button color, much lightened, for its words are ink."
  (bolt:mix-colors (paper) (bolt:theme-setting (bolt:current-theme) :button) 0.2))

(defun draw-shadow (canvas x y w h depth)
  "The shadow of something that stands DEPTH points up from the page: darkest by it, with no edge."
  (loop :for i :from depth :downto 1
        :do (bolt:push-rect canvas (+ x i) (+ y i) w h (shade 44))))

(defun draw-inner-shade (canvas x y w h)
  "The shade of its top and left edges on the floor of something sunk, inside its outline."
  (loop :for (inset alpha key) :in '((1f0 84 :track-shade) (2f0 34 :track-shade-soft))
        :for color := (extra-color key (shade alpha))
        :for across := (- w (* 2f0 inset))
        :for down := (- h (* 2f0 inset) 1f0)
        :when (and (plusp across) (plusp down))
          :do (bolt:push-rect canvas (+ x inset) (+ y inset) across 1f0 color)
              (bolt:push-rect canvas (+ x inset) (+ y inset 1f0) 1f0 down color)))

(defun draw-raised (canvas x y w h &key (fill (face)) hover (shadow 3))
  "A face of the color FILL that stands up from the page, lit from the top left."
  (let ((fill (if hover (bolt:mix-colors fill (paper) 0.6) fill)))
    (draw-shadow canvas x y w h (if (and hover (plusp shadow)) (1+ shadow) shadow))
    (bolt:push-rounded-gradient canvas x y w h 0f0
                                (bolt:mix-colors fill (paper) 0.55) (bolt:mix-colors fill (ink) 0.13))
    (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (ink))
    (let ((across (- w 2f0)) (down (- h 2f0)))
      (when (and (plusp across) (plusp down))
        ;; The far edges in shade, then the near ones lit.
        (bolt:push-rect canvas (+ x 1f0) (+ y h -2f0) across 1f0 (shade 78))
        (bolt:push-rect canvas (+ x w -2f0) (+ y 1f0) 1f0 down (shade 78))
        (bolt:push-rect canvas (+ x 1f0) (+ y 1f0) (max 0f0 (- across 1f0)) 1f0 (paper))
        (bolt:push-rect canvas (+ x 1f0) (+ y 1f0) 1f0 (max 0f0 (- down 1f0)) (paper))))))

(defun draw-sunken (canvas x y w h &key (fill (face)))
  "A face of the color FILL pushed into the page."
  (bolt:push-rounded-gradient canvas x y w h 0f0
                              (bolt:mix-colors fill (ink) 0.26) (bolt:mix-colors fill (ink) 0.10))
  (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (ink))
  (draw-inner-shade canvas x y w h))

(defun draw-key (canvas x y w h state &key (fill (face)) (shadow 3))
  "Something that can be pressed, in STATE: raised, sunk while it is pressed, or an outline."
  (case state
    (:disabled
     (bolt:push-rect canvas x y w h (paper))
     (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (bolt:theme-setting (bolt:current-theme) :button-disabled) 2f0 2f0))
    (:pressed (draw-sunken canvas x y w h :fill fill))
    (t (draw-raised canvas x y w h :fill fill :hover (eq state :hover) :shadow shadow))))

(defun draw-groove (canvas x y w h &key vertical)
  "A line cut into a face: dark, with the light on its far side."
  (bolt:push-rect canvas x y w h (extra-color :groove (shade 170)))
  (let ((lit (extra-color :groove-lit (paper))))
    (if vertical
        (bolt:push-rect canvas (+ x w) y 1f0 h lit)
        (bolt:push-rect canvas x (+ y h) w 1f0 lit))))

(defun draw-diamond (canvas cx cy radius color filled)
  (let ((r (max 1 (round radius))))
    (loop :for dy :from (- r) :to r
          :for span := (- r (abs dy))
          :for row-y := (- (+ cy dy) 0.5f0)
          :do (if filled
                  (bolt:push-rect canvas (- cx span) row-y (1+ (* 2 span)) 1f0 color)
                  (progn
                    (bolt:push-rect canvas (- cx span) row-y 1f0 1f0 color)
                    (when (plusp span)
                      (bolt:push-rect canvas (+ cx span) row-y 1f0 1f0 color)))))))

(defun draw-diamond-shade (canvas cx cy radius)
  "The shade of its two upper edges on the floor of a sunk diamond, inside its outline."
  (loop :with r := (round (1- radius))
        :for dy :from (- r) :below 0
        :for span := (- r (abs dy))
        :do (bolt:push-rect canvas (- cx span) (- (+ cy dy) 0.5f0) (1+ (* 2 span)) 1f0
                            (if (< dy (- 2 r))
                                (extra-color :diamond-shade (shade 70))
                                (extra-color :diamond-shade-soft (shade 18))))))

(defun draw-triangle-down (canvas cx cy color)
  (loop :for i :from 0 :below 4
        :do (bolt:push-rect canvas (- cx (- 3 i)) (+ cy i) (+ 1 (* 2 (- 3 i))) 1f0 color)))

(defun draw-grip (canvas x y w h)
  "Three grooves across the middle of a scrollbar's thumb, as many as there is room for."
  (let* ((lines (max 0 (min 3 (floor (- h 8f0) 4f0))))
         (top (+ y (ffloor (- h (- (* 4f0 lines) 2f0)) 2f0))))
    (dotimes (i lines)
      (draw-groove canvas (+ x 4f0) (+ top (* 4f0 i)) (- w 8f0) 1f0))))

(defun draw-track (canvas x y w h)
  "The sunken track that something is dragged along."
  (bolt:push-pattern canvas :checkerboard x y w h 0f0 (extra-color :track-fill (paper))
                     (extra-color :track-stipple (bolt:mix-colors (paper) (ink) 0.35)))
  (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (outline))
  (draw-inner-shade canvas x y w h))

(defun draw-ruler (canvas x y w h filled)
  "The sunken track of a slider, H tall, FILLED points of it, over a ruler's ticks at the quarters."
  (let ((ink (ink)))
    (bolt:push-pattern canvas :checkerboard x y w h 0f0 (paper)
                       (extra-color :slider-stipple (bolt:mix-colors (paper) ink 0.25)))
    (when (> filled 0f0)
      (bolt:push-rect canvas x y filled h (bolt:theme-setting (bolt:current-theme) :thumb)))
    (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (outline))
    (draw-inner-shade canvas x y w h)
    (dotimes (i 5)
      (bolt:push-rect canvas (+ x (* (max 0f0 (- w 1f0)) (/ i 4f0))) (+ y h 1f0)
                      1f0 (if (evenp i) 5f0 3f0) ink))))

(defun draw-chosen-tab (canvas x y w h)
  "The chosen tab of a bar with a rule, which stands through the rule and opens into the page."
  (let ((line (extra-color :secondary (ink))))
    (bolt:push-rect canvas x y w h (paper))
    (bolt:push-rect canvas x y w 3f0 line)
    (bolt:push-rect canvas x y 1f0 h line)
    (bolt:push-rect canvas (+ x w -1f0) y 1f0 h line)))

(defun draw-split-lines (canvas x y w h &key vertical strong)
  "The line between two panes, in the middle of X, Y, W by H: two hairlines, or a heavy one if STRONG."
  (let ((ink (extra-color (if strong :secondary :rule) (ink)))
        (cx (+ x (/ w 2f0))) (cy (+ y (/ h 2f0))))
    (if vertical
        (if strong
            (bolt:push-rect canvas (- cx 1f0) y 2f0 h ink)
            (progn
              (bolt:push-rect canvas (- cx 1.5f0) y 1f0 h ink)
              (bolt:push-rect canvas (+ cx 0.5f0) y 1f0 h ink)))
        (if strong
            (bolt:push-rect canvas x (- cy 1f0) w 2f0 ink)
            (progn
              (bolt:push-rect canvas x (- cy 1.5f0) w 1f0 ink)
              (bolt:push-rect canvas x (+ cy 0.5f0) w 1f0 ink))))))

(defun draw-split-grooves (canvas cx cy vertical)
  "The grooves of a splitter's handle whose middle is CX, CY, along the way it goes."
  (dolist (at '(-5f0 -1f0 3f0))
    (if vertical
        (draw-groove canvas (- cx 1f0) (+ cy at) 2f0 1f0)
        (draw-groove canvas (+ cx at) (- cy 1f0) 1f0 2f0 :vertical t))))

(defun draw-genera-scrollbar (style canvas x y h shown-fraction position-fraction state)
  "The bar of a scroll container, a lazy list or a list box: a raised thumb with a grip in a sunken
track, as a switch's knob is in its own; darker while it is held."
  (let ((w +bar-width+))
    (draw-track canvas x y w h)
    (multiple-value-bind (top bar)
        (bolt:scrollbar-thumb style h shown-fraction position-fraction :scroll)
      ;; Its shadow on the track, which does not reach out of the bar.
      (let ((below (min 3f0 (- h top bar))))
        (when (plusp below)
          (bolt:push-rounded-gradient canvas (+ x 1f0) (+ y top bar) (- w 2f0) below 0f0 (shade 120) (shade 30))))
      (draw-raised canvas x (+ y top) w bar :shadow 0 :fill (face (if (eq state :pressed) 0.3 0.05)))
      (draw-grip canvas x (+ y top) w bar))))

(defun draw-menu-bar (style canvas x y h shown-fraction position-fraction)
  "The bar of a menu with more rows than show, inside its frame."
  (let ((w +menu-bar-width+))
    (multiple-value-bind (track-top track) (bolt:style-scrollbar-track style h :menu)
      (draw-track canvas x (+ y track-top) w track))
    (multiple-value-bind (top bar)
        (bolt:scrollbar-thumb style h shown-fraction position-fraction :menu)
      (bolt:push-rect canvas x (+ y top) w bar (extra-color :face-light-top (paper)))
      (bolt:push-rounded-stroke canvas x (+ y top) w bar 0f0 1f0 (outline)))))

(bolt:define-style genera-style ())

(defmethod bolt:style-scrollbar-inset ((style genera-style))
  +bar-width+)

(defmethod bolt:style-metric ((style genera-style) metric)
  (case metric
    (:scrollbar-room (+ +bar-width+ 4f0))
    (t (call-next-method))))

(defmethod bolt:style-scrollbar-track ((style genera-style) h context)
  (if (eq context :menu)
      (values 5f0 (- h 10f0) 12f0)
      (values 0f0 h 24f0)))

(defmethod bolt:paint-background ((style genera-style) canvas width height theme)
  (let* ((bg (bolt:theme-setting theme :background))
         (dot (extra-color :page-stipple (bolt:mix-colors bg (bolt:theme-setting theme :text) 0.04) theme)))
    (bolt:push-rect canvas 0 0 width height bg)
    (bolt:push-pattern canvas :checkerboard 0 0 width height 0 bg dot)))

(defmethod bolt:paint-scrim ((style genera-style) canvas x y w h)
  (bolt:push-pattern canvas :checkerboard x y w h 0 (bolt:theme-setting (bolt:current-theme) :scrim) #x00000000))

(defmethod bolt:paint-focus ((style genera-style) canvas x y w h &key radius)
  (declare (ignore style radius))
  (let* ((l (- x 2f0))
         (top (- y 2f0))
         (r (+ x w 2f0))
         (b (+ y h 2f0))
         (tw 1.5f0)
         (aw (min 6f0 (/ (+ w 4f0) 3f0)))
         (ah (min 6f0 (/ (+ h 4f0) 3f0)))
         (color (bolt:theme-setting (bolt:current-theme) :ring)))
    (bolt:push-rect canvas l top aw tw color)
    (bolt:push-rect canvas l top tw ah color)
    (bolt:push-rect canvas (- r aw) top aw tw color)
    (bolt:push-rect canvas (- r tw) top tw ah color)
    (bolt:push-rect canvas l (- b tw) aw tw color)
    (bolt:push-rect canvas l (- b ah) tw ah color)
    (bolt:push-rect canvas (- r aw) (- b tw) aw tw color)
    (bolt:push-rect canvas (- r tw) (- b ah) tw ah color)))

(defmethod bolt:paint-caret ((style genera-style) canvas x y height color)
  (let ((ch (max 4f0 height)))
    (bolt:push-rounded-stroke canvas x y 6f0 ch 0f0 1f0 color)
    (bolt:push-rect canvas x y 1.5f0 ch color)))

(defmethod bolt:style-button-text ((style genera-style) theme)
  (ink theme))

(defmethod bolt:paint-button-chrome ((style genera-style) canvas x y w h &key (variant :primary) (state :normal) focused)
  (let ((theme (bolt:current-theme)))
    (case variant
      (:primary (draw-key canvas x y w h state :fill (primary-face)))
      (:secondary (draw-key canvas x y w h state))
      (:plain (case state
                ((:hover :pressed) (draw-key canvas x y w h state :shadow 2))
                (:normal
                 (bolt:push-rounded-stroke canvas (+ x 2f0) (+ y h -2f0) (max 0f0 (- w 4f0)) 1f0
                                           0f0 1f0 (extra-color :rule (bolt:theme-setting theme :dim-text))
                                           1f0 2f0)))))
    ;; Over the shadow.
    (when focused
      (bolt:paint-focus style canvas x y w h :radius 0f0))
    (if (eq state :disabled) (bolt:theme-setting theme :dim-text) (ink theme))))

(defun field-border (context invalid)
  "The color of the frame of a field of CONTEXT, as PAINT-FIELD-CHROME is given it."
  (let ((border (bolt:theme-setting (bolt:current-theme) :field-border)))
    (cond (invalid (extra-color :field-invalid-border border))
          ((eq context :code-view) (extra-color :secondary border))
          (t border))))

(defun invalid-stipple (fill enabled)
  "The color that is stippled over FILL in a field that is refused."
  (let ((stipple (bolt:mix-colors fill (ink) 0.12)))
    (if enabled (extra-color :field-invalid-stipple stipple) stipple)))

(defmethod bolt:paint-field-chrome ((style genera-style) canvas x y w h &key focused invalid (enabled t) context)
  (let* ((theme (bolt:current-theme))
         (border (field-border context invalid))
         (fill (cond ((not enabled) (bolt:theme-setting theme :field-disabled))
                     (invalid (bolt:theme-setting theme :field-invalid))
                     (t (bolt:theme-setting theme :field-fill)))))
    (when focused
      (bolt:paint-focus style canvas x y w h :radius 0f0))
    (if invalid
        (bolt:push-pattern canvas :checkerboard x y w h 0f0 fill (invalid-stipple fill enabled))
        (bolt:push-rect canvas x y w h fill))
    (cond ((not enabled)
           (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (bolt:theme-setting theme :button-disabled) 2f0 2f0))
          ((or focused invalid)
           (bolt:push-rounded-stroke canvas x y w h 0f0 2f0 border)
           (when focused
             (bolt:push-rect canvas x y 2f0 h border)))
          (t
           (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 border)))))

(defmethod bolt:paint-gutter-chrome ((style genera-style) canvas x y width height)
  (let* ((theme (bolt:current-theme))
         (rule (extra-color :secondary (bolt:theme-setting theme :field-border)))
         (rule-x (+ x width)))
    (bolt:push-rect canvas x y width height (bolt:theme-setting theme :background))
    (bolt:push-rect canvas (- rule-x 2f0) y 1f0 height rule)
    (bolt:push-rect canvas rule-x y 1f0 height rule)))

(defmethod bolt:paint-slider ((style genera-style) canvas x y w h &key (value 0f0) (variant :bar) (state :normal) focused (enabled t))
  (let* ((theme (bolt:current-theme))
         (fg (ink theme))
         (thumb-x (+ x (/ bolt:+thumb-size+ 2f0) (* (max 1f0 (- w bolt:+thumb-size+)) value)))
         (middle (+ y (/ h 2f0))))
    (cond
      ((eq variant :line)
       (let* ((lfg (if enabled fg (bolt:theme-setting theme :dim-text)))
              (bar 5f0) (tall 15f0)
              (tx (- thumb-x (/ bar 2f0)))
              (ty (- middle (/ tall 2f0))))
         (bolt:push-rect canvas x (- middle 0.5f0) w 1f0 lfg)
         (bolt:push-rect canvas x (- middle 1f0) (max 0f0 (- thumb-x x)) 2f0 lfg)
         (draw-key canvas tx ty bar tall (cond ((not enabled) :disabled) ((eq state :hover) :hover) (t :normal))
                   :shadow 2)
         (when focused
           (bolt:paint-focus style canvas tx ty bar tall :radius 0f0))))
      (t
       (draw-ruler canvas x (- middle 4f0) w 5f0 (- thumb-x x))
       (let* ((tw 12f0) (th 18f0)
              (tx (- thumb-x (/ tw 2f0)))
              (ty (- middle (/ th 2f0) 1.5f0)))
         (if enabled
             (draw-raised canvas tx ty tw th :hover (eq state :hover)
                                             :fill (face (if (eq state :pressed) 0.3 0.05)))
             (draw-key canvas tx ty tw th :disabled))
         (when enabled
           (dolist (left '(3f0 6f0))
             (draw-groove canvas (+ tx left) (+ ty 5f0) 1f0 (- th 10f0) :vertical t)))
         (when focused
           (bolt:paint-focus style canvas tx ty tw th :radius 0f0)))))))

(defmethod bolt:paint-progress ((style genera-style) canvas x y w h &key (value 0f0))
  (let* ((filled (* w value))
         (theme (bolt:current-theme))
         (fg (ink theme))
         (bg (paper theme))
         (line (outline)))
    (bolt:push-pattern canvas :checkerboard x y w h 0f0 bg
                       (extra-color :progress-stipple (bolt:mix-colors bg fg 0.16)))
    (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 line)
    (bolt:push-rounded-stroke canvas (+ x 2f0) (+ y 2f0) (max 0f0 (- w 4f0)) (max 0f0 (- h 4f0))
                              0f0 1f0 line)
    (when (> filled 0f0)
      (bolt:push-rect canvas (+ x 3f0) (+ y 3f0)
                      (max 0f0 (min (- w 6f0) (- filled 3f0)))
                      (max 0f0 (- h 6f0))
                      (bolt:theme-setting theme :thumb)))
    (loop :for i :from 1 :below 4
          :for tx := (+ x (* w (/ i 4f0)))
          :do (bolt:push-rect canvas tx (+ y h -4f0) 1f0 3f0 fg))))

(defmethod bolt:paint-segments-chrome ((style genera-style) canvas x y w h &key lefts widths count selected focused (enabled t))
  (let* ((theme (bolt:current-theme))
         (fg (ink theme)))
    (draw-key canvas x y w h (if enabled :normal :disabled))
    (dotimes (i count)
      (let ((left (+ x (svref lefts i)))
            (width (svref widths i)))
        (cond ((and enabled (= i selected))
               (draw-sunken canvas left y width h))
              ((= i selected)
               (bolt:push-rect canvas left y width h (bolt:theme-setting theme :field-disabled)))
              ((and enabled (plusp i) (/= (1- i) selected))
               (draw-groove canvas left (+ y 1f0) 1f0 (- h 2f0) :vertical t)))))
    (when focused
      (bolt:paint-focus style canvas x y w h :radius 0f0))
    (values fg fg (bolt:theme-setting theme :dim-text))))

(defmethod bolt:paint-tabs-chrome ((style genera-style) canvas x y w h &key lefts widths count selected focused (enabled t) (rule t))
  (declare (ignore enabled))
  (let* ((theme (bolt:current-theme))
         (fg (ink theme))
         (bg (paper theme)))
    (when focused
      (bolt:paint-focus style canvas x y w h :radius 0f0))
    (when rule
      (bolt:push-rect canvas x (+ y h -2f0) w 2f0 fg))
    (dotimes (i count)
      (let ((left (+ x (svref lefts i)))
            (width (svref widths i))
            (chosen (= i selected)))
        (cond
          ((not rule)
           (when chosen
             (draw-sunken canvas left y width h)))
          (chosen
           (draw-chosen-tab canvas left y width h))
          (t
           (bolt:push-rounded-gradient canvas left (+ y 2f0) width (max 0f0 (- h 4f0)) 0f0
                                       (face 0.06) (face 0.24))
           (bolt:push-rect canvas (+ left 1f0) (+ y 3f0) (max 0f0 (- width 2f0)) 1f0 bg)
           (bolt:push-rect canvas left (+ y 2f0) width 1f0 fg)
           (bolt:push-rect canvas left (+ y 2f0) 1f0 (max 0f0 (- h 4f0)) fg)
           (bolt:push-rect canvas (+ left width -1f0) (+ y 2f0) 1f0 (max 0f0 (- h 4f0)) fg)))))
    (values fg fg (bolt:theme-setting theme :dim-text))))

(defmethod bolt:paint-radio-indicator ((style genera-style) canvas x y size &key selected (state :normal) focused (enabled t))
  (let* ((theme (bolt:current-theme))
         (radius (/ size 2f0))
         (cx (+ x radius))
         (cy (+ y radius))
         (fg (if enabled (ink theme) (bolt:theme-setting theme :dim-text))))
    (when (and focused selected)
      (bolt:paint-focus style canvas x y size size :radius 0f0))
    (draw-diamond canvas cx cy (1- radius) (paper theme) t)
    (draw-diamond-shade canvas cx cy (1- radius))
    (draw-diamond canvas cx cy (if (and selected (eq state :pressed)) (- radius 2f0) (1- radius)) fg nil)
    (when selected
      (draw-diamond canvas cx cy (max 2f0 (- radius 4f0)) fg t))))

(defmethod bolt:paint-checkbox-indicator ((style genera-style) canvas x y size &key checked tick-style (state :normal) focused (enabled t))
  (let* ((theme (bolt:current-theme))
         (fg (if enabled (ink theme) (bolt:theme-setting theme :dim-text))))
    (when focused
      (bolt:paint-focus style canvas x y size size :radius 0f0))
    (cond
      ((and checked tick-style)
       (bolt:push-rect canvas x y size size
                       (if enabled (bolt:theme-setting theme :button) (bolt:theme-setting theme :button-disabled)))
       (values t (if enabled (bolt:theme-setting theme :button-text) (bolt:theme-setting theme :dim-text))))
      (t
       (bolt:push-rect canvas x y size size (paper theme))
       (bolt:push-rounded-stroke canvas x y size size 0f0 (if (eq state :pressed) 2f0 1f0) fg)
       (when enabled
         (draw-inner-shade canvas x y size size))
       (when checked
         (let ((inset 3.5f0))
           (bolt:push-rect canvas (+ x inset) (+ y inset)
                           (max 1f0 (- size (* 2f0 inset)))
                           (max 1f0 (- size (* 2f0 inset)))
                           fg)))
       (values nil nil)))))

(defmethod bolt:paint-switch-control ((style genera-style) canvas x y w h &key on (state :normal) focused (enabled t))
  (let* ((theme (bolt:current-theme))
         (knob h)
         (fg (if enabled (ink theme) (bolt:theme-setting theme :dim-text)))
         (kx (if on (+ x (- w knob)) x)))
    (cond (on
           (bolt:push-rect canvas x y w h fg))
          (t
           (draw-track canvas x y w h)))
    (if enabled
        (draw-raised canvas kx y knob knob :hover (eq state :hover) :shadow (if on 0 2)
                                           :fill (face (if (eq state :pressed) 0.3 0.05)))
        (draw-key canvas kx y knob knob :disabled))
    (when enabled
      (dolist (left '(-3f0 1f0))
        (draw-groove canvas (+ kx (ffloor knob 2f0) left) (+ y 4f0) 1f0 (- knob 8f0) :vertical t)))
    (when focused
      (bolt:paint-focus style canvas x y w h :radius 0f0))))

(defmethod bolt:paint-dropdown-chrome ((style genera-style) canvas x y w h &key (variant :popup) (state :normal) focused (enabled t) open double-arrow)
  (declare (ignore double-arrow))
  (let ((theme (bolt:current-theme))
        (cap-w 20f0))
    (case variant
      (:field
       (let ((fg (if enabled (ink theme) (bolt:theme-setting theme :dim-text))))
         (bolt:paint-field-chrome style canvas x y w h :focused focused :invalid nil :enabled enabled)
         (draw-key canvas (+ x w (- cap-w)) y cap-w h
                   (cond ((not enabled) :disabled) ((or open (eq state :pressed)) :pressed) (t state))
                   :shadow 0)
         (draw-triangle-down canvas (+ x w (- (/ cap-w 2f0))) (+ y (/ h 2f0) -2f0) fg)
         (values fg (+ x (bolt:theme-setting theme :field-padding-x)) (- w cap-w 10f0))))
      (:plain
       (when enabled
         (cond ((or open (eq state :pressed)) (draw-sunken canvas (- x 2f0) y (+ w 4f0) h))
               ((eq state :hover) (draw-raised canvas (- x 2f0) y (+ w 4f0) h :shadow 2))))
       (when focused
         (bolt:paint-focus style canvas (- x 2f0) y (+ w 4f0) h :radius 0f0))
       (values (if enabled (ink theme) (bolt:theme-setting theme :dim-text)) x w))
      (t
       (let ((fg (if enabled (ink theme) (bolt:theme-setting theme :dim-text))))
         (draw-key canvas x y w h (cond ((not enabled) :disabled) (open :pressed) (t state)))
         (when enabled
           (draw-groove canvas (+ x w (- cap-w)) (+ y 4f0) 1f0 (- h 8f0) :vertical t))
         (draw-triangle-down canvas (+ x w (- (/ cap-w 2f0))) (+ y (/ h 2f0) -2f0) fg)
         (when focused
           (bolt:paint-focus style canvas x y w h :radius 0f0))
         (values fg (+ x 8f0) (- w cap-w 12f0)))))))

(defmethod bolt:paint-menu-chrome ((style genera-style) canvas x y w h)
  (let ((fg (ink)) (bg (paper)))
    (draw-stipple-shadow canvas x y w h 3f0)
    (bolt:push-rect canvas x y w h bg)
    (bolt:push-rounded-stroke canvas x y w h 0f0 2f0 fg)
    (bolt:push-rounded-stroke canvas (+ x 3f0) (+ y 3f0) (max 0f0 (- w 6f0)) (max 0f0 (- h 6f0))
                              0f0 1f0 fg)))

(defmethod bolt:paint-menu-item-chrome ((style genera-style) canvas x y w h &key highlighted)
  (let ((theme (bolt:current-theme)))
    (when highlighted
      (bolt:push-rect canvas x y w h (bolt:theme-setting theme :row-selected)))
    (let ((fg (if highlighted (bolt:theme-setting theme :button-text) (ink theme))))
      (values fg fg))))

(defmethod bolt:paint-scrollbar ((style genera-style) canvas x y w h &key (shown-fraction 1f0) (position-fraction 0f0) (context :scroll) (state :normal))
  (if (eq context :menu)
      (draw-menu-bar style canvas (+ x w -5f0 (- +menu-bar-width+)) y h shown-fraction position-fraction)
      (draw-genera-scrollbar style canvas (+ x w (- +bar-width+)) y h
                             shown-fraction position-fraction state)))

(defconstant +edge-shade+ 14f0 "How far the shade of an edge that something goes on past reaches.")

(defmethod bolt:paint-scroll-edges ((style genera-style) canvas x y w h &key above below)
  "What scrolls is in shade where it goes on under the edge."
  (declare (ignore style))
  (let ((reach (min +edge-shade+ (/ h 4f0))))
    (when above
      (bolt:push-rounded-gradient canvas x y w reach 0f0 (shade 66) (shade 0)))
    (when below
      (bolt:push-rounded-gradient canvas x (+ y h (- reach)) w reach 0f0 (shade 0) (shade 66)))))

(defmethod bolt:paint-list-row-chrome ((style genera-style) canvas x y w h &key index selected)
  (declare (ignore style index))
  (let ((theme (bolt:current-theme)))
    (when selected
      (bolt:push-rect canvas x y w h (bolt:theme-setting theme :row-selected)))
    (if selected (bolt:theme-setting theme :button-text) (ink theme))))

(defmethod bolt:paint-tooltip-chrome ((style genera-style) canvas x y w h)
  (let ((theme (bolt:current-theme)))
    (draw-stipple-shadow canvas x y w h 2f0)
    (bolt:push-rect canvas x y w h (bolt:theme-setting theme :tooltip))
    (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (outline))
    (bolt:push-rect canvas x y 2f0 h (extra-color :secondary (ink theme)))
    (bolt:theme-setting theme :tooltip-text)))

(defmethod bolt:paint-toast-chrome ((style genera-style) canvas x y w h)
  (let ((theme (bolt:current-theme)))
    (draw-stipple-shadow canvas x y w h 2f0)
    (bolt:push-rect canvas x y w h (ink theme))
    (bolt:push-rounded-stroke canvas (+ x 2f0) (+ y 2f0) (max 0f0 (- w 4f0)) (max 0f0 (- h 4f0))
                              0f0 1f0 (paper theme))
    (paper theme)))

(defmethod bolt:paint-spinner ((style genera-style) canvas x y w h &key (step 0) (steps 8))
  (let* ((size (min w h))
         (dot (max 2f0 (* size 0.22f0)))
         (radius (/ (- size dot) 2f0))
         (cx (+ x (/ w 2f0)))
         (cy (+ y (/ h 2f0)))
         (fg (extra-color :secondary (ink))))
    (dotimes (i steps)
      (let* ((angle (* 2 pi (/ i steps)))
             (behind (mod (- step i) steps))
             (shade (bolt:mix-colors fg (paper) (min 0.85 (* behind 0.12)))))
        (bolt:push-rect canvas (- (+ cx (* radius (float (sin angle) 1f0))) (/ dot 2f0))
                        (- (- cy (* radius (float (cos angle) 1f0))) (/ dot 2f0))
                        dot dot shade)))))

(defmethod bolt:paint-splitter ((style genera-style) canvas x y w h &key vertical (state :normal) focused)
  (let* ((strong (or focused (member state '(:hover :pressed))))
         (cx (+ x (/ w 2f0)))
         (cy (+ y (/ h 2f0))))
    (draw-split-lines canvas x y w h :vertical vertical :strong strong)
    ;; The handle to take it by, with grooves along the way it goes.
    (multiple-value-bind (across down) (if vertical (values 6f0 24f0) (values 24f0 6f0))
      (when (and (<= across w) (<= down h))
        (draw-raised canvas (- cx (/ across 2f0)) (- cy (/ down 2f0)) across down
                     :hover strong :shadow 1)
        (draw-split-grooves canvas cx cy vertical)))))

(defmethod bolt:paint-panel-chrome ((style genera-style) canvas x y w h &key radius color border-color (border-width 0f0) border-dash shadows)
  ;; Every corner is square, whatever radius the panel asks for.
  (declare (ignore style radius))
  (let ((theme (bolt:current-theme)))
    (cond
      (color
       (bolt:push-rect canvas x y w h color)
       (bolt:paint-box-border canvas x y w h 0f0 border-color border-width border-dash))
      (t
       (unless shadows
         (draw-stipple-shadow canvas x y w h 2f0))
       (bolt:push-rect canvas x y w h (paper theme))
       (if (and border-color (plusp border-width))
           (bolt:paint-box-border canvas x y w h 0f0 border-color border-width border-dash)
           (progn
             (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (bolt:theme-setting theme :field-border))
             (bolt:push-rect canvas x y w 2f0 (extra-color :rule (ink theme)))))))))

(defmethod bolt:paint-pressable-chrome ((style genera-style) canvas x y w h &key radius color selected selected-color button-like
                                           (state :normal) focused (enabled t)
                                           border-color (border-width 0f0) border-dash shadows)
  (declare (ignore radius shadows))
  (let ((state (if enabled state :disabled)))
    (cond
      (selected
       (draw-sunken canvas x y w h :fill (or selected-color (primary-face))))
      (button-like
       (draw-key canvas x y w h state :fill (primary-face)))
      ((null color)
       (draw-key canvas x y w h state))
      ;; A color of the app's own has a shape too, unless what is under it shows through it.
      ((= (logand color #xFF) #xFF)
       (if enabled
           (draw-key canvas x y w h state :fill color)
           (bolt:push-rect canvas x y w h color)))
      (t
       (bolt:push-rect canvas x y w h (case state
                                        (:hover (bolt:mix-colors color (ink) 0.08))
                                        (:pressed (bolt:mix-colors color (ink) 0.18))
                                        (t color)))))
    (bolt:paint-box-border canvas x y w h 0f0 border-color border-width border-dash)
    (when focused
      (bolt:paint-focus style canvas x y w h :radius 0f0))))

(defmethod bolt:paint-popover-chrome ((style genera-style) canvas x y w h)
  (draw-stipple-shadow canvas x y w h 3f0)
  (bolt:push-rect canvas x y w h (paper))
  (bolt:push-rounded-stroke canvas x y w h 0f0 1f0 (outline))
  (bolt:push-rounded-stroke canvas (+ x 2f0) (+ y 2f0) (max 0f0 (- w 4f0)) (max 0f0 (- h 4f0))
                            0f0 1f0 (extra-color :rule (ink))))

(defmethod bolt:paint-dialog-chrome ((style genera-style) canvas x y w h)
  (let ((fg (ink)) (bg (paper)))
    (draw-stipple-shadow canvas x y w h 4f0)
    (bolt:push-rect canvas x y w h bg)
    (bolt:push-rounded-stroke canvas x y w h 0f0 2f0 fg)
    (bolt:push-rounded-stroke canvas (+ x 4f0) (+ y 4f0) (max 0f0 (- w 8f0)) (max 0f0 (- h 8f0))
                              0f0 1f0 fg)
    (bolt:push-rect canvas x y w 4f0 fg)))

(defmethod bolt:paint-divider ((style genera-style) canvas x y w h &key vertical color)
  (declare (ignore style vertical))
  (bolt:push-rect canvas x y w h
                  (cond ((null color) (extra-color :rule (ink)))
                        ((= color (bolt:theme-setting (bolt:current-theme) :field-border)) (extra-color :rule color))
                        (t color))))

(defmethod bolt:style-divider-color ((style genera-style) theme)
  (extra-color :rule (call-next-method) theme))

(defmethod bolt:paint-tree-focus ((style genera-style) canvas x y w h)
  (bolt:paint-focus style canvas x y w h :radius 0f0))

(defmethod bolt:paint-tree-row ((style genera-style) canvas x y w h &key selected (state :normal) (disclosure :none) disclosure-x)
  (let ((theme (bolt:current-theme)))
    (cond (selected
           (bolt:push-rect canvas x y w h (bolt:theme-setting theme :row-selected)))
          ((member state '(:hover :pressed))
           (bolt:push-rect canvas x y w h (bolt:theme-setting theme :row-hover))))
    (unless (eq disclosure :none)
      (let ((cx disclosure-x)
            (cy (+ y (/ h 2f0)))
            (color (if selected (bolt:theme-setting theme :button-text) (ink theme))))
        (if (eq disclosure :collapsed)
            (loop :for i :from 0 :below 4
                  :do (bolt:push-rect canvas (+ cx i) (- cy (- 3 i)) 1f0 (+ 1 (* 2 (- 3 i))) color))
            (loop :for i :from 0 :below 4
                  :do (bolt:push-rect canvas (- cx (- 3 i)) (+ cy i -1) (+ 1 (* 2 (- 3 i))) 1f0 color)))))))
