;;; init-typescript.el --- TypeScript/JavaScript: typescript-language-server + biome.  -*- lexical-binding: t; -*-

;;; Mode

;; Use the tree-sitter modes for every file type, including the old modes that
;; some packages still ask for. Grammars: init-treesit.el.
(setq major-mode-remap-alist
      '((typescript-mode . typescript-ts-mode)
        (js-mode . js-ts-mode)
        (javascript-mode . js-ts-mode)))

;; Extensions that Emacs does not map to the tree-sitter modes by default.
(dolist (entry '(("\\.m?js\\'"  . js-ts-mode)
                 ("\\.cjs\\'"   . js-ts-mode)
                 ("\\.[mc]?ts\\'" . typescript-ts-mode)
                 ("\\.tsx\\'"   . tsx-ts-mode)))
  (add-to-list 'auto-mode-alist entry))

;;; LSP

(defun my/tsserver-path ()
  "Return the tsserver.js to use: the project's, else the mise-pinned one."
  (let* ((project (project-current))
         (local (and project
                     (expand-file-name "node_modules/typescript/lib/tsserver.js"
                                       (project-root project)))))
    (cond
     ((and local (file-exists-p local)) local)
     ((executable-find "mise")
      (let ((dir (string-trim
                  (shell-command-to-string "mise where npm:typescript"))))
        (expand-file-name "node_modules/typescript/lib/tsserver.js" dir))))))

(defun my/tsls-contact (_interactive _project)
  "Contact for typescript-language-server, pointed at the right tsserver."
  (let ((tsserver (my/tsserver-path)))
    (if (and tsserver (file-exists-p tsserver))
        `("typescript-language-server" "--stdio"
          :initializationOptions (:tsserver (:path ,tsserver)))
      '("typescript-language-server" "--stdio"))))

(with-eval-after-load 'eglot
  ;; The server needs a TypeScript install. Use the project's own
  ;; node_modules/typescript if it has one, else the copy mise pins.
  (add-to-list 'eglot-server-programs
               '((typescript-ts-mode tsx-ts-mode js-mode js-ts-mode) . my/tsls-contact)))

;;; Format

;; Biome uses tabs when a project has no biome.json. Add one per project to choose.
(with-eval-after-load 'apheleia
  (setf (alist-get 'biome apheleia-formatters)
        '("biome" "format" "--stdin-file-path" filepath))
  (dolist (mode '(typescript-ts-mode tsx-ts-mode js-mode js-ts-mode))
    (setf (alist-get mode apheleia-mode-alist) 'biome)))

(provide 'init-typescript)

;;; init-typescript.el ends here
