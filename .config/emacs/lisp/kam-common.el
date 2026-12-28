;;; kam-common.el --- Common functions for my configuration -*- lexical-binding: t; -*-

;;; Summary:

;;; Commentary:

;;; Code:
(defgroup kam-common ()
  "Common commands intended to be used throughout the configuration."
  :group 'editing)

(defmacro kam-when-system-type (sys-type &rest body)
  "Run BODY forms when SYS-TYPE is equal to `system-type'.
SYS-TYPE should be a symbol corresponding to the operating system of the
host. Please see `system-type' for accepted symbols."
  (declare (indent 1) (debug (sexp def-body)))
  `(when (eq ',system-type ,sys-type)
     ,@body))

(defmacro kam-when-system-name (sys-name &rest body)
  "Run BODY forms when SYS-NAME is equal to `system-name'.
SYS-NAME should be a string corresponding to the host name of the
system."
  (declare (indent 1) (debug (sexp def-body)))
  `(when (string-equal ,(system-name) ,sys-name)
     ,@body))

(defmacro kam-with-directory (directory &rest body)
  "Run BODY forms in DIRECTORY."
  (declare (indent 1) (debug (sexp def-body)))
  `(let ((default-directory ,directory))
     ,@body))

(defmacro kam-as-sudo (&rest body)
  "Run BODY forms as Sudo."
  (declare (indent 1) (debug (sexp def-body)))
  `(let ((default-directory "/sudo::"))
     ,@body))

(defmacro kam-run-silently (&rest body)
  "Run BODY forms silently."
  (declare (indent 1) (debug (sexp def-body)))
  `(let ((inhibit-message t))
     (progn
       ,@body)
     (message nil)))

(defun kam-add-all-to-list (list-var elems)
  "Append every element in ELEMS to LIST-VAR.
ELEMS should be a list of elements."
  (dolist (elem elems)
    (add-to-list list-var elem t)))

(defun kam-variable-watcher (symbol newval operation where)
  (message "Variable %S changed from %S to %S (op: %S, buffer: %S)"
           symbol (symbol-value symbol) newval operation where))

(defun kam-write-to-file (file text &optional erase kill)
  "Write TEXT to FILE.
With optional argument ERASE, erase the buffer before writing. With
optional argument KILL, kill the buffer after writing."
  (with-current-buffer (find-file-noselect file t)
    (when erase
      (erase-buffer))
    (insert text)
    (save-buffer)
    (when kill
      (kill-buffer))))

(defun kam-disable-command (cmd)
  "Disable command CMD."
  (put cmd 'disabled t))

(defun kam-find-file-create-dir-on-trailing-slash (orig-fn filename &rest args)
  "Create directory in `find-file' if FILENAME ends with a trailing slash and doesn't exist."
  (when (and (stringp filename)
             (directory-name-p filename)
             (not (file-exists-p filename)))
    (make-directory filename t))
  (apply orig-fn filename args))

(defun kam-find-file-auto-create-missing-dirs ()
  "Auto-create missing directories in `find-file' if not found."
  (let ((target-dir (file-name-directory buffer-file-name)))
    (unless (file-exists-p target-dir)
      (make-directory target-dir t))))

(defvar kam-line-regexp-alist
  `((empty . "^[\s\t]*$")
    (indent . "^[[:blank:]]+")
    (non-empty . "^.+$")
    (list . "^\\([\s\t#*+]+\\|[0-9]+[^\s]?[).]+\\)")
    (heading . "^[=-\\*]+\\|[*]+")
    (symbol . ,(rx bol (one-or-more (not alnum) (not whitespace)) eol))
    (spaces-or-symbols . ,(rx bol (one-or-more (or whitespace (not alnum))) eol)))
  "Alist of regexp types used by `kam-line-regexp-p'.")

(defun kam-line-regexp-p (type)
  "Test for TYPE on the current line.
TYPE is the car of a cons cell in `kam-line-regexp-alist'. It matches a
regular expression."
  (when (and (not (bolp))
             (string-match-p (alist-get type kam-line-regexp-alist)
                             (buffer-substring-no-properties (line-beginning-position) (line-end-position))))))

(defun kam-line-regexp-before-point-p (type)
  "Test for TYPE before point on the current line.
TYPE is the car of a cons cell in `kam-line-regexp-alist'. It matches a
regular expression."
  (when (string-match-p (alist-get type kam-line-regexp-alist)
                        (buffer-substring-no-properties (line-beginning-position) (point)))
    t))

(defun kam-line-empty-before-point-p ()
  "Return non-nil if there are only spaces or tabs before the point on the current line."
  (when (kam-line-regexp-before-point-p 'empty)
    t))

(defun kam-line-only-spaces-or-symbols-before-point-p ()
  "Return non-nil if there are only spaces or punctuation on the current line."
  (when (kam-line-regexp-before-point-p 'spaces-or-symbols)
    t))

(defun kam-line-only-symbols-before-point-p ()
  "Return non-nil if there are only symbols before point on the current line."
  (when (kam-line-regexp-before-point-p 'symbol)
    t))

(defun kam-line-comment-p ()
  "Return non-nil if the current line contains a comment."
  (save-excursion
    (end-of-line)
    (or (nth 4 (syntax-ppss))
        (progn
          (skip-chars-backward " \t")
          (and (not (bolp))
               (nth 4 (syntax-ppss (1- (point)))))))))

(defun kam-call-function-quietly (orig-fn &rest args)
  "Call ORIG-FN with ARGS while suppressing any generated messages."
  (let ((inhibit-message t))
    (apply orig-fn args)))

(defun kam-erase-buffer-force ()
  "Erase the buffer, even if `read-only' is t."
  (let ((inhibit-read-only t))
    (erase-buffer)))

(defun kam--duplicate-buffer-substring (boundaries)
  "Duplicate buffer substring between BOUNDARIES.
BOUNDARIES is a cons cell representing buffer positions."
  (unless (consp boundaries)
    (error "`%s' is not a cons cell" boundaries))
  (let ((beg (car boundaries))
        (end (cdr boundaries)))
    (goto-char end)
    (newline)
    (insert (buffer-substring-no-properties beg end))))

(defun kam-crm-exclude-selected-p (input)
  "Filter out INPUT from `completing-read-multiple'.
Hide non-destructively the selected entries from completion table,
avoiding the risk of entering the same match twice. Use as the PREDICATE
of `completing-read-multiple'."
  (if-let* ((pos (string-match-p crm-separator input))
            (rev-input (reverse input))
            (element (reverse
                      (substring rev-input 0
                                 (string-match-p crm-separator rev-input))))
            (flag t))
      (progn
        (while pos
          (if (string= (substring input 0 pos) element)
              (setq pos nil)
            (setq input (substring input (1+ pos))
                  pos (string-match-p crm-separator input)
                  flag (when pos t))))
        (not flag))
    t))

(defun kam-active-minor-modes (&optional buffer)
  "Return a list of the active minor modes for the current buffer.
With optional argument BUFFER, return a list of the active minor modes in that buffer."
  (with-current-buffer (get-buffer (or buffer (current-buffer)))
    (let ((active-modes))
      (mapc (lambda (m)
              (when (and (boundp m) (symbol-value m))
                (push m active-modes)))
            minor-mode-list)
      active-modes)))

(defun kam-buffer-hidden-p (buf)
  "Return non-nil if BUF is hidden."
  (when (string-prefix-p " " (buffer-name buf))
    buf))

(defun kam-buffer-nonhidden-p (buf)
  "Return non-nil if BUF is non-hidden."
  (when (not (string-prefix-p " " (buffer-name buf)))
    buf))

(defun kam-nonhidden-buffers ()
  "Return a list of non-hidden buffers."
  (seq-keep (lambda (buf)
              (kam-buffer-nonhidden-p buf))
            (buffer-list)))

(defun kam-clear-echo-area (&rest _nil)
  "Clear the echo area.
Use this as advice :after a noisy function."
  (message ""))

(defun kam-first-char (str)
  "Return the first character from STR."
  (substring str 0 1))

(defun kam-filter-lines-in-string (input-string regexp &optional keep-matching)
  "Filter lines in INPUT-STRING that match REGEXP.
If KEEP-MATCHING is non-nil, keep lines that match; otherwise, remove
them. Returns the filtered string."
  (let* ((lines (split-string input-string "\\n" nil ""))
         (filtered-lines (if keep-matching
                             (cl-remove-if-not (lambda (line) (string-match-p regexp line)) lines)
                           (cl-remove-if (lambda (line) (string-match-p regexp line)) lines))))
    (mapconcat 'identity filtered-lines "\\n")))

(defun kam-reload-mode (mode)
  "Reload active minor MODE.
MODE is a symbol that represents an active minor mode. See
`kam-active-minor-modes' for reference."
  (kam-run-silently
      (call-interactively mode)
    (call-interactively mode)))

(defun kam-mark (bounds)
  "Mark between BOUNDS as a cons cell of beginning and end positions.
Point is set at whichever position is lower, and the mark is set at
whichever position is higher."
  (let ((beg (car bounds))
        (end (cdr bounds)))
    (if (> beg end)
        (progn
          (goto-char beg)
          (push-mark end t t))
      (goto-char beg)
      (push-mark end t t))))

(defun kam-read-backup-file-name (file)
  "Read backup file name FILE."
  (if-let* ((backup-files (file-backup-file-names file)))
      (completing-read "Backup version: " backup-files nil t)
    (user-error "No backup files available for file %s" (buffer-file-name))))

(define-minor-mode pager-mode
  "Minor mode for paging documents."
  :global nil
  (if pager-mode
      (progn
        (view-mode 1)
        (hide-cursor-mode 1)
        (scroll-lock-mode 1))
    (view-mode -1)
    (hide-cursor-mode -1)
    (scroll-lock-mode -1)))

(defun kam-read-feature (prompt &optional loaded-p)
  "Read feature name from the minibuffer, prompting with string PROMPT.
If optional second arg LOADED-P is non-nil, the feature must be loaded
from a file."
  (interactive (list
                "Feature: "))
  (intern (completing-read
           prompt
           (mapcar #'symbol-name
                   (if loaded-p
                       (delq nil
                             (mapcar
                              (lambda (x) (and (feature-file x) x))
                              features))
                     features)))))

(defun kam-untabify-buffer ()
  "Convert tabs to spaces in the entire buffer."
  (interactive)
  (unless indent-tabs-mode
    (untabify (point-min) (point-max))))

;;;###autoload
(defun kam-push-global-mark (&optional message)
  "Push current point to the `global-mark-ring' unconditionally.
With optional argument MESSAGE, report with a message."
  (interactive "P")
  (push-mark nil t nil)
  (add-to-history 'global-mark-ring (copy-marker (mark-marker)) global-mark-ring-max)
  (when message
    (message "Pushed point to `global-mark-ring'")))

(defun kam-push-global-mark-advice (&rest _)
  "Push current point to the `global-mark-ring'.
Intended to be used as advice :before or :after a function."
  (kam-push-global-mark t))

(defun kam-compact-filesize-to-bytes (size)
  "Convert compact SIZE string (e.g., \"1.4k\", \"5.9M\", \"4.6G\") or number to bytes.
Uses base 1024 to match `file-size-human-readable' default output."
  (cond
   ((numberp size) size)
   ((stringp size)
    (setq size (downcase size))
    (if (string-match "\\`\\s-*\\([0-9]+\\(?:\\.[0-9]+\\)?\\)\\s-*\\([kmgtpezy]?\\)\\s-*\\'"
                      (downcase size))
        (let* ((num (string-to-number (match-string 1 size)))
               (suffix (match-string 2 size))
               (power (pcase suffix
                        ("k" 1) ("m" 2) ("g" 3) ("t" 4)
                        ("p" 5) ("e" 6) ("z" 7) ("y" 8)
                        (_ 0))))
          (round (* num (expt 1024.0 power))))
      (error "Unrecognized size format: %s" size)))
   (t (error "Expected number or string, got %S" size))))

(defun kam-filesize-greater-p (size-a size-b)
  "Return non-nil if SIZE-A is strictly greater than SIZE-B.
Accepts byte integers or compact strings like \"1.4k\", \"5.9M\", \"4.6G\"."
  (> (kam-compact-filesize-to-bytes size-a)
     (kam-compact-filesize-to-bytes size-b)))

(defun kam-filesize-lesser-p (size-a size-b)
  "Return non-nil if SIZE-A is strictly lesser than SIZE-B.
Accepts byte integers or compact strings like \"1.4k\", \"5.9M\", \"4.6G\"."
  (< (kam-compact-filesize-to-bytes size-a)
     (kam-compact-filesize-to-bytes size-b)))

(provide 'kam-common)
;;; kam-common.el ends here
