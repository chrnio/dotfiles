;; init.el -*- lexical-binding: t; -*-

;; Package management
(require 'package)

(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")))

(require 'use-package)
(setq use-package-always-ensure t)

(setq custom-file (locate-user-emacs-file "custom.el"))

(when (file-exists-p custom-file)
  (load custom-file nil 'nomessage))

;; Follow symlinks by default
(setq vc-follow-symlinks t)

;; Appearance
(setq ring-bell-function #'ignore)

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

;; Themes
;; (load-theme 'modus-vivendi t)

(use-package ef-themes
  :demand t
  :config
  (load-theme 'ef-maris-dark t))

;; Typography
(defun my/setup-fonts ()
  (set-face-attribute 'default nil
                      :family "Iosevka Comfy"
                      :weight 'medium
                      :height 120)

  (set-face-attribute 'fixed-pitch nil
                      :family "Iosevka Comfy"
                      :weight 'medium
                      :height 120)

  (set-face-attribute 'variable-pitch nil
                      :family "Adwaita Sans"
                      :weight 'normal'
                      :height 120)

  (set-face-attribute 'italic nil
                      :family 'unspecified
                      :slant 'italic)

  (set-face-attribute 'bold-italic nil
                      :family 'unspecified
                      :weight 'bold
                      :slant 'italic))

(my/setup-fonts)

(add-hook 'enable-theme-functions
          (lambda (_theme)
            (my/setup-fonts)))

;; Relative line numbers
(setq display-line-numbers-type 'relative)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)

;; Completion
(use-package vertico
  :init
  (vertico-mode 1))

(use-package orderless
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides
   '((file (styles basic partial-completion)))))

(use-package marginalia
  :init
  (marginalia-mode 1))

(use-package consult
  :defer t)

;; Startup dashboard
(use-package dashboard
  :demand t
  :custom
  (dashboard-startup-banner 'official)
  (dashboard-banner-logo-title nil)
  (dashboard-center-content t)
  (dashboard-vertically-center-content t)
  (dashboard-show-shortcuts nil)
  (dashboard-set-footer nil)
  (dashboard-items '((recents . 5)
                     (projects . 5)
                     (bookmarks . 5)))
  :config
  (add-hook 'dashboard-mode-hook
            (lambda ()
              (setq-local cursor-type nil)))
  (dashboard-setup-startup-hook))

;; Tree-sitter grammars
(setq treesit-language-source-alist
      '((bash "https://github.com/tree-sitter/tree-sitter-bash")
        (c "https://github.com/tree-sitter/tree-sitter-c")
        (cpp "https://github.com/tree-sitter/tree-sitter-cpp")
        (css "https://github.com/tree-sitter/tree-sitter-css")
        (html "https://github.com/tree-sitter/tree-sitter-html")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript")
        (json "https://github.com/tree-sitter/tree-sitter-json")
        (python "https://github.com/tree-sitter/tree-sitter-python")
        (rust "https://github.com/tree-sitter/tree-sitter-rust")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript"
                    "master" "typescript/src")
        (tsx "https://github.com/tree-sitter/tree-sitter-typescript"
             "master" "tsx/src")
        (yaml "https://github.com/tree-sitter-grammars/tree-sitter-yaml")))

(setq treesit-font-lock-level 4)

;; Use tree-sitter modes when their grammars are installed.
(dolist (entry '((python python-mode python-ts-mode)
                 (c c-mode c-ts-mode)
                 (cpp c++-mode c++-ts-mode)
                 (javascript js-mode js-ts-mode)
                 (typescript typescript-mode typescript-ts-mode)
                 (json json-mode json-ts-mode)
                 (bash sh-mode bash-ts-mode)))
  (when (treesit-language-available-p (nth 0 entry))
    (add-to-list 'major-mode-remap-alist
                 (cons (nth 1 entry) (nth 2 entry)))))

;; Persistent undo
(use-package undo-fu
  :defer t)

(use-package undo-fu-session
  :custom
  (undo-fu-session-directory
   (locate-user-emacs-file "undo/"))
  :init
  (undo-fu-session-global-mode 1))

;; Evil
(use-package evil
  :init
  (setq evil-want-integration t
        evil-want-C-u-scroll t
        evil-undo-system 'undo-fu)
  :config
  (evil-mode 1)
  (evil-set-initial-state 'org-mode 'normal))

(use-package evil-org
  :after evil
  :hook (org-mode . evil-org-mode)
  :config
  (evil-org-set-key-theme
   '(navigation insert textobjects additional calendar)))

(use-package evil-org-agenda
  :ensure nil
  :after (evil org-agenda)
  :config
  (evil-org-agenda-set-keys))

(use-package evil-nerd-commenter
  :config
  (evilnc-default-hotkeys))

;; Terminal
(use-package ghostel
  :commands ghostel
  :hook (ghostel-mode . my/ghostel-setup)
  :bind (("C-`" . my/ghostel-toggle)
         :map ghostel-semi-char-mode-map
         ("C-`" . my/ghostel-toggle)))

(defun my/ghostel-setup ()
  (display-line-numbers-mode -1))

(defvar my/ghostel-popup-buffer nil)

(defun my/ghostel-toggle ()
  "Toggle a persistent terminal at the bottom."
  (interactive)
  (let ((window (and (buffer-live-p my/ghostel-popup-buffer)
                     (get-buffer-window my/ghostel-popup-buffer))))
    (if window
        (delete-window window)
      (unless (buffer-live-p my/ghostel-popup-buffer)
        (save-window-excursion
          (ghostel 99)
          (setq my/ghostel-popup-buffer (current-buffer))))
      (select-window
       (display-buffer-in-side-window
        my/ghostel-popup-buffer
        '((side . bottom)
          (slot . 0)
          (window-height . 0.30)))))))
;; Org
(use-package org
  :ensure nil
  :defer t
  :init
  (setq org-directory "~/org/"
        org-default-notes-file
        (expand-file-name "inbox.org" org-directory))
  :custom
  (org-startup-indented t)
  (org-startup-folded 'content)
  (org-startup-with-inline-images t)
  (org-hide-emphasis-markers t)
  (org-hide-leading-stars t)
  (org-pretty-entities t)
  (org-ellipsis " …")
  (org-src-fontify-natively t)
  (org-src-tab-acts-natively t)
  (org-src-preserve-indentation t)
  (org-edit-src-content-indentation 0)
  (org-return-follows-link t)
  (org-insert-heading-respect-content t)
  (org-special-ctrl-a/e t)
  (org-image-actual-width '(600))
  :hook (org-mode . my/org-mode-setup)
  :config
  (my/org-setup-faces))

;; Org appearance
(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :custom
  (org-modern-star 'replace)
  (org-modern-replace-stars '("◉" "○" "◈" "◇" "✳" "✦"))
  (org-modern-list '((?- . "•")
                     (?+ . "‣")
                     (?* . "◦")))
  (org-modern-table nil)
  (org-modern-block-name t)
  (org-modern-todo t)
  (org-modern-tag t)
  (org-modern-priority t))

(use-package org-appear
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autoemphasis t)
  (org-appear-autolinks t)
  (org-appear-autosubmarkers t))

;; Center Org buffers.
(use-package visual-fill-column
  :commands visual-fill-column-mode)

(defun my/org-mode-setup ()
  (display-line-numbers-mode -1)
  (variable-pitch-mode 1)
  (visual-line-mode 1)
  (setq-local visual-fill-column-width 100
              visual-fill-column-center-text t
              line-spacing 0.15)
  (visual-fill-column-mode 1))

;; Org typography
(defun my/org-setup-faces ()
  (dolist (face-height '((org-level-1 . 1.45)
                         (org-level-2 . 1.30)
                         (org-level-3 . 1.15)
                         (org-level-4 . 1.05)
                         (org-level-5 . 1.00)
                         (org-level-6 . 1.00)
                         (org-level-7 . 1.00)
                         (org-level-8 . 1.00)))
    (set-face-attribute (car face-height) nil
                        :family "Adwaita Sans"
                        :weight 'semibold
                        :height (cdr face-height)))

  (set-face-attribute 'org-document-title nil
                      :family "Adwaita Sans"
                      :weight 'bold
                      :height 1.8)

  (dolist (face '(org-block
                  org-block-begin-line
                  org-block-end-line
                  org-code
                  org-verbatim
                  org-table
                  org-formula
                  org-special-keyword
                  org-meta-line
                  org-checkbox))
    (when (facep face)
      (set-face-attribute face nil
                          :family "Iosevka Comfy"
                          :inherit 'fixed-pitch)))

  (with-eval-after-load 'org-indent
    (set-face-attribute 'org-indent nil
                        :family "Iosevka Comfy")))

;; Restore Org typography after changing themes.
(add-hook 'enable-theme-functions
          (lambda (_theme)
            (when (featurep 'org)
              (my/org-setup-faces))))

;; Org fringe appearance
(defun my/org-margin-background ()
  (face-remap-add-relative
   'fringe
   :background (face-background 'mode-line-inactive nil t)))

(add-hook 'org-mode-hook #'my/org-margin-background)
