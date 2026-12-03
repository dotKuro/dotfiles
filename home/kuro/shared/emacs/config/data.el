;;; -*- lexical-binding: t; -*-

(require 'markdown-mode)
(add-hook 'markdown-mode-hook #'kuro/eglot-ensure)

(setopt treesit-enabled-modes '(json-ts-mode))
(setq-default eglot-workspace-configuration
              '(:json (:validate (:enable t))
                :yaml (:schemas
                       (:https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/templates.gatekeeper.sh/constrainttemplate_v1.json
                        ["*.tmpl"]))))
(add-hook 'json-ts-mode-hook #'kuro/eglot-ensure)
(add-hook 'yaml-ts-mode-hook #'kuro/eglot-ensure)

(defun kuro/gatekeeper-template-p ()
  (and buffer-file-name
       (string-suffix-p ".tmpl" buffer-file-name)
       (save-excursion
         (re-search-forward
          "^apiVersion: *\\(templates\\|constraints\\)\\.gatekeeper\\.sh/"
          magic-mode-regexp-match-limit t))))

(add-to-list 'magic-mode-alist '(kuro/gatekeeper-template-p . yaml-ts-mode))
