;;; init-lsp.el --- Language servers (eglot) and diagnostics (flymake).  -*- lexical-binding: t; -*-

;; eglot is built into Emacs 29+. It starts the language servers installed by mise.
;; Each language's server command is in its own init-<language>.el.
(use-package eglot
  :ensure nil
  :hook ((python-base-mode typescript-ts-base-mode js-base-mode rust-ts-mode c-ts-mode) . eglot-ensure)
  :custom
  (eglot-autoshutdown t)
  (eglot-events-buffer-config '(:size 0 :format short)))

;; Built-in flymake shows the diagnostics the servers send.
(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :bind (:map flymake-mode-map
              ("M-n" . flymake-goto-next-error)
              ("M-p" . flymake-goto-prev-error)))

(provide 'init-lsp)

;;; init-lsp.el ends here
