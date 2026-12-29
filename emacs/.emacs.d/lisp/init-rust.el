;;; init-rust.el --- Rust: rust-analyzer (eglot), rustfmt (apheleia).  -*- lexical-binding: t; -*-

;; Both tools are installed by mise (mise/.config/mise/config.toml).

;;; Mode

;; The grammar recipe is in init-treesit.el.
(add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-ts-mode))

;;; LSP

;; Clippy lints in addition to the compiler errors. eglot loads later, so wait for it.
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((rust-ts-mode rust-mode) .
                 ("rust-analyzer" :initializationOptions (:check (:command "clippy"))))))

;;; Format

;; rustfmt needs the edition, or `async fn` fails to format.
(with-eval-after-load 'apheleia
  (setf (alist-get 'rustfmt apheleia-formatters)
        '("rustfmt" "--quiet" "--emit" "stdout" "--edition" "2024")))

(provide 'init-rust)

;;; init-rust.el ends here
