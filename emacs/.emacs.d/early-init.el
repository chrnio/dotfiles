;;; early-init.el --- Startup and frame settings -*- lexical-binding: t; -*-

;; Keep garbage collection infrequent while loading packages and init.el.
(setq gc-cons-threshold (* 64 1024 1024)
      gc-cons-percentage 0.6)

;; Cache package activation.  Run M-x package-quickstart-refresh once
;; after installing this configuration, and after changing package-load-list.
(setq package-quickstart t)

(defun my/restore-gc-settings ()
  "Restore normal garbage collection settings after startup."
  (setq gc-cons-threshold (* 16 1024 1024)
        gc-cons-percentage 0.1))

(add-hook 'emacs-startup-hook #'my/restore-gc-settings)

;; Preserve the existing warning preference.
(add-to-list 'warning-inhibit-types '(files missing-lexbind-cookie))

;; Configure the initial frame before it is displayed.
(setq default-frame-alist
      '((fullscreen . maximized)
        (undecorated . t)
        (menu-bar-lines . 0)
        (tool-bar-lines . 0)
        (vertical-scroll-bars . nil)))

(setq frame-inhibit-implied-resize t)

;;; early-init.el ends here
