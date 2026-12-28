(defpackage #:almighty-bolt-genera/t/genera
  ;; The library's public package, and what shows an app with no window and works it, are used whole.
  (:use #:cl #:lisp-unit2 #:almighty-bolt #:almighty-bolt/test-support/screen)
  (:local-nicknames (#:core #:almighty-bolt/internals)
                    (#:checks #:almighty-bolt/test-support/style-checks)
                    (#:s #:almighty-bolt/ui/semantics)
                    (#:genera #:almighty-bolt-genera)))

(in-package #:almighty-bolt-genera/t/genera)

;;; Apps drawn in :genera, with no window: what each of its widgets is drawn with, and that they work.

(defun screen-hash (screen)
  (core:display-list-hash (screen-list screen)))

(define-test genera-is-written-down-and-read-again-and-can-be-read ()
  (checks:check-theme :genera :genera))

(define-test genera-has-a-caret-that-blinks ()
  (checks:check-caret :genera))

(define-test genera-has-scrollbars-that-are-dragged ()
  (checks:check-scrollbars :genera))

(define-test genera-draws-an-icon-in-the-color-of-the-words-beside-it ()
  (checks:check-icons :genera))

(define-test genera-gives-windows-their-theme-if-nothing-else-has ()
  (assert-eq :genera (theme-name (window-theme :light)))
  (assert-eq :genera (theme-name (window-theme :dark))))

(define-test a-button-in-genera-is-pressed-and-says-so ()
  (let* ((presses 0)
         (screen (show-one (:genera) (when (button "Go" :id :go) (incf presses))))
         (resting (screen-hash screen)))
    (hold-at screen :go :pressed)
    (assert-false (eql resting (screen-hash screen)))
    (pointer screen :up 25 25 :button 0)
    (assert-eql 1 presses)
    (pointer screen :move 1 1)
    (assert-eql resting (screen-hash screen))))

(define-test genera-has-stippled-shadows-and-crisp-frames-and-no-blur ()
  (assert-eql 0 (theme-setting (find-theme :genera) :radius))
  (let ((commands (commands-of (show-sized (lambda () (make-showcase :genera)) 800f0 1400f0))))
    (assert-true (of-kind core:+command-checkerboard+ commands))
    (assert-true (edge-strokes commands))
    (assert-false (of-kind core:+command-shadow+ commands))))

(define-test genera-is-square-has-a-wide-bar-and-shade-where-there-is-more ()
  (let* ((screen (show-sized (lambda () (make-barred :genera)) 400f0 640f0))
         (ink (theme-setting (find-theme :genera) :text)))
    (labels ((gradients (id wide)
               ;; The gradients in ID that are as wide as what shows (WIDE) or as the bar, as how far
               ;; down each begins and its color there.
               (multiple-value-bind (x y w h) (core:lookup-target (screen-app screen) id)
                 (loop :for (kind cx cy cw nil nil color) :in (commands-of screen)
                       :when (and (= kind core:+command-rounded-gradient+)
                                  (<= x cx (+ x w)) (<= y cy (+ y h))
                                  (if wide (>= cw 180) (= cw 16)))
                         :collect (cons (- cy y) color))))
             (shaded (id)
               ;; Which edges are in shade: :above, :below.
               (loop :for (from) :in (gradients id t)
                     :collect (if (< from 20) :above :below)))
             (thumb (id) (cdr (first (gradients id nil)))))
      ;; What is inside is kept out of the wide bar.
      (assert-eql 180f0 (third (s:node-bounds (node-of screen 0))))
      (dolist (id '(:scroll :lazy :list))
        (let ((resting (thumb id)))
          (assert-true (> (contrast-ratio resting ink) 15) id)
          ;; At the top: more below only. In the middle: both. At the end: above only.
          (assert-equal '(:below) (shaded id) id)
          (let ((y (drag-in screen id 216 10 50)))
            (assert-equal '(:above :below) (shaded id) id)
            ;; Held, the thumb is darker, and not black.
            (assert-true (> (contrast-ratio resting (thumb id)) 1.2) id)
            (assert-true (> (contrast-ratio (thumb id) ink) 10) id)
            (pointer screen :move 216 (+ y 200) :buttons 1)
            (assert-equal '(:above) (shaded id) id)
            (pointer screen :up 216 (+ y 200) :button 0)
            (assert-eql resting (thumb id) id)))))
    ;; Nothing has round corners, though a panel's :radius is 8 if not given.
    (let ((square (show-sized
                   (lambda ()
                     (lambda ()
                       (with-theme (:genera)
                         (column ()
                           (panel (:id :cell :all 8 :color :row-hover :border-color :text)
                             (label "a" :id :words))
                           (pressable (:id :key :all 8 :color :row-hover :border-color :text)
                             (label "b" :id :words))
                           (pressable (:id :glass :all 8 :color "#00000020")
                             (label "c" :id :words))))))
                   200f0 200f0)))
      (loop :for (kind nil nil nil nil radius) :in (commands-of square)
            :when (or (= kind core:+command-rounded-rect+) (= kind core:+command-rounded-gradient+)
                      (> kind core:+command-rounded-stroke+))
              :do (assert-true (zerop radius) kind)))))

(define-test genera-buttons-are-light-stand-over-a-shadow-and-sink-when-pressed ()
  (let ((ink (theme-setting (find-theme :genera) :text)))
    (dolist (look '(:primary :secondary :pressable :colored :toggle))
      (let ((screen (show-sized
                     (lambda ()
                       (lambda ()
                         (with-theme (:genera)
                           (padding (:all 20)
                             (ecase look
                               ((:primary :secondary) (button "Go" :id :go :style look))
                               (:pressable (pressable (:id :go :all 6 :look :button) (label "Go" :id :words)))
                               (:colored (pressable (:id :go :all 6 :color :row-hover) (label "Go" :id :words)))
                               (:toggle (pressable (:id :go :all 6 :selected t) (label "Go" :id :words))))))))
                     200f0 100f0)))
        (multiple-value-bind (x y w h) (core:lookup-target (screen-app screen) :go)
          (flet ((faces ()
                   (loop :for (kind nil nil nil nil nil color) :in (commands-of screen)
                         :when (= kind core:+command-rounded-gradient+) :collect color))
                 (edges ()
                   (loop :for (kind cx cy cw ch) :in (commands-of screen)
                         :when (> kind core:+command-rounded-stroke+) :collect (list cx cy cw ch)))
                 (words ()
                   (remove-duplicates (loop :for (kind nil nil nil nil nil color) :in (commands-of screen)
                                            :when (= kind core:+command-glyph+) :collect color)))
                 (cast-shadow ()
                   ;; What reaches past the face, down and to the right.
                   (loop :for (kind cx cy cw ch nil color) :in (commands-of screen)
                         :when (and (= kind core:+command-rect+) (< x cx (+ x 10)) (< y cy (+ y 10))
                                    (> (+ cx cw) (+ x w)) (> (+ cy ch) (+ y h)))
                           :collect color)))
            (flet ((check-face ()
                     ;; One light face, its words in ink that reads on it, and one edge, its own.
                     (assert-eql 1 (length (faces)) look)
                     (assert-true (> (contrast-ratio (first (faces)) ink) 7) look (faces))
                     (assert-equal (list ink) (words) look)
                     (assert-equal (list (list x y w h)) (edges) look)))
              (check-face)
              (unless (eq look :toggle)
                (assert-true (cast-shadow) look)
                ;; You can see the page through it.
                (assert-true (every (lambda (color) (< (logand color #xFF) 128)) (cast-shadow)) look)
                (let ((raised (first (faces))))
                  (pointer screen :move (+ x 5) (+ y 5))
                  (check-face)
                  (assert-true (cast-shadow) look)
                  (pointer screen :down (+ x 5) (+ y 5) :button 0 :buttons 1)
                  (check-face)
                  (assert-false (cast-shadow) look)
                  (assert-true (> (contrast-ratio raised (first (faces))) 1.2) look))))))))))

;;; --- Almighty widget style ---

(define-test the-caret-of-genera-is-a-hollow-block ()
  (let* ((theme (make-theme :base :genera :caret "#ff0000"))
         (screen (show-one (theme) (text-field "Go" :id :go))))
    (key screen #\Tab)
    ;; Its outline, and the bar at the letter it is before.
    (assert-equal '(6f0 1.5f0)
                  (loop :for (nil nil nil width nil nil color) :in (commands-over screen :go)
                        :when (eql color (parse-color "#ff0000")) :collect width))))

(define-test a-dialog-of-genera-has-two-frames ()
  (let ((screen (show-one (:genera :width 400f0)
                  (stack (:id :all :width 360 :height 160)
                    (dialog (:id :ask :open t :title "Sure?") (label "Go" :id :words))))))
    (assert-eql 2 (length (edge-strokes (commands-over screen :ask))))))

(define-test the-scrim-of-genera-is-the-color-a-theme-gives-it ()
  (loop :for (theme scrim) :in (list (list :genera #x00000070)
                                     (list (make-theme :name :test-scrim :base :genera :scrim "#11223344")
                                           #x11223344))
        :do (let ((screen (show-one (theme :width 400f0)
                            (stack (:id :all :width 360 :height 160)
                              (dialog (:id :ask :open t :title "Sure?") (label "Go" :id :words))))))
              (assert-true (find scrim (of-kind core:+command-checkerboard+ (commands-of screen))
                                 :key #'seventh)))))

;;; A style that an app makes from Genera's, with what Genera draws with.
(define-style plain-genera-style (genera:genera-style))

(defmethod paint-button-chrome ((style plain-genera-style) canvas x y w h &key &allow-other-keys)
  (push-rect canvas x y w h (genera:paper))
  (genera:draw-groove canvas x (+ y h -2f0) w 1f0)
  (genera:ink))

(define-test a-style-made-from-genera-can-draw-with-what-it-draws-with ()
  (define-theme :test-plain-genera (:base :genera) :style :plain-genera)
  (let ((commands (commands-over (show-pressable :test-plain-genera :primary) :go)))
    (assert-eql (theme-setting (find-theme :genera) :panel) (seventh (first commands)))
    (assert-eql (theme-setting (find-theme :genera) :text)
                (seventh (first (of-kind core:+command-glyph+ commands))))
    (assert-false (of-kind core:+command-rounded-gradient+ commands))))
