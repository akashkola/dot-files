;;; init-completion.el --- Minibuffer and in-buffer completion.  -*- lexical-binding: t; -*-

;; Minibuffer: vertico (vertical list), orderless (matching), marginalia (notes).
(use-package vertico
  :init (vertico-mode 1))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :init (marginalia-mode 1))

;; In-buffer: corfu (popup) with cape (extra sources such as file paths).
(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-cycle t)
  :init (global-corfu-mode 1))

(use-package cape
  :init
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev))

(provide 'init-completion)

;;; init-completion.el ends here
