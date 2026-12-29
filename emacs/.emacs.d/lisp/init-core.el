;;; init-core.el --- Editing defaults.  -*- lexical-binding: t; -*-

(make-directory (expand-file-name "backups/" my/var-dir) t)
(make-directory (expand-file-name "auto-saves/" my/var-dir) t)

(setq backup-directory-alist
      `(("." . ,(expand-file-name "backups/" my/var-dir)))
      auto-save-file-name-transforms
      `((".*" ,(expand-file-name "auto-saves/" my/var-dir) t))
      make-backup-files t
      create-lockfiles nil
      require-final-newline t
      sentence-end-double-space nil)
;; indent-tabs-mode is buffer-local, so set its default instead.
(setq-default indent-tabs-mode nil)

(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)

(delete-selection-mode 1)
(electric-pair-mode 1)
(show-paren-mode 1)
(column-number-mode 1)
(editorconfig-mode 1)          ; reads .editorconfig files, built into Emacs 30
(global-auto-revert-mode 1)
(setq save-place-file (expand-file-name "places" my/var-dir)
      recentf-save-file (expand-file-name "recentf" my/var-dir)
      savehist-file (expand-file-name "history" my/var-dir))
(save-place-mode 1)
(winner-mode 1)            ; C-c <left> restores the previous window layout
(recentf-mode 1)
(savehist-mode 1)

(use-package which-key
  :ensure nil                           ; built into Emacs 30
  :config (which-key-mode 1))

(provide 'init-core)

;;; init-core.el ends here
