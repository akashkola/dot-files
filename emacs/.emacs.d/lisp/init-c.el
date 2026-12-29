;;; init-c.el --- C: clangd (eglot), clang-format (apheleia).  -*- lexical-binding: t; -*-

;; Both tools are installed by mise (mise/.config/mise/config.toml).

;;; Mode

;; .h files open as C too. C++ is not set up. A project's .editorconfig overrides
;; the indent offset. The grammar recipe is in init-treesit.el.
(use-package c-ts-mode
  :ensure nil
  :mode ("\\.[ch]\\'" . c-ts-mode)
  :custom
  (c-ts-mode-indent-style 'bsd)
  (c-ts-mode-indent-offset 4)
  :init
  ;; Loading c-ts-mode warns that the C++ grammar is missing, so load it now and
  ;; drop that warning. An interactive startup queues warnings in
  ;; `delayed-warnings-list' to show later; batch and daemon check the
  ;; suppression list straight away.
  (require 'warnings)
  (let ((delayed-warnings-list nil)
        (warning-suppress-types (cons '(treesit) warning-suppress-types))
        (warning-suppress-log-types (cons '(treesit) warning-suppress-log-types)))
    (require 'c-ts-mode)))

;;; LSP

;; clangd is started by eglot (built-in entry). It needs the project's
;; compile_commands.json to find headers and flags.

;;; Format

;; clang-format is run by apheleia (built-in entry) and installed by mise. Format
;; on save only in projects that have a .clang-format. Without one, clang-format
;; applies LLVM style, which would rewrite code that uses another style
;; (PostgreSQL uses pgindent, for example).
(defun my/c-format-guard ()
  "Turn off format on save when no .clang-format applies to this file."
  (unless (or (locate-dominating-file default-directory ".clang-format")
              (locate-dominating-file default-directory "_clang-format"))
    (setq-local apheleia-inhibit t)))

(add-hook 'c-ts-mode-hook #'my/c-format-guard)

(provide 'init-c)

;;; init-c.el ends here
