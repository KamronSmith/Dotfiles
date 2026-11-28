;;; claude-mode.el --- -*- lexical-binding: t; -*-
;;; Summary:

;;; Commentary:

;;; Code:
(define-derived-mode claude-mode org-mode "Claude"
  "Major mode for interacting with the Claude LLM.")

;;;###autoload
(defun claude ()
  "Get or pop to a `claude-mode' buffer."
  (interactive)
  (let ((buf (or (get-buffer "*Claude*")
                 (gptel "*Claude*"))))
    (with-current-buffer buf
      (claude-mode)
      (pop-to-buffer buf))))

(provide 'claude)
;;; claude-mode.el ends here
