;;; early-init.el -*- lexical-binding: t; -*-

;; Reduce garbage collection during startup.
(setq gc-cons-threshold (* 64 1024 1024)
      gc-cons-percentage 0.6)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 16 1024 1024)
                  gc-cons-percentage 0.1)))

;; Suppress missing lexical-binding warnings.
(add-to-list 'warning-inhibit-types
             '(files missing-lexbind-cookie))

;; Configure the frame before it is displayed.
(setq default-frame-alist
      '((fullscreen . maximized)
        (undecorated . t)
        (menu-bar-lines . 0)
        (tool-bar-lines . 0)
        (vertical-scroll-bars . nil)))

(setq frame-inhibit-implied-resize t)
