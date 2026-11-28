;;; kam-elisp.el --- -*- lexical-binding: t; -*-

;;; Summary:

;;; Commentary:

;;; Code:

(defun kam-elisp-header ()
  "Return the file's header as a string."
  (concat
   ";;; "
   (file-name-nondirectory (buffer-file-name))
   " --- -*- lexical-binding: t; -*-"))

(defun kam-elisp-middle ()
  "Return the main part of an Elisp file as a string."
  (concat
   ";;; Summary: \n\n"
   ";;; Commentary: \n\n"
   ";;; Code: \n"))

(defun kam-elisp-footer ()
  "Return the file's footer as a string."
  (concat
   "(provide '"
   (file-name-base (buffer-file-name))
   ")\n;;; "
   (file-name-nondirectory (buffer-file-name))
   " ends here"))

;;;###autoload
(defun kam-elisp-insert-boilerplate ()
  "Insert the boilerplate necessary for an Elisp file."
  (interactive)
  (save-excursion
    (goto-char (point-min))
    (insert (kam-elisp-header))
    (newline)
    (insert (kam-elisp-middle))
    (goto-char (point-max))
    (insert (kam-elisp-footer))))

;;;###autoload
(defun kam-elisp-insert-autoload-cookie ()
  "Insert an autoload cookie at point."
  (interactive)
  (insert ";;;###autoload"))

(defun kam-current-elisp-sexp ()
  "Return the current Elisp expression based on the position of point."
  (cond
   ((looking-at "(") (sexp-at-point))
   ((looking-back ")" 1) (elisp--preceding-sexp))
   (t (save-excursion
        (search-backward "(")
        (sexp-at-point)))))

;;;###autoload
(defun kam-eval-current-sexp ()
  "Evaluate the current sexp at point.
Additionally, if the region is active, evaluate the region. Unlike
`eval-last-sexp', the point doesn't need to be at the end of the
expression, but can be at the beginning (on the parenthesis) or
somewhere inside."
  (interactive)
  (if (region-active-p)
      (eval-region (region-beginning) (region-end))
    (eval-expression (kam-current-elisp-sexp))))

;;;###autoload
(defun kam-elisp-eval-and-print-last-sexp ()
  "Evaluate and print expression before point like `eval-print-last-sexp'.
Prepend a comment to the return value. Also copy the return value to the
`kill-ring' and set the mark to where point was before inserting the
return value."
  (declare (interactive-only t))
  (interactive)
  (if-let* ((string (thing-at-point 'sexp :no-properties))
            (_ (not (string-prefix-p ";" string)))
            (expression (read string)))
      (let ((return-value (eval expression)))
        (kill-new (format "%S" return-value))
        (message "Copied `%s'" return-value)
        (push-mark (point))
        (insert (format "\n%S\n" return-value))
        (string-insert-rectangle (+ (mark) 1) (- (point) 1) ";; => "))
    (user-error "No expression at point")))

(provide 'kam-elisp)
;;; kam-elisp.el ends here
