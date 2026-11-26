;;; -*- lexical-binding: t; -*-

(require 'package)
(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")))

(package-initialize)

;;; Functions

;; Checks and installs a package if not present already
(defun ensure-pkg-installed (pkg)
  (unless (package-installed-p pkg)
    (unless (assq pkg package-archive-contents)
      (package-refresh-contents))
    (package-install pkg)))

;;; Completion
(ensure-pkg-installed 'vertico)
(ensure-pkg-installed 'orderless)
(ensure-pkg-installed 'marginalia)
(ensure-pkg-installed 'consult)

(require 'vertico)
(vertico-mode 1)

(require 'orderless)
(setq completion-styles '(orderless basic)
      completion-category-defaults nil
      completion-category-overrides '((file (styles basic partial-completion))))

(require 'marginalia)
(marginalia-mode 1)

(require 'consult)

;;; User interface stuff
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(set-frame-parameter nil 'undecorated t)
(setq inhibit-startup-screen t)

;; Start emacs maximized
(add-to-list 'default-frame-alist '(fullscreen . maximized))

;;; Turn off that annoying bell
(setq ring-bell-function 'ignore)

;;; Ignore lexical-binding errors
(setq warning-suppress-types
      '((files missing-lexical-binding-cookie)))

;;; Font
(set-face-attribute 'default nil
		    :family "Iosevka NFM"
		    :weight 'medium
		    :height 120)

;;; Colorscheme (theme)
(load-theme 'modus-vivendi t)

;;; Relative line numbers
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

;;; Tree-sitter
(setq treesit-language-source-alist
      '((bash       "https://github.com/tree-sitter/tree-sitter-bash")
        (c          "https://github.com/tree-sitter/tree-sitter-c")
        (cpp        "https://github.com/tree-sitter/tree-sitter-cpp")
        (css        "https://github.com/tree-sitter/tree-sitter-css")
        (html       "https://github.com/tree-sitter/tree-sitter-html")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript")
        (json       "https://github.com/tree-sitter/tree-sitter-json")
        (python     "https://github.com/tree-sitter/tree-sitter-python")
        (rust       "https://github.com/tree-sitter/tree-sitter-rust")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
        (tsx        "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
        (yaml       "https://github.com/tree-sitter-grammars/tree-sitter-yaml")))

(setq treesit-font-lock-level 4)

;; Prefer Tree-sitter modes
(setq major-mode-remap-alist
      '((python-mode . python-ts-mode)
        (c-mode . c-ts-mode)
        (c++-mode . c++-ts-mode)
        (js-mode . js-ts-mode)
        (typescript-mode . typescript-ts-mode)
        (json-mode . json-ts-mode)
        (sh-mode . bash-ts-mode)))

;;; Setup evil mode
(defvar evil-mode-buffers nil)
(ensure-pkg-installed 'evil)
(require 'evil)
(evil-mode 1)

;; evil nerd commenter
(ensure-pkg-installed 'evil-nerd-commenter)
(require 'evil-nerd-commenter)
(evilnc-default-hotkeys)

;;; Ghostel (terminal)
(ensure-pkg-installed 'ghostel)
(require 'ghostel)


;;; Org mode
(setq org-directory "~/org/")

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages '(consult evil evil-nerd-commenter ghostel)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
