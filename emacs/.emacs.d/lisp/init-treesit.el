;;; init-treesit.el --- Tree-sitter grammars.  -*- lexical-binding: t; -*-

;; Grammar sources, pinned to release tags. The tree-sitter modes need these.
(require 'treesit)
(require 'cl-lib)

(setq treesit-language-source-alist
      '((python     "https://github.com/tree-sitter/tree-sitter-python" "v0.25.0")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "v0.23.2" "typescript/src")
        (tsx        "https://github.com/tree-sitter/tree-sitter-typescript" "v0.23.2" "tsx/src")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "v0.25.0")
        (rust       "https://github.com/tree-sitter/tree-sitter-rust" "v0.24.2")
        (c          "https://github.com/tree-sitter/tree-sitter-c" "v0.24.2")))

(defun my/treesit-install-missing ()
  "Install each grammar in `treesit-language-source-alist' that is not present yet.
Run from bootstrap.sh; you can also run it by hand with M-x."
  (dolist (lang (mapcar #'car treesit-language-source-alist))
    (unless (treesit-language-available-p lang)
      (message "Installing tree-sitter grammar: %s" lang)
      (treesit-install-language-grammar lang))))

(defun my/treesit-missing ()
  "Return the names of grammars in `treesit-language-source-alist' that are not installed."
  (cl-remove-if #'treesit-language-available-p
                (mapcar #'car treesit-language-source-alist)))

(provide 'init-treesit)

;;; init-treesit.el ends here
