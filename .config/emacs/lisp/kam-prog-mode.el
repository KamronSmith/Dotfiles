;;; kam-prog-mode.el --- -*- lexical-binding: t; -*-
;;; Summary:

;;; Commentary:

;;; Code:
(require 'kam-common)

(defun kam-prog-mode-setup ()
  "Setup function for `prog-mode'."
  (setopt-local truncate-lines t)
  (setopt-local comment-auto-fill-only-comments t)
  (indent-tabs-mode -1))

(defvar-keymap kam-prog-override-mode-map
  :doc "Keymap for `kam-prog-override-mode'.
Enable that mode for its keybindings to take over those of the current major mode.")

(define-minor-mode kam-prog-override-mode
  "Enable `kam-prog-override-mode-map'."
  :init-value nil
  :global nil
  (if kam-prog-override-mode
      (add-to-list 'emulation-mode-map-alists
                   `(kam-prog-override-mode . ,kam-prog-override-mode-map))
    (setq emulation-mode-map-alists
          (seq-remove (lambda (map)
                        (eq (car map) 'kam-prog-override-mode))
                      emulation-mode-map-alists))))

(provide 'kam-prog-mode)
;;; kam-prog-mode.el ends here
