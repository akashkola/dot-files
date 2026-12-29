;;; init-format.el --- Format on save with apheleia.  -*- lexical-binding: t; -*-

;; apheleia runs formatters asynchronously and does not move point. Each
;; language's formatter settings are in its own init-<language>.el.
(use-package apheleia
  :config
  (apheleia-global-mode 1))

(provide 'init-format)

;;; init-format.el ends here
