;;; init-python.el --- Python: ty (types) and ruff (lint, format).  -*- lexical-binding: t; -*-

;;; Mode

(use-package python
  :ensure nil
  :mode ("\\.py\\'" . python-ts-mode))

;;; LSP

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs '((python-mode python-ts-mode) . ("ty" "server"))))

;;; Format

(with-eval-after-load 'apheleia
  (setf (alist-get 'ruff apheleia-formatters)
        '("ruff" "format" "--stdin-filename" filepath "-"))
  (setf (alist-get 'python-mode apheleia-mode-alist) 'ruff)
  (setf (alist-get 'python-ts-mode apheleia-mode-alist) 'ruff))

;;; Lint

;; ruff lint diagnostics, through flymake. ty handles types via eglot.
(use-package flymake-ruff
  :hook ((python-mode python-ts-mode) . flymake-ruff-load))

(with-eval-after-load 'eglot
  ;; eglot replaces flymake's diagnostic sources when the server connects, which
  ;; drops ruff's lint warnings. Add ruff back once eglot is running.
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (when (derived-mode-p 'python-base-mode)
                (flymake-ruff-load)))))

(provide 'init-python)

;;; init-python.el ends here
