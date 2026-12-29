;;; init-ui.el --- Look and feel.  -*- lexical-binding: t; -*-

;; Built-in theme, so there is no theme package to pin.
(load-theme 'modus-vivendi-tinted t)

;; Iosevka is installed through the fonts package in this repo.
(when (find-font (font-spec :family "Iosevka"))
  (set-face-attribute 'default nil :family "Iosevka" :height 110))

;; Line numbers, relative to the cursor (useful for vertical moves like 5j).
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)

(setq inhibit-startup-screen t
      ring-bell-function 'ignore)

(provide 'init-ui)

;;; init-ui.el ends here
