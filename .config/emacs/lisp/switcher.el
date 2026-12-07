;;; switcher.el --- -*- lexical-binding: t; -*-
;;; Summary:

;;; Commentary:

;;; Code:
(defgroup switcher ()
  "Make switching buffers more like switching apps."
  :group 'window)

(defcustom switcher-timer-time 3
  "How long the timer to set the next buffer should run."
  :type 'natnum)

(defvar switcher-timer nil)

(defvar-local switcher-head nil)

(defun switcher--set-next-buffers ()
  "Set the current window's next buffers to nil."
  (set-window-next-buffers (selected-window) nil)
  (setq-local switcher-head t))

;;;###autoload
(defun switcher-next-buffer (&optional arg)
  "Switch to the next buffer only if `window-next-buffers' is not non-nil.
With optional prefix ARG, switch that many times."
  (interactive "p")
  (if (window-next-buffers)
      (next-buffer arg)
    (user-error "At the bottom of the buffer list")))

(defun switcher--schedule-timer ()
  "Cancel any pending `switcher-timer' and schedule a new one."
  (when (timerp switcher-timer)
    (cancel-timer switcher-timer))
  (setq switcher-timer
        (run-with-timer switcher-timer-time nil #'switcher--set-next-buffers)))

(defun kam-switcher--buffer-change-function (&optional _frame)
  "Handle changing buffers."
  (with-current-buffer (window-old-buffer)
    (setq-local switcher-head nil))
  (with-selected-window (selected-window)
    (unless (window-minibuffer-p)
      (switcher--schedule-timer))))

(defvar switcher-mode-map (make-sparse-keymap)
  "Keymap for `switcher-mode'.")

(define-minor-mode switcher-mode
  "Make switching buffers more like using a phone."
  :init-value nil
  :global t
  :keymap switcher-mode-map
  (if switcher-mode
      (progn
        (with-current-buffer (current-buffer)
          (setq-local switcher-head t))
        (add-to-list 'window-buffer-change-functions 'kam-switcher--buffer-change-function))
    (setq window-buffer-change-functions (seq-remove (lambda (func)
                                                       (eq 'kam-switcher-function func))
                                                     window-buffer-change-functions))))

(provide 'switcher)
;;; switcher.el ends here
