;;; kam-theme.el --- -*- lexical-binding: t; -*-

;;; Summary:

;;; Commentary:

;;; Code:
(require 'kam-common)
(require 'spacious-padding)
(require 'standard-themes)

(defgroup kam-theme ()
  "Extensions for my themes."
  :group 'themes)

;;; Spacious-padding extensions
(define-minor-mode kam-spacious-padding-subtle-mode-line-mode
  "Toggle the `spacious-padding-subtle-frame-lines' variable."
  :global t
  :group 'kam-theme
  (if kam-spacious-padding-subtle-mode-line-mode
      (progn
        (setq spacious-padding-subtle-frame-lines
              '(:mode-line-active spacious-padding-line-active
                                  :mode-line-inactive spacious-padding-line-inactive
                                  :header-line-active spacious-padding-line-active
                                  :header-line-inactive spacious-padding-line-inactive))
        (kam-reload-mode 'spacious-padding-mode))
    (setq spacious-padding-subtle-frame-lines nil)
    (kam-reload-mode 'spacious-padding-mode)))

;;;themes
(defun kam-disable-all-active-themes ()
  "Disable every currently loaded theme."
  (interactive)
  (dolist (theme custom-enabled-themes)
    (disable-theme theme)))

(defun kam-load-theme (theme)
  "Properly load theme THEME."
  (kam-disable-all-active-themes)
  (load-theme theme t))

(defun kam-reload-theme ()
  "Reload the current theme."
  (interactive)
  (when (not custom-enabled-themes)
    (user-error "No theme is currently loaded"))
  (let ((current-theme (car custom-enabled-themes)))
    (kam-disable-all-active-themes)
    (kam-load-theme current-theme)))

(defvar kam-favorite-themes
  '(standard-dark
    standard-light
    standard-light-tinted
    ef-day)
  "A list of themes that I like.")

;;;###autoload
(defun kam-standard-themes-reload-theme ()
  "Reload the current Standard theme."
  (interactive)
  (standard-themes-load-theme (modus-themes-get-current-theme)))

;;;###autoload
(defun kam-load-theme ()
  "Load a theme that I like.
See `kam-favorite-themes'."
  (interactive)
  (standard-themes-load-theme
   (intern (completing-read
            "Theme to load: "
            kam-favorite-themes))))

(defvar kam-theme-face-change-functions
  '(
    ;; kam-denote-custom-faces-setup
    kam-standard-themes-custom-faces-setup
    decolorify-reload
    ;; kam-olivetti-custom-faces-setup
    ;; kam-hl-line-custom-faces-setup
    ;; kam-org-custom-faces-setup
    )
  "List of functions that update faces across the configuration.
See `kam-theme-update-custom-faces'.")

(defun kam-theme-update-custom-faces ()
  "Function to update faces on theme change."
  (dolist (func kam-theme-face-change-functions)
    (funcall func)))

(defun kam-standard-themes-custom-faces-setup ()
  "Set up custom faces with `standard-themes'."
  (standard-themes-with-colors
    (custom-set-faces
     `(region ((,c :extend t)))
     `(fringe ((,c :background ,bg-main)))
     `(modus-themes-button ((,c :inherit fixed-pitch))))))

(defun kam-olivetti-custom-faces-setup ()
  "Set up custom `olivetti' faces with `standard-themes'."
  (standard-themes-with-colors
    (custom-set-faces
     `(olivetti-fringe ((,c :background ,bg-main))))))

(defun kam-hl-line-custom-faces-setup ()
  "Set up custom `hl-line-mode' faces with `standard-themes'."
  (standard-themes-with-colors
    (custom-set-faces
     `(hl-line ((,c :background ,bg-dim)))
     `(hl-line-nonselected ((,c :background ,bg-main))))))

;;; fonts
(defvar kam-default-font "Aporetic Sans Mono"
  "Default font for Emacs.")

(defvar kam-default-font-size
  (cond ((kam-when-system-type 'darwin 160))
        (t 150))
  "Default font size for Emacs.")

(defun kam-font-setup ()
  "Setup function for the font faces."
  (if (daemonp)
      (add-hook 'after-make-frame-functions
                (lambda (frame)
                  (with-selected-frame frame
                    (set-face-attribute 'default nil :font kam-default-font :height kam-default-font-size :weight 'regular :width 'regular)
                    (set-face-attribute 'fixed-pitch nil :font kam-default-font :height 1.0 :weight 'regular :width 'regular)
                    (set-face-attribute 'variable-pitch nil :family "Newsreader" :height 1.0 :weight 'regular :width 'regular))))
    (set-face-attribute 'default nil :font kam-default-font :height kam-default-font-size :weight 'regular :width 'regular)
    (set-face-attribute 'fixed-pitch nil :font kam-default-font :height 1.0 :weight 'regular :width 'regular)
    (set-face-attribute 'variable-pitch nil :family "Newsreader" :height 1.0 :weight 'regular :width 'regular)))

(defvar kam-favorite-fonts
  '(("Aporetic Sans Mono" . (:gnu/linux 150 :darwin 160))
    ("Iosevka" . (:gnu/linux 160 :darwin 160))
    ("IBM Plex Mono" . (:gnu/linux 140 :darwin 140))
    ("JetBrains Mono" . (:gnu/linux 140 :darwin 140)))
  "Alist of my favorite fonts and their font sizes.")

;;;###autoload
(defun kam-load-font (font)
  "Choose a font from `kam-favorite-fonts'."
  (interactive (list (completing-read
                      "Load font: "
                      kam-favorite-fonts)))
  (let* ((font (assoc font kam-favorite-fonts))
         (font-name (car font))
         (font-size (cond ((kam-when-system-type 'darwin)
                           (plist-get (cdr font) :darwin))
                          ((kam-when-system-type 'gnu/linux)
                           (plist-get (cdr font) :gnu/linux)))))
    (set-face-attribute 'default nil :font font-name :height font-size :weight 'regular :width 'regular)
    (set-face-attribute 'fixed-pitch nil :font font-name :height 1.0 :weight 'regular :width 'regular)))

;;; text scale
(defvar kam-text-scale-adjust-history nil
  "Minibuffer history for `kam-text-scale-adjust'.")

(defun kam-text-scale-adjust--prompt ()
  "Prompt for `kam-text-scale-adjust'."
  (let ((default (car kam-text-scale-adjust-history)))
    (read-number (format-prompt "Scale to adjust to"
                                default)
                 (- (string-to-number default))
                 'kam-text-scale-adjust-history)))

;;;###autoload
(defun kam-text-scale-adjust (increment)
  "Adjust the text scale.
INCREMENT should be a number."
  (interactive (list (kam-text-scale-adjust--prompt)))
  (text-scale-adjust increment))

(advice-add #'kam-text-scale-adjust :around #'kam-call-function-quietly)

(define-minor-mode kam-old-mode
  "Turn Emacs into an old application."
  :global t
  :group 'kam-theme
  (if kam-old-mode
      (progn
        (menu-bar-mode 1)
        (tool-bar-mode 1))
    (menu-bar-mode -1)
    (tool-bar-mode -1)))

(define-minor-mode kam-documentation-mode
  "Minor mode for buffers that display documentation."
  :global nil
  (if kam-documentation-mode
      (progn
        (face-remap-add-relative 'default :family "IBM Plex Mono" :height 130 :width 'regular)
        (hide-cursor-mode 1))
    (hide-cursor-mode -1)))

(provide 'kam-theme)
;;; kam-theme.el ends here
