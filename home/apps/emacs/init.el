;;; -*- lexical-binding: t; -*-

(setq custom-file
      (expand-file-name "custom.el" user-emacs-directory))

(load custom-file 'noerror)

(let ((backups (expand-file-name "backups/" user-emacs-directory)))
  (make-directory backups t)
  (setq backup-directory-alist `(("." . ,backups))
        auto-save-file-name-transforms `((".*" ,backups t))
        lock-file-name-transforms `((".*" ,backups t))))

(tool-bar-mode 0)
(menu-bar-mode 0)
(scroll-bar-mode 0)

(set-face-attribute 'default nil :height 105) ; Same as Kitty (kitty.nix)

(use-package display-line-numbers
  :hook ((prog-mode text-mode conf-mode) . display-line-numbers-mode)
  :config
  (setq display-line-numbers-type 'relative))

(add-to-list 'default-frame-alist
             '(fullscreen . maximized))

;; Opening files and switching buffers
(use-package ido
  :init
  (setq ido-enable-flex-matching t
        ido-use-virtual-buffers t) ; Recent files in C-x b
  (recentf-mode 1)
  (ido-mode 1)
  (ido-everywhere 1))

;; Every other list, and search like Telescope
(use-package vertico
  :init
  (setq completion-styles '(basic substring flex)) ; flex is fuzzy
  (vertico-mode 1)
  (savehist-mode 1))

(use-package consult
  :bind (("M-s d" . consult-fd)
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)))

;; Language server for Rust and TypeScript (languages.nix)
(use-package eglot
  :hook ((rust-ts-mode typescript-ts-mode tsx-ts-mode nix-mode) . eglot-ensure)
  :bind (:map eglot-mode-map ("C-c f" . eglot-format-buffer))
  :config (add-hook 'eglot-managed-mode-hook
		    (lambda ()
		      (add-hook 'before-save-hook #'eglot-format-buffer nil t))))

;; Completion popup
(use-package corfu
  :init
  (setq corfu-auto t
        text-mode-ispell-word-completion nil) ; Needs a word list
  (global-corfu-mode 1))

;; System clipboard for Emacs in a terminal, the window has it already
(use-package xclip
  :if (and (getenv "WAYLAND_DISPLAY") (locate-library "xclip"))
  :init
  (setq xclip-method 'wl-copy)
  :config
  (xclip-mode 1))

(use-package vterm
  :commands vterm
  :hook (vterm-mode . with-editor-export-git-editor) ; git commit opens in this Emacs
  :config
  (require 'git-commit)
  (setq vterm-max-scrollback 10000))
