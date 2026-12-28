(defsystem "almighty-bolt-genera"
  :version "0.1.0"
  :description "The Genera design system for almighty-bolt: the widgets of the Symbolics Lisp Machine, square, shaded and gray"
  :author "Micah Killian"
  :maintainer "Micah Killian <micah@almightylisp.com>"
  :license "MIT"
  :pathname "src"
  :serial t
  :depends-on ("almighty-bolt")
  :components ((:file "style")
               (:file "themes")
               (:file "almighty-bolt-genera"))
  :in-order-to ((test-op (test-op "almighty-bolt-genera/tests"))))

(defsystem "almighty-bolt-genera/tests"
  :description "Apps drawn in the design system's themes and worked as a person would, with no window"
  :depends-on ("almighty-bolt-genera" "almighty-bolt/test-support" "lisp-unit2")
  :pathname "t"
  :components ((:file "genera"))
  :perform (test-op (o s)
                    (let* ((db (uiop:symbol-call :lisp-unit2 :run-tests
                                                 :package :almighty-bolt-genera/t/genera))
                           (bad (append (uiop:symbol-call :lisp-unit2 :failed db)
                                        (uiop:symbol-call :lisp-unit2 :errors db))))
                      (uiop:symbol-call :lisp-unit2 :print-summary db)
                      (when bad
                        (error "~d Genera tests failed." (length bad))))))
