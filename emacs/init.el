(setq custom-file (locate-user-emacs-file "emacs.custom.el"))
(load custom-file)

;; PACKAGES (must come before any use-package :ensure t)
(require 'package)
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(add-to-list 'default-frame-alist `(font . "Iosevka-20"))

(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(column-number-mode 1)
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)
(setq inhibit-startup-screen t)

(let ((backup-dir (expand-file-name "backups/" user-emacs-directory))
      (auto-save-dir (expand-file-name "auto-save/" user-emacs-directory)))
  (make-directory backup-dir t)
  (make-directory auto-save-dir t)

  (setq backup-directory-alist
        `(("." . ,backup-dir)))

  (setq auto-save-file-name-transforms
        `((".*" ,auto-save-dir t))))

(use-package vertico
  :ensure t
  :config
  (vertico-mode 1))

(use-package marginalia
  :ensure t
  :config
  (marginalia-mode 1))

(use-package savehist
  :ensure nil
  :config
  (savehist-mode 1))

(use-package orderless
  :ensure t
  :config
  (setq completion-styles '(orderless basic))
  (setq completion-category-defaults nil))

(use-package gruber-darker-theme
  :ensure t
  :config
  (load-theme 'gruber-darker t))

(use-package multiple-cursors
  :ensure t)

;; AUTO COMPLETION

;; 1. Auto-completion popup UI (Corfu)
(use-package corfu
  :ensure t
  :custom
  (corfu-auto t)                 ;; Enable automatic popup completion
  (corfu-auto-delay 0.05)        ;; Fast popup delay
  (corfu-auto-prefix 1)          ;; Trigger after 1 character
  (corfu-cycle t)                ;; Allow cycling through candidates
  :init
  (global-corfu-mode))

;; 2. Built-in LSP client (Eglot) with ty
(use-package eglot
  :ensure nil                    ;; Built-in on Emacs 29+
  :hook ((python-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure))
  :config
  ;; Point Eglot to `ty` instead of pyright/pylsp
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("ty" "server")))
  ;; rust-analyzer, using clippy instead of `cargo check` for diagnostics
  (add-to-list 'eglot-server-programs
               '((rust-ts-mode rust-mode) .
                 ("rust-analyzer" :initializationOptions
                  (:check (:command "clippy"))))))

;; RUST

;; Make sure Emacs can find cargo, rustc and rust-analyzer
(let ((cargo-bin (expand-file-name "~/.cargo/bin")))
  (add-to-list 'exec-path cargo-bin)
  (setenv "PATH" (concat cargo-bin ":" (getenv "PATH"))))

;; Tree-sitter grammar (install once: M-x treesit-install-language-grammar RET rust)
(with-eval-after-load 'treesit
  (add-to-list 'treesit-language-source-alist
               '(rust "https://github.com/tree-sitter/tree-sitter-rust")))

(use-package rust-ts-mode
  :ensure nil                    ;; Built-in on Emacs 29+
  :mode "\\.rs\\'"
  :hook ((rust-ts-mode . eglot-ensure)
         (rust-ts-mode . (lambda ()
                           (add-hook 'before-save-hook #'eglot-format-buffer nil t)))))

;; PYTHON TESTING

(use-package python-pytest
  :ensure t
  :custom
  (python-pytest-preferred-project-manager 'project)
  (python-pytest-executable "uv run python -m pytest")
  :bind
  ("C-c t" . python-pytest-dispatch))

;; PYTHON DEBUGGING

(use-package dape
  :ensure t
  :config
  (add-to-list
   'dape-configs
   '(pytest
     modes (python-mode python-ts-mode)
     command "uv"
     command-args ("run" "python" "-m" "debugpy.adapter")
     :type "python"
     :request "launch"
     :cwd dape-cwd-fn
     :module "pytest"
     :args ["-s" "-v"]
     :justMyCode t))
  :bind
  ("<f5>" . dape)
  ("<f9>" . dape-breakpoint-toggle)
  ("<f10>" . dape-next)
  ("<f11>" . dape-step-in)
  ("S-<f11>" . dape-step-out)
  ("S-<f5>" . dape-quit))

;; TERMINAL

(use-package ghostel
  :ensure t
  :hook
  (ghostel-mode . (lambda () (display-line-numbers-mode -1))))

(use-package claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el"
       :rev :newest)
  :bind ("C-c C-'" . claude-code-ide-menu)
  :config
  (setq claude-code-ide-terminal-backend 'ghostel)
  ;; Open Claude Code as a regular buffer in the current (main) window
  ;; instead of a dedicated side window.
  (setq claude-code-ide-use-side-window nil)
  (add-to-list 'display-buffer-alist
               '("\\`\\*claude-code\\["
                 (display-buffer-same-window)))
  (claude-code-ide-emacs-tools-setup))

;; WINDOWS

;; C-c <left> restores the previous window layout, e.g. after C-x 1.
(winner-mode 1)
