;;; publish.el --- Gaelan's homesite publisher -*- lexical-binding: t; -*-

;; Author: Gaelan D'costa <gaelan@fastmail.ca>
;; URL: https://github.com/RobotDisco/robotdisco.github.io
;; Version: 0.0.2
;; SPDX-License-Identifier: 0BSD

;;; Commentary:

;; This is the publishing system for Gaelan's web site, it being based on
;; org-publish as found in Emacs.

;;; Code:

;; We don't want to making our working directory the current working directory
;; of where this file was being run. Instead, we want to grab the directory under
;; which _this file_, the file being loaded, is located. We can pull this from
;; the LOAD-FILE-NAME variable and extract out its directory. If we do wind up
;; running this in an interactive session, LOAD-FILE-NAME will be nil and we
;; will infer the file path from BUFFER-FILE-NAME instead.
(setq default-directory (file-name-directory (or load-file-name
						 buffer-file-name)))

;; org-publish stores a cached recollection of whether a page has been published
;; or not in the user's homedir; move it into the project itself
(setq org-publish-timestamp-directory (expand-file-name ".org-timestamps/"))

;; Set some public defaults that will be used to auto-generate some primordial
;; templating for the published content.
(setq user-full-name "Gaelan D'costa"
      user-mail-address "gaelan@fastmail.ca")

;; Required libraries for exporting and publishing org-based content.
(require 'org)
(require 'ox-publish)

(setq org-publish-project-alist
      '(("website" :components ("styles" "pages"))
	("pages"
	 :base-directory "pages/"
	 :publishing-directory "public/"
	 ;; These are the default values, but we explicitly note that we
	 ;; take only .org files and publish them by converting them into HTML.
	 :base-extension "org"
	 :publishing-function org-html-publish-to-html
	 ;; Disable org's pre-supplied CSS formatting
	 :html-head-include-default-style nil
	 :html-head "<link rel=\"stylesheet\" href=\"/styles/style.css\">"
	 ;; Disable stock post-amble, insert copyright notice
	 :html-postamble "<hr /><p class=\"attribution\">&copy; 2026 %a. Hand-built in <a href=\"https://www.gnu.org/software/emacs/\">Emacs</a> with <a href=\"https://orgmode.org\">Org-mode</a> &ndash; thanks for reading.</p>")
	("styles"
	 :base-directory "assets/styles/"
	 :publishing-directory "public/styles/"
	 :base-extension "css"
	 :publishing-function org-publish-attachment)))

(provide 'gaelan-homesite-publish)
;;; publish.el ends here
