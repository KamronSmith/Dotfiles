;;; switcher.el --- -*- lexical-binding: t; -*-
;;; Summary:

;;; Commentary:

;;; Code:
(defgroup switcher ()
  "Make switching buffers more like switching apps."
  :group 'window)

(defcustom switcher-timer-time 5
  "How long the timer to set the next buffer should run."
  :type 'natnum
  :group 'switcher)

(defcustom switcher-set-head-commands
  '(consult-buffer
    consult-ripgrep
    switcher-alternate-buffer)
  "Commands that immediately set the head."
  :type '(repeat symbol)
  :group 'switcher)

(defvar switcher-buffers nil
  "List of buffers for `switcher-mode'.")

(defvar-local switcher-head nil)

(defvar switcher-timer nil)

(defun switcher--set-buffers (buffers &optional window)
  "Set window parameter `switcher-buffers' to BUFFERS.
With optional argument WINDOW, do it in that window."
  (set-window-parameter (or window (selected-window)) 'switcher-buffers buffers))

(defun switcher--get-buffers (&optional window)
  "Return a list of buffers from window parameter `switcher-buffers'.
With optional argument WINDOW, do it in that window."
  (window-parameter (or window (selected-window)) 'switcher-buffers))

(defun switcher--get-current-buffer-index (&optional window)
  "Return the index of the current window in `switcher-buffers'.
With optional argument WINDOW, do it in that window."
  (cl-position (window-buffer) (switcher--get-buffers)))

(defun switcher--get-buffer-index (index)
  "Return the buffer at INDEX in `switcher-buffers'."
  (nth index (switcher--get-buffers)))

(defun switcher--set-current-head (&optional window)
  "Set the current buffer to be topmost in `switcher-buffers'.
With optional argument WINDOW, do it in that window."
  (let* ((buffers (switcher--get-buffers window))
         (cur-buf (window-buffer window))
         (minus (seq-remove (lambda (buf) (eq cur-buf buf)) buffers))
         (complete (push cur-buf minus)))
    (switcher--set-buffers complete window)))

(defun switcher--set-current-head-advice (&rest _ignore)
  "A simple wrapper around `switcher--set-current-head'."
  (switcher--set-current-head))

(defun switcher--get-alternate-buffer ()
  "Return the second most recent buffer from `switcher-buffers'."
  (cadr (switcher--get-buffers)))

(defun switcher--add-advices ()
  "Set advices for `switcher-set-head-commands'."
  (dolist (cmd switcher-set-head-commands)
    (advice-add cmd :after 'switcher--set-current-head-advice)))

(defun switcher--remove-advices ()
  "Remove advices from `switcher-set-head-commands'."
  (dolist (cmd switcher-set-head-commands)
    (advice-remove cmd 'switcher--set-current-head-advice)))

;;;###autoload
(defun switcher-alternate-buffer ()
  "Switch to the most recent buffer in `switcher-buffers'."
  (interactive)
  (switch-to-buffer (switcher--get-alternate-buffer)))

;;;###autoload
(defun switcher-next-buffer (&optional arg)
  "Switch to the next buffer in `switcher-buffers'.
If the user is at the topmost buffer, display a message and do not
switch. With optional ARG, switch that many buffers. If switching ARG
buffers would cause the user to go over the topmost buffer, switch to
the topmost buffer instead."
  (interactive "p")
  (unless (switcher--get-buffers)
    (user-error "No buffers!"))
  (when (< (- (switcher--get-current-buffer-index) arg) 0)
    (user-error "Top of the chain!"))
  (switch-to-buffer (nth (- (switcher--get-current-buffer-index) arg) (switcher--get-buffers))))

;;;###autoload
(defun switcher-previous-buffer (&optional arg)
"Switch to the previous buffer in `switcher-buffers'.
If the user is at the bottommost buffer, display a message and do not
switch. With optional ARG, switch that many buffers. If switching ARG
buffers would cause the user to go below the bottommost buffer, switch to
the bottommost buffer instead."
(interactive "p")
(unless (switcher--get-buffers)
  (user-error "No buffers!"))
(let ((index (switcher--get-current-buffer-index))
      (buf (switcher--get-buffer-index arg)))
  ;; check if the user is trying to switch out of bounds and normalize it
  (cond ((>= (+ index arg) (length (switcher--get-buffers)))
         (setq arg (1- (length (switcher--get-buffers))))
         (switch-to-buffer (nth arg (switcher--get-buffers)))
         (message "Bottom of the chain!"))
        (t
         (switch-to-buffer (nth (+ index arg) (switcher--get-buffers)))))))

(defun switcher--schedule-timer ()
  "Cancel any pending `switcher-timer' and schedule a new one."
  (when (timerp switcher-timer)
    (cancel-timer switcher-timer))
  (setq switcher-timer
        (run-with-timer switcher-timer-time nil #'switcher--set-current-head)))

(defun switcher--buffer-change-function (&optional _frame)
  "Handle changing buffers."
  (with-selected-window (selected-window)
    (unless (window-minibuffer-p)
      (switcher--schedule-timer))))

(defun switcher--window-configuration-change-function (&optional _frame)
  "Handle changing windows."
  (let ((old-bufs (switcher--get-buffers (previous-window))))
    (with-selected-window (selected-window)
      (unless (window-minibuffer-p)
        (switcher--set-buffers old-bufs)))))

(defvar switcher-mode-map (make-sparse-keymap)
  "Keymap for `switcher-mode'.")

(define-minor-mode switcher-mode
  "Make switching buffers more like using a phone."
  :init-value nil
  :global t
  :keymap switcher-mode-map
  (if switcher-mode
      (progn
        (switcher--set-buffers (kam-nonhidden-buffers))
        (add-to-list 'window-buffer-change-functions 'switcher--buffer-change-function)
        (add-hook 'window-configuration-change-hook 'switcher--window-configuration-change-function)
        (switcher--add-advices))
    (setq window-buffer-change-functions (seq-remove (lambda (func) (eq 'kam-switcher-function func)) window-buffer-change-functions))
    (switcher--remove-advices)))

(provide 'switcher)
;;; switcher.el ends here
