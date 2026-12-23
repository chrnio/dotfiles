;;; init.el --- Personal Emacs configuration -*- lexical-binding: t; -*-

;;; Package management

(require 'package)

(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")))

(require 'use-package)
(setq use-package-always-ensure t)

(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-exists-p custom-file)
  (load custom-file nil 'nomessage))


;;; General settings

(setq vc-follow-symlinks t
      ring-bell-function #'ignore)

(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))


;;; Appearance

;; (use-package ef-themes
;;   :demand t
;;   :config
;;   (load-theme 'ef-maris-dark t))

(load-theme 'modus-vivendi t)


;;; Typography

(defvar my/font-mono "Iosevka Comfy")
(defvar my/font-sans "IBM Plex Sans")
(defvar my/font-serif "IBM Plex Serif")

;; Face heights are measured in tenths of a point.
(defvar my/font-mono-height 120)
(defvar my/font-prose-height 130)

(defun my/setup-fonts ()
  "Configure the default, monospace and proportional faces."
  (set-face-attribute 'default nil
                      :family my/font-mono
                      :weight 'medium
                      :height my/font-mono-height)

  (set-face-attribute 'fixed-pitch nil
                      :family my/font-mono
                      :weight 'medium
                      :height my/font-mono-height)

  (set-face-attribute 'variable-pitch nil
                      :family my/font-serif
                      :weight 'normal
                      :height my/font-prose-height)

  ;; Emphasis should inherit the surrounding font family.
  (set-face-attribute 'italic nil
                      :family 'unspecified
                      :slant 'italic)

  (set-face-attribute 'bold-italic nil
                      :family 'unspecified
                      :weight 'bold
                      :slant 'italic))

(defun my/org-setup-indent-face ()
  "Keep Org indentation and hidden stars aligned with monospace text."
  (dolist (face '(org-indent org-hide))
    (when (facep face)
      (set-face-attribute face nil
                          :family my/font-mono
                          :height my/font-mono-height))))

(defun my/org-setup-faces ()
  "Configure serif prose, sans-serif headings and monospace Org syntax."
  ;; Scale headings against the configured prose size. Absolute face
  ;; heights avoid multiplying height through inherited outline faces.
  (dolist (entry '((org-level-1 . 1.45)
                   (org-level-2 . 1.30)
                   (org-level-3 . 1.15)
                   (org-level-4 . 1.05)
                   (org-level-5 . 1.00)
                   (org-level-6 . 1.00)
                   (org-level-7 . 1.00)
                   (org-level-8 . 1.00)))
    (set-face-attribute (car entry) nil
                        :family my/font-sans
                        :weight 'semibold
                        :height (round (* my/font-prose-height (cdr entry)))))

  (set-face-attribute 'org-document-title nil
                      :family my/font-sans
                      :weight 'bold
                      :height (round (* my/font-prose-height 1.8)))

  ;; Code, tables, and structural syntax need a fixed character width.
  ;; Preserve the theme's existing colors and face inheritance.
  (dolist (face '(org-block
                  org-block-begin-line
                  org-block-end-line
                  org-code
                  org-verbatim
                  org-table
                  org-formula
                  org-special-keyword
                  org-meta-line
                  org-checkbox
                  org-property-value
                  org-drawer
                  org-date
                  org-tag))
    (when (facep face)
      (set-face-attribute face nil
                          :family my/font-mono
                          :height my/font-mono-height)))

  (my/org-setup-indent-face))

(defun my/refresh-typography (&optional _theme)
  "Restore custom typography after enabling a theme."
  (my/setup-fonts)
  (when (featurep 'org)
    (my/org-setup-faces)))

(my/refresh-typography)
(add-hook 'enable-theme-functions #'my/refresh-typography)

(with-eval-after-load 'org-indent
  (my/org-setup-indent-face))


;;; Line numbers

(setq display-line-numbers-type 'relative)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)


;;; Minibuffer completion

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


;;; In-buffer completion and automatic pairs

(defun my/member-access-p ()
  "Return non-nil after a dot, arrow, or scope resolution operator."
  (save-excursion
    (skip-syntax-backward "w_")
    (or (eq (char-before) ?.)
        (and (>= (- (point) 2) (point-min))
             (member (buffer-substring-no-properties (- (point) 2) (point))
                     '("->" "::"))))))

(defun my/cape-keyword ()
  "Offer keywords only where member completion is not expected."
  (unless (my/member-access-p)
    (cape-keyword)))

(defun my/cape-dabbrev ()
  "Offer buffer words only where member completion is not expected."
  (unless (my/member-access-p)
    (cape-dabbrev)))

(defun my/add-completion-sources ()
  "Keep language-specific completion first; add fallback CAPFs."
  (add-hook 'completion-at-point-functions #'cape-file t t)
  (add-hook 'completion-at-point-functions #'my/cape-keyword t t)
  (add-hook 'completion-at-point-functions #'my/cape-dabbrev t t))

(defun my/code-completion-setup ()
  "Enable completion and paired delimiters in visited code files."
  ;; Do not load Corfu or Cape in *scratch* during startup.
  (when buffer-file-name
    (electric-pair-local-mode 1)
    (setq-local tab-always-indent 'complete
                ;; Keep the minibuffer's Orderless settings untouched.
                completion-styles '(basic)
                completion-category-defaults nil
                completion-category-overrides nil
                corfu-auto (not (file-remote-p default-directory)))

    (my/add-completion-sources)
    (corfu-mode 1)))

(use-package cape
  :commands (cape-file cape-keyword cape-dabbrev))

(defun my/corfu-escape ()
  "Dismiss completion and return to normal state when using Evil."
  (interactive)
  (corfu-quit)
  (when (and (bound-and-true-p evil-local-mode)
             (evil-insert-state-p))
    (evil-normal-state)))

(defun my/quit-completion-on-insert-exit ()
  "Close any active Corfu menu when Evil leaves insert state."
  (when (and (bound-and-true-p corfu-mode)
             (bound-and-true-p completion-in-region-mode))
    (corfu-quit)))

(use-package corfu
  :commands (corfu-mode corfu-quit)
  :custom
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 2)
  ;; Also request completion immediately after member-access punctuation.
  (corfu-auto-trigger ".:>")
  (corfu-preselect 'first)
  (corfu-cycle t)
  (corfu-preview-current nil)
  (corfu-quit-no-match t)
  (corfu-count 10)
  (corfu-popupinfo-delay '(0.5 . 0.2))
  :init
  (add-hook 'prog-mode-hook #'my/code-completion-setup)
  (add-hook 'conf-mode-hook #'my/code-completion-setup)
  :config
  (define-key corfu-map (kbd "TAB") #'corfu-insert)
  (define-key corfu-map (kbd "<tab>") #'corfu-insert)
  (define-key corfu-map (kbd "<up>") #'corfu-previous)
  (define-key corfu-map (kbd "<down>") #'corfu-next)
  (define-key corfu-map (kbd "<backtab>") #'corfu-previous)
  (define-key corfu-map (kbd "RET") nil)
  (define-key corfu-map (kbd "<return>") nil)
  (define-key corfu-map (kbd "<escape>") #'my/corfu-escape)
  (require 'corfu-popupinfo)
  (corfu-popupinfo-mode 1))

;; Highlight matching brackets.
(show-paren-mode 1)


;;; Startup dashboard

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


;;; Tree-sitter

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

;; These conventional modes automatically become available if the
;; corresponding tree-sitter grammar is absent.  Their code is lazy-loaded.
(use-package json-mode
  :mode ("\.json\'" . json-mode))

(use-package typescript-mode
  :mode ("\.ts\'" . typescript-mode))

(use-package rust-mode
  :mode ("\.rs\'" . rust-mode))

(use-package yaml-mode
  :mode ("\.ya?ml\'" . yaml-mode))

;; Use web-mode for TSX if the TSX grammar is not installed.
(use-package web-mode
  :mode ("\.tsx\'" . web-mode))

;; Prefer tree-sitter where both the major mode and grammar are available.
(when (and (fboundp 'treesit-available-p)
           (treesit-available-p))
  (dolist (entry '((python python-mode python-ts-mode)
                   (c c-mode c-ts-mode)
                   (cpp c++-mode c++-ts-mode)
                   (javascript js-mode js-ts-mode)
                   (typescript typescript-mode typescript-ts-mode)
                   (tsx web-mode tsx-ts-mode)
                   (json json-mode json-ts-mode)
                   (json js-json-mode json-ts-mode)
                   (bash sh-mode bash-ts-mode)
                   (css css-mode css-ts-mode)
                   (html html-mode html-ts-mode)
                   (rust rust-mode rust-ts-mode)
                   (yaml yaml-mode yaml-ts-mode)))
    (when (and (fboundp (nth 2 entry))
               (treesit-language-available-p (nth 0 entry)))
      (add-to-list 'major-mode-remap-alist
                   (cons (nth 1 entry) (nth 2 entry))))))


;;; Language servers (Eglot)

;; Make npm executables installed with --prefix ~/.local visible to GUI Emacs.
;; Keep already-present PATH entries in their original order.
(let ((bin (expand-file-name "~/.local/bin")))
  (unless (member bin exec-path)
    (setq exec-path (append exec-path (list bin))))
  (unless (member bin (split-string (or (getenv "PATH") "") path-separator t))
    (setenv "PATH" (concat (or (getenv "PATH") "") path-separator bin))))

(defconst my/language-servers
  '((((python-mode :language-id "python")
      (python-ts-mode :language-id "python"))
     . ("pylsp"))
    (((c-mode :language-id "c")
      (c-ts-mode :language-id "c")
      (c++-mode :language-id "cpp")
      (c++-ts-mode :language-id "cpp"))
     . ("clangd"))
    (((rust-mode :language-id "rust")
      (rust-ts-mode :language-id "rust"))
     . ("rust-analyzer"))
    (((js-mode :language-id "javascript")
      (js-ts-mode :language-id "javascript")
      (typescript-mode :language-id "typescript")
      (typescript-ts-mode :language-id "typescript")
      (tsx-ts-mode :language-id "typescriptreact")
      (web-mode :language-id "typescriptreact"))
     . ("typescript-language-server" "--stdio"))
    (((sh-mode :language-id "shellscript")
      (bash-ts-mode :language-id "shellscript"))
     . ("bash-language-server" "start"))
    (((html-mode :language-id "html")
      (html-ts-mode :language-id "html"))
     . ("vscode-html-language-server" "--stdio"))
    (((css-mode :language-id "css")
      (css-ts-mode :language-id "css"))
     . ("vscode-css-language-server" "--stdio"))
    (((json-mode :language-id "json")
      (js-json-mode :language-id "json")
      (json-ts-mode :language-id "json"))
     . ("vscode-json-language-server" "--stdio"))
    (((yaml-mode :language-id "yaml")
      (yaml-ts-mode :language-id "yaml"))
     . ("yaml-language-server" "--stdio")))
  "Major modes, LSP language identifiers and language-server commands.")

(defun my/language-server-command ()
  "Return the server command for the current major mode."
  (catch 'server
    (dolist (entry my/language-servers)
      (when (assq major-mode (car entry))
        (throw 'server (cdr entry))))))

(defun my/python-lsp-environment ()
  "Point pylsp's Jedi backend at a nearby .venv when present."
  (let* ((root (locate-dominating-file default-directory ".venv/bin/python"))
         (python (and root (expand-file-name ".venv/bin/python" root))))
    (when (and python (file-executable-p python))
      (setq-local eglot-workspace-configuration
                  `(:pylsp (:plugins (:jedi (:environment ,python))))))))

(defun my/eglot-maybe ()
  "Start an installed language server for a local source file."
  ;; Some markup/configuration modes do not inherit from prog-mode.
  (unless (bound-and-true-p corfu-mode)
    (my/code-completion-setup))
  (when (and buffer-file-name
             (not (file-remote-p default-directory))
             ;; web-mode is used here as the TSX fallback, not for all templates.
             (or (not (eq major-mode 'web-mode))
                 (string-match-p "\.tsx\'" buffer-file-name)))
    (let ((command (my/language-server-command)))
      (when (and command (executable-find (car command)))
        (when (memq major-mode '(python-mode python-ts-mode))
          (my/python-lsp-environment))
        (eglot-ensure)))))

(use-package eglot
  :ensure nil
  :commands (eglot eglot-ensure)
  :custom
  (eglot-autoshutdown t)
  ;; Keep connection setup asynchronous.
  (eglot-sync-connect nil)
  :init
  ;; Register hooks without loading Eglot at startup.
  (dolist (entry my/language-servers)
    (dolist (mode-spec (car entry))
      (add-hook (intern (concat (symbol-name (car mode-spec)) "-hook"))
                #'my/eglot-maybe)))
  :config
  (dolist (entry my/language-servers)
    (add-to-list 'eglot-server-programs entry))

  ;; Eglot replaces the CAPF list when connecting.  Re-add fallbacks after it.
  (add-hook 'eglot-managed-mode-hook #'my/add-completion-sources))


;;; Persistent undo

(use-package undo-fu
  :defer t)

(use-package undo-fu-session
  :custom
  (undo-fu-session-directory
   (locate-user-emacs-file "undo/"))
  :init
  (undo-fu-session-global-mode 1))


;;; Evil

(use-package evil
  :init
  (setq evil-want-integration t
        evil-want-C-u-scroll t
        evil-undo-system 'undo-fu)
  :config
  (evil-mode 1)
  (add-hook 'evil-insert-state-exit-hook #'my/quit-completion-on-insert-exit)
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


;;; Git

(use-package magit
  :commands (magit-status magit-dispatch magit-file-dispatch)
  :bind (("C-x g" . magit-status)))


;;; Key discovery

;; Which-key is built into Emacs 30 and newer.  Load it after startup.
(use-package which-key
  :ensure nil
  :defer 1
  :init
  (setq which-key-idle-delay 0.5)
  :config
  (which-key-mode 1))


;;; Terminal

(defvar my/ghostel-popup-buffer nil)

(defun my/ghostel-setup ()
  "Disable line numbers in Ghostel terminal buffers."
  (display-line-numbers-mode -1))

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

(use-package ghostel
  :commands ghostel
  :hook (ghostel-mode . my/ghostel-setup)
  :bind (("C-`" . my/ghostel-toggle)
         :map ghostel-semi-char-mode-map
         ("C-`" . my/ghostel-toggle)))


;;; Org buffer layout

(require 'face-remap)

(use-package visual-fill-column
  :commands visual-fill-column-mode)

(defvar-local my/org-fringe-remap nil)

(defun my/org-margin-background ()
  "Match the fringe background to the inactive mode line."
  (when my/org-fringe-remap
    (face-remap-remove-relative my/org-fringe-remap))
  (setq my/org-fringe-remap
        (face-remap-add-relative
         'fringe
         :background
         (face-background 'mode-line-inactive nil t))))

(defun my/org-mode-setup ()
  "Configure Org buffers for reading and editing."
  (display-line-numbers-mode -1)
  (variable-pitch-mode 1)
  (visual-line-mode 1)

  (setq-local visual-fill-column-width 90
              visual-fill-column-center-text t
              line-spacing 0.15)

  (visual-fill-column-mode 1)
  (my/org-margin-background))


;;; Org core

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


;;; Org appearance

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

;;; init.el ends here
