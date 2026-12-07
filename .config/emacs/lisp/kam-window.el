;;; kam-window.el --- Extensions for the windowing system in Emacs -*- lexical-binding: t; -*-

;;; Summary:

;;; Commentary:

;;; Code:
(require 'ace-window)
(require 'consult)
(require 'kam-common)
(require 'winner)

(defgroup kam-window ()
  "Extensions for the windowing system in Emacs."
  :group 'window)

(defun kam-window-bounds ()
  "Return the start and end points of the current window as a cons cell."
  (cons (window-start) (window-end)))

(defun kam-three-or-more-windows-p (&optional frame)
  "Return non-nil if three or more windows occupy FRAME.
If FRAME is non-nil, inspect the current frame."
  (>= (length (window-list frame :no-minibuffer)) 3))

(defun kam-two-windows-p (&optional frame)
  "Return non-nil if two windows occupy FRAME.
If FRAME is non-nil, inspect the current frame."
  (= (length (window-list frame :no-minibuffer)) 2))

(defun kam-window-narrow-p ()
  "Return non-nil if the window is narrow.
Check if the `window-width' is less than `split-width-threshold'."
  (and (numberp split-width-threshold)
       (< (window-total-width) split-width-threshold)))

(defun kam-window-small-p ()
  "Return non-nil if the window is small.
Check if the `window-width' or the `window-height' is less than
`split-width-threshold' or `split-height-threshold', respectively."
  (or (and (numberp split-width-threshold)
           (< (window-total-width) split-width-threshold))
      (and (numberp split-height-threshold)
           (> (window-total-height) split-height-threshold))))

(defun kam-window-store-layout (name &optional frame)
  "Store the current frame's window configuration as frame parameter NAME.
With optional argument FRAME, save that frame's window configuration."
  (let ((frame (or frame
                   (selected-frame))))
    (set-frame-parameter frame
                         `,name
                         (window-state-get (frame-root-window)))))

(defun kam-window-restore-layout (name &optional frame)
  (if-let* ((frame (or frame (selected-frame)))
            (layout (frame-parameter frame `,name)))
      (window-state-put layout (frame-root-window) 'safe)
    (error "No window configuration for `%s'" name)))

;;;###autoload
(defun kam-quit-window (&optional arg)
  "Quit the window.
Additionally with optional ARG, kill the buffer the window contains."
  (interactive "P")
  (quit-window arg))

;;;###autoload
(defun kam-scroll-down (&optional arg)
  "Scroll down a half screen.
With optional ARG, scroll down that many times."
  (interactive "p")
  (scroll-up arg))

;;;###autoload
(defun kam-scroll-up (&optional arg)
  "Scroll up half a screen.
With optional ARG, scroll up that many times."
  (interactive "p")
  (scroll-down arg))

;;;###autoload
(defun kam-delete-window-dwim (&optional arg)
  "Do what I mean to delete the current thing.
When there is one window, THING is a window.
When optional prefix ARG (\\[universal-argument]) is provided, kill the buffer that window holds.
When there is more than one `tab-bar-mode' tab, THING is a tab."
  (declare (interactive-only t))
  (interactive "P")
  (cond
   ((length> (window-list) 1)
    (delete-window))
   ((and (length> (window-list) 1)
         arg)
    (kill-buffer-and-window))
   ((and (bound-and-true-p tab-bar-mode)
         (length> (tab-bar-tabs) 1))
    (tab-close))
   (t
    (user-error "Nothing to delete"))))

;;;###autoload
(defun kam-split-window-right ()
  "Like the normal `split-window-right' but select the newly formed window."
  (interactive)
  (split-window-right)
  (windmove-right))

;;;###autoload
(defun kam-split-window-below ()
  "Like the normal `split-window-below', but split the window at the root if there are two windows.
Additionally, select the newly formed window."
  (interactive)
  (if (kam-two-windows-p)
      (split-root-window-below)
    (split-window-below)))

;;;###autoload
(defun kam-ace-window (&optional arg)
  "Like the normal `ace-window' command, but split the window if there is only one window."
  (interactive "P")
  (if (one-window-p)
      (kam-split-window-right)
    (if arg
        (let ((aw-dispatch-always nil))
          (ace-window arg))
      (call-interactively 'ace-window))))

(defun kam-recenter-advice (&rest _)
  "Recenter the window.
Intended to be used as advice after a function moves the point."
  (ignore-errors
    (recenter)))

;;;###autoload
(defun kam-next-buffer (&optional arg)
  "Switch to the next ARGth buffer.
With universal prefix ARG, run in the next window."
  (interactive "P")
  (if-let* (((equal arg '(4)))
            (win (other-window-for-scrolling)))
      (with-selected-window win
        (next-buffer)
        (setq prefix-arg current-prefix-arg))
    (next-buffer arg)))

;;;###autoload
(defun kam-previous-buffer (&optional arg)
  "Switch to the previous ARGth buffer.
With universal prefix ARG, run in the next window."
  (interactive "P")
  (if-let* (((equal arg '(4)))
            (win (other-window-for-scrolling)))
      (with-selected-window win
        (previous-buffer)
        (setq prefix-arg current-prefix-arg))
    (previous-buffer arg)))

(defun kam-get-alternate-buffer (&optional window)
  "Return the last buffer WINDOW has displayed other than the current one."
  (let* ((prev-buffers (window-prev-buffers window))
         (head (car prev-buffers)))
    (if (eq (car head) (window-buffer window))
        (cadr prev-buffers)
      head)))

;;;###autoload
(defun kam-switch-to-alternate-buffer ()
  "Switch to the last buffer used."
  (interactive)
  (let* ((alt-buffer (kam-get-alternate-buffer)))
    (switch-to-buffer (car alt-buffer))))

(defun kam-display-command-same-window (orig-fn &rest args)
  "Call ORIG-FN with ARGS while displaying everything in the same window."
  (let ((display-buffer-overriding-action '(display-buffer-same-window)))
    (apply orig-fn args)))

(defun kam-split-window-conservatively (&optional window)
  "Split WINDOW only if absolutely necessary.
Only split if there is no split, and only split into left and right windows."
  (interactive)
  (let ((window (or window (selected-window))))
    (if (and (window-splittable-p window t)
             (= (length (window-list)) 1))
        (with-selected-window window
          (split-window-right))
      nil)))

(defun kam-no-split-window ()
  "Use in `split-window-preferred-function' to disable window splitting."
  nil)

;;;###autoload
(defun kam-toggle-delete-other-windows ()
  "Delete other windows in the frame if any, or restore previous window config."
  (interactive)
  (if (and (bound-and-true-p winner-mode)
           (equal (selected-window) (next-window)))
      (winner-undo)
    (delete-other-windows)))

;;;###autoload
(defun kam-clone-buffer-and-narrow ()
  "Clone the current buffer and narrow it."
  (interactive)
  (clone-indirect-buffer-other-window nil 'pop-to-buffer)
  (call-interactively #'kam-narrow-or-widen-dwim))

(defun kam-display-buffer-use-most-recent-window (buffer alist)
  "Display BUFFER in the most recently used window."
  (when-let* ((mru-win (get-mru-window t nil t)))
    (window--display-buffer buffer mru-win 'reuse alist)))

(defmacro kam-aw-command (command)
  "Run interactive COMMAND in AW selected window."
  (let* ((command-str (copy-sequence (symbol-name command))))
    `(defun ,(intern (format "kam-aw-%s" (string-remove-prefix "kam-" command-str))) (window)
       ,(format "Perform `%s' in AW-selected WINDOW." command)
       (aw-switch-to-window window)
       (call-interactively #',command))))

(kam-aw-command consult-buffer)
(kam-aw-command find-file)
(kam-aw-command execute-extended-command)
(kam-aw-command kam-delete-window-dwim)

(defun kam-aw-one-command (window)
  "Run a command in the AW-selected WINDOW."
  (aw-switch-to-window window)
  (with-selected-window window
    (let* ((command (key-binding
                     (read-key-sequence
                      (format "Run in %s..." (buffer-name)))))
           (this-command command))
      (call-interactively command))))

(defun kam-vertico-sort-by-window-prev (candidates)
  "Sort CANDIDATES in Vertico by recency in the active window.
Places `window-prev-buffers' at the top, and unshown candidates at the
bottom."
  (let* ((win (or (minibuffer-selected-window) (selected-window)))
         (shown-bufs (mapcar #'car (window-prev-buffers win)))
         (rank-table (make-hash-table :test 'equal))
         (fallback-rank (length shown-bufs)))
    (cl-loop for buf in shown-bufs
             for idx from 0
             for name = (buffer-name buf)
             unless (gethash name rank-table)
             do (puthash name idx rank-table))
    ;; Strip Consult's invisible multi-category prefix character if present
    (cl-flet ((clean-name (cand)
                (if (and (boundp 'consult--tofu-char)
                         (> (length cand) 0)
                         (>= (aref cand (1- (length cand))) consult--tofu-char))
                    (substring cand 0 -1)
                  cand)))
      (sort candidates
            (lambda (a b)
              (< (gethash (clean-name a) rank-table fallback-rank)
                 (gethash (clean-name b) rank-table fallback-rank)))))))S:FGD~H!'CBN=VB
(defun kam-vertico-sort-by-window-prev (candidates)
  "Sort CANDIDATES in Vertico by recency in the active window.
Places `window-prev-buffers' at the top, and unshown candidates at the
bottom."
  (let* ((win (or (minibuffer-selected-window) (selected-window)))
         (shown-bufs (mapcar #'car (window-prev-buffers win)))
         (rank-table (make-hash-table :test 'equal))
         (fallback-rank (length shown-bufs)))
    (cl-loop for buf in shown-bufs
             for idx from 0
             for name = (buffer-name buf)
             unless (gethash name rank-table)
             do (puthash name idx rank-table))
    ;; Strip Consult's invisible multi-category prefix character if present
    (cl-flet ((clean-name (cand)
                (if (and (boundp 'consult--tofu-char)
                         (> (length cand) 0)
                         (>= (aref cand (1- (length cand))) consult--tofu-char))
                    (substring cand 0 -1)
                  cand)))
      (sort candidates
            (lambda (a b)
              (< (gethash (clean-name a) rank-table fallback-rank)
                 (gethash (clean-name b) rank-table fallback-rank)))))))

(provide 'kam-window)
;;; kam-window.el ends here
