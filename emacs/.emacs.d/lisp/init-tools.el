;;; init-tools.el --- Terminal inside Emacs, and Claude Code.  -*- lexical-binding: t; -*-

;; Magit: git inside Emacs. C-x g opens the status buffer.
(use-package magit
  :bind ("C-x g" . magit-status))

;; Multiple cursors: edit several places at once.
(use-package multiple-cursors)

;; ghostel: a terminal inside Emacs. Line numbers look wrong in it, so turn them off.
(use-package ghostel
  :hook (ghostel-mode . (lambda () (display-line-numbers-mode -1))))

;; claude-code-ide: Claude Code in an Emacs buffer, using ghostel as its terminal.
(use-package claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el" :rev :newest)
  :bind ("C-c C-'" . claude-code-ide-menu)
  :custom
  (claude-code-ide-terminal-backend 'ghostel)
  (claude-code-ide-use-side-window nil)
  :config
  ;; Open Claude Code in the current window, not a side window.
  (add-to-list 'display-buffer-alist
               '("\\`\\*claude-code\\["
                 (display-buffer-same-window)))
  (claude-code-ide-emacs-tools-setup))

(provide 'init-tools)

;;; init-tools.el ends here
