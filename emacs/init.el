(setq custom-file "/home/akash/.emacs.d/emacs.custom.el")
(load custom-file)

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
  

(use-package "gruber-darker-theme"
  :ensure t)

(use-package "multiple-cursors"
  :ensure t)

(load-theme 'gruber-darker 1)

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
               '((python-mode python-ts-mode) . ("ty" "server"))))



(setq custom-file "/home/akash/.emacs.d/emacs.custom.el")
(load custom-file)

; (add-to-list 'default-frame-alist `(font . "Iosevka-20"))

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


(use-package "gruber-darker-theme"
  :ensure t)

(use-package "multiple-cursors"
  :ensure t)

(load-theme 'gruber-darker 1)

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
               '((python-mode python-ts-mode) . ("ty" "server"))))


(require 'package)

(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)

(package-initialize)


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
