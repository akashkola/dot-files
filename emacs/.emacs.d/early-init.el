;;; early-init.el --- Runs before the GUI and package system.  -*- lexical-binding: t; -*-

;; Faster startup: defer GC, and keep package.el out of the startup path.
;; init.el sets up packages itself.
(setq gc-cons-threshold most-positive-fixnum
      package-enable-at-startup nil)

(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 16 1024 1024))))

;; Hide chrome before the first frame is drawn, to avoid a flash.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;;; early-init.el ends here
