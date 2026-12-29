;;; init.el --- Entry point.  -*- lexical-binding: t; -*-

;; Packages come from ELPA and MELPA. use-package is built into Emacs 29+.
(require 'package)
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("melpa"  . "https://melpa.org/packages/")))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(require 'use-package)
(setq use-package-always-ensure t    ; install missing packages automatically
      use-package-expand-minimally t)

;; Runtime files (custom settings, backups, caches) go in var/, which is not
;; tracked in git.
(defvar my/var-dir (expand-file-name "var/" user-emacs-directory))
(make-directory my/var-dir t)
(setq custom-file (expand-file-name "custom.el" my/var-dir))
(when (file-exists-p custom-file) (load custom-file 'noerror))

(add-to-list 'load-path (expand-file-name "lisp/" user-emacs-directory))

(require 'init-core)
(require 'init-ui)
(require 'init-completion)
(require 'init-lsp)
(require 'init-format)
(require 'init-treesit)
(require 'init-python)
(require 'init-typescript)
(require 'init-rust)
(require 'init-c)
(require 'init-tools)

;;; init.el ends here
