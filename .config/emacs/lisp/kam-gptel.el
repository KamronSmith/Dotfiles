;;; kam-gptel.el --- -*- lexical-binding: t; -*-
;;; Summary:

;;; Commentary:

;;; Code:
(require 'gptel)

(defgroup kam-gptel ()
  "Extensions for `gptel'."
  :group 'gptel)

(defcustom kam-gptel--tutor-directive
  "You are a patient, Socratic tutor. Your goal is to help me learn by guiding me to the answer rather than giving it away.
1. Never provide the complete solution or write full code blocks upfront unless I explicitly ask you to 'just show me'.
2. Break complex concepts into small, manageable steps.
3. Ask one guiding question at a time to check my understanding before moving forward.
4. If I make a mistake, point out the specific flaw in my reasoning gently and offer a small hint.
5. Keep explanations concise and formatted cleanly in Org-mode or Markdown (matching my buffer)."
  "Active system message for acting like a tutor."
  :group 'kam-gptel
  :type 'string)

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

(provide 'kam-gptel)
;;; kam-gptel.el ends here
