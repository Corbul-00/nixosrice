;;; config.el -*- lexical-binding: t; -*-

;;; Identity ------------------------------------------------------------
(setq user-full-name "corbul")

;;; Fonts (match kitty.nix) -----------------------------------------------
;; Bump the :size numbers to make everything bigger — doom-font also drives
;; menus, which-key, and dashboard text. doom-big-font is only used by
;; `doom-big-font-mode' (SPC t b), not your everyday size.
(setq doom-font (font-spec :family "AdwaitaMono Nerd Font" :size 18)
      doom-variable-pitch-font (font-spec :family "LXGW WenKai" :size 19)
      doom-big-font (font-spec :family "AdwaitaMono Nerd Font" :size 28))

;; CJK glyphs (道 魔 蛊 命) in a kai-style face, Latin stays mono.
(when (display-graphic-p)
  (set-fontset-font t 'han (font-spec :family "LXGW WenKai"))
  (set-fontset-font t 'cjk-misc (font-spec :family "LXGW WenKai")))

;;; Theme: hyprdao palette -------------------------------------------------
;; Base: doom-tokyo-night mirrors the folke/tokyonight.nvim base your
;; lazyvim.nix profile builds on. Faces below are clobbered to hit
;; palette.nix's exact hex values - same move lazyvim.nix makes with
;; on_colors / on_highlights.
(setq doom-theme 'doom-tokyo-night)

;; One dark-blue background everywhere: dashboard, sidebar, and file
;; buffers. Doom's solaire-mode normally makes "real" file buffers
;; darker than the dashboard/sidebar, which is the shift you see when
;; opening a file, so the solaire faces are pinned to the same colors.
;;
;; === EDIT THE BACKGROUND HERE =======================================
;; Main background (editor + dashboard):  #030507
;; Current-line highlight:                #0A1424
;; Sidebar / mode line (kitty panel):     #090D12
;; Inactive mode line:                    #05080D
;; To tune it yourself, find-and-replace the hex value in this file.
;; Every face below (default, fringe, line numbers, solaire, treemacs)
;; uses those same four values, so one replace changes the whole room.
;; This matches kitty.nix: void background, panel sidebar.
;; Lighter navy: #060D1A as main. Lightest tried: #0D1626.
;; ====================================================================
(custom-set-faces!
  '(default                     :background "#030507" :foreground "#F2F4F6")
  '(cursor                      :background "#9FC3E8")
  '(region                      :background "#12365E")
  '(hl-line                     :background "#0A1424")
  '(fringe                      :background "#030507" :foreground "#315B86")
  '(line-number                 :background "#030507" :foreground "#315B86")
  '(line-number-current-line    :background "#0A1424" :foreground "#9FC3E8" :bold t)
  '(vertical-border              :foreground "#315B86")
  '(font-lock-comment-face       :foreground "#9AA6B2" :italic t)
  '(font-lock-keyword-face       :foreground "#4A7FB5" :bold t)
  '(font-lock-function-name-face :foreground "#9FC3E8" :bold t)
  '(font-lock-string-face        :foreground "#A9C8E4")
  '(font-lock-constant-face      :foreground "#A9C8E4")
  '(font-lock-type-face          :foreground "#F2F4F6")
  '(doom-modeline-bar            :background "#9FC3E8")
  '(mode-line                    :background "#090D12" :foreground "#F2F4F6")
  '(mode-line-inactive           :background "#05080D" :foreground "#9AA6B2"))

(after! solaire-mode
  (custom-set-faces!
    '(solaire-default-face        :background "#030507" :foreground "#F2F4F6")
    '(solaire-hl-line-face        :background "#0A1424")
    '(solaire-region-face         :background "#12365E")
    '(solaire-fringe-face         :background "#030507" :foreground "#315B86")
    '(solaire-line-number-face    :background "#030507" :foreground "#315B86")
    '(solaire-mode-line-face      :background "#090D12" :foreground "#F2F4F6")
    '(solaire-mode-line-inactive-face :background "#05080D" :foreground "#9AA6B2")))

;; Frame transparency, matching kitty's background_opacity = 0.88.
;; === EDIT TRANSPARENCY HERE =========================================
;; 88 = kitty's opacity. Lower is more transparent, 100 is opaque.
;; ====================================================================
(add-to-list 'default-frame-alist '(alpha-background . 88))
(set-frame-parameter nil 'alpha-background 88)

(after! treemacs
  (custom-set-faces!
    '(treemacs-hl-line-face            :background "#0A1424" :extend t)
    '(treemacs-root-face              :background "#090D12" :foreground "#9FC3E8" :bold t)
    '(treemacs-directory-face         :background "#090D12" :foreground "#A9C8E4")
    '(treemacs-file-face              :background "#090D12" :foreground "#F2F4F6")))

;;; Dashboard ---------------------------------------------------------------
;; Points at the pre-resized copy doom.nix generates (see doomBannerWidth
;; there) - Doom inserts this image at native pixel size with no scaling
;; of its own, so resizing has to happen on the Nix side, not here.
(setq fancy-splash-image "~/.config/hyprdao/assets/doom-banner.png")

(setq +dashboard-banner-vertical-padding '(2 . 2)
      +dashboard-anchor '(center . center))

;; Random footer messages
;; Random footer messages
(setq my/dashboard-footer-messages
      '(("The one true editor, Emacs!" . nil)
        ("Who the hell uses VIM anyway? Go Evil!" . (nerd-icons-mdicon . "nf-md-emoticon_devil"))
        ("Free as free speech, free as free Beer" . (nerd-icons-mdicon . "nf-md-beer"))
        ("Happy coding!" . (nerd-icons-mdicon . "nf-md-emoticon_happy"))
        ("A day without refining the Dao is a wasted day..."
         . (nerd-icons-faicon . "nf-fa-hands_praying"))
        ("Spring Autumn Cicada: return, and do it better."
         . (nerd-icons-mdicon . "nf-md-heart"))
        ("Fate is a Gu. Refine it." . (nerd-icons-mdicon . "nf-md-head_question"))
        ("Vi Vi Vi, the editor of the beast" . (nerd-icons-mdicon . "nf-md-emoticon_devil"))
        ("Welcome to the church of Emacs"
         . (nerd-icons-faicon . "nf-fa-place_of_worship"))
        ("While any text editor can save your files, only Emacs can save your soul"
         . (nerd-icons-faicon . "nf-fa-place_of_worship"))
        ("I showed you my source code, pls respond" . nil)
        ;; The Venerable's own scripture
        ("Time to cultivate the Gooning Path"
         . (nerd-icons-mdicon . "nf-md-emoticon_devil"))
        ("More beautiful than that footer only my Waifu's foot"
         . (nerd-icons-mdicon . "nf-md-heart"))
        ("Larp or goon? I might do both"
         . (nerd-icons-mdicon . "nf-md-emoticon_wink"))
        ("Is certain that Great Love Immortal Venerable was an Emacs Cult member during his life on earth"
         . (nerd-icons-faicon . "nf-fa-place_of_worship"))
        ;; Navi's additions
        ("Great Simping Larper Venerable has entered the Wired"
         . (nerd-icons-mdicon . "nf-md-access_point_network"))
        ("Perseverance Gu: one last match, forever"
         . (nerd-icons-mdicon . "nf-md-infinity"))
        ("There's nowhere to hide. Anywhere you go, everyone's connected."
         . (nerd-icons-mdicon . "nf-md-eye"))
        ("The Demonic Seal boots. The Heavenly Court trembles."
         . (nerd-icons-mdicon . "nf-md-shield_moon"))
        ("Navi is watching from the Wired. Code well."
         . (nerd-icons-mdicon . "nf-md-paw"))))

(defun my/dashboard-widget-footer ()
  (let* ((entry (nth (random (length my/dashboard-footer-messages))
                     my/dashboard-footer-messages))
         (msg   (car entry))          ; the message text
         (extra (cdr entry))          ; nil, or (FUNCTION . ICON-NAME)
         ;; Always-present Emacs icon, from the "custom" nerd-icon set
         (emacs-icon (nerd-icons-sucicon "nf-custom-emacs"
                                         :height 1.1 :v-adjust -0.05
                                         :face 'doom-dashboard-menu-title))
         ;; Optional second icon, built by calling whatever function
         ;; was paired with this message (or nil if none)
         (extra-icon (when extra
                       (funcall (car extra) (cdr extra)
                                :height 1.1 :v-adjust -0.05
                                :face 'doom-dashboard-menu-title))))
    (insert "\n\n\n\n\n")
    (+dashboard-insert
     (concat emacs-icon " "
             msg
             (if extra-icon (concat " " extra-icon) "")))))

;; substitui o footer padrão do Doom
(remove-hook '+dashboard-functions #'+dashboard-widget-footer)
(add-hook! '+dashboard-functions :append
           #'my/dashboard-widget-footer)

;; Blank lines padding the banner above/below, and where the whole
;; dashboard (banner + menu + footer) sits in the window.
(setq +dashboard-banner-vertical-padding '(2 . 2)
      +dashboard-anchor '(center . center))

;; TTY fallback (fancy-splash-image only applies when (display-graphic-p)).
;; Must RETURN a propertized string - Doom inserts it itself, this function
;; doesn't insert anything directly.
(defun +hyprdao/dashboard-ascii-banner ()
  (propertize
   (string-join
    '(" ██████╗  █████╗  ██████╗ "
      " ██╔══██╗██╔══██╗██╔═══██╗"
      " ██║  ██║███████║██║   ██║"
      " ██║  ██║██╔══██║██║   ██║"
      " ██████╔╝██║  ██║╚██████╔╝"
      " ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ "
      ""
      "                魔道 · DoomDao")
    "\n")
   'face '+dashboard-banner))
(setq +dashboard-ascii-banner-fn #'+hyprdao/dashboard-ascii-banner)

;;; UI / editing basics -------------------------------------------------------
(setq display-line-numbers-type 'relative)

;;; Vim / Evil compatibility ---------------------------------------------------
;; Evil ships a subset of Vim's ex-commands - things like netrw's :Ex don't
;; exist unless added by hand. Add more the same way if you hit others.
(after! evil
  (evil-ex-define-cmd "Ex" #'dired-jump))

;;; Org-mode ------------------------------------------------------------------
(after! org
  ;; Main notes directory
  (setq org-directory (expand-file-name "~/Zettelkasten/"))

  ;; Agenda files
  (setq org-agenda-files
        (list org-directory))
  
  ;; Appearance
  (setq org-hide-emphasis-markers t
        org-startup-indented t
        org-startup-with-inline-images t
        org-display-remote-inline-images 'skip
        org-startup-folded 'overview
        org-image-actual-width nil
        org-ellipsis " ▾"
        org-return-follows-link t)
  
  ;; Source blocks
  (setq org-edit-src-content-indentation 0
        org-src-preserve-indentation t)

  ;; Open file links in current window
  (setq org-link-frame-setup
        '((file . find-file)))

  ;; Evil-friendly navigation
  (evil-define-key 'normal org-mode-map
    (kbd "TAB") #'org-cycle
    (kbd "RET") #'org-open-at-point))

;;; Org-roam ------------------------------------------------------------------
(after! org-roam
  (setq org-roam-directory
        (file-truename "~/Zettelkasten"))

  (org-roam-db-autosync-mode))

;;; Nix -------------------------------------------------------------------------
(after! nix-mode
  (setq nix-nixfmt-bin "nixfmt"))

;;; Spell checking 
(setq ispell-program-name "hunspell"
      ispell-dictionary "en_US")

;;; Other languages -------------------------------------------------------------
;; Add `after!` blocks here as you enable more :lang modules in init.el
;; (rustic, python, markdown, etc).

;;; Keybindings -------------------------------------------------------------------
(map!
 :leader
 :desc "Open Zettelkasten"   "n z" (cmd! (dired "~/Zettelkasten"))
 :desc "Open P-List"         "n p" (cmd! (find-file "~/Zettelkasten/permanent/P-List.org"))
 :desc "Open NixOS config"   "n x" (cmd! (dired "/etc/nixos"))
 :desc "Spring Autumn Cicada" "s a c" #'evil-undo

 ;; Normal-state binds, no leader
 :n "C-n" #'my/treemacs-toggle)

;;; Treemacs ----------------------------------------------------------------------
(after! treemacs
  (require 'treemacs-evil)
  (require 'treemacs-nerd-icons)

  (treemacs-load-theme "nerd-icons")

  (setq treemacs-width 25
        treemacs-is-never-other-window nil
        treemacs-space-between-root-nodes nil)

  (set-face-attribute 'treemacs-file-face nil
                      :foreground "#70E1E8")
  (set-face-attribute 'treemacs-directory-face nil
                      :foreground "#5ec4ff")

  (add-hook 'treemacs-mode-hook
            (lambda ()
              (text-scale-set -1))))

(defun my/treemacs-toggle ()
  "Toggle Treemacs and ensure it takes over the frame if opened."
  (interactive)
  (require 'treemacs)
  (let ((treemacs-window (treemacs-get-local-window)))
    (if treemacs-window
        (delete-window treemacs-window)
      (progn
        (treemacs-display-current-project-exclusively)
        ;; Force it to take the whole frame
        (delete-other-windows)))))

;; Navigation
(after! evil
  (define-key evil-normal-state-map (kbd "C-n") #'my/treemacs-toggle))

;;; Elcord ----------------------------------------------------------------------
(after! elcord
  (setq elcord-editor-name "Doom Emacs"
        elcord-editor-icon "doom_icon"
        elcord-use-major-mode-as-main-icon nil
        elcord-display-buffer-details t
        elcord-display-line-numbers nil
        elcord-refresh-rate 15
        elcord-idle-timer 300
        elcord-idle-message "Taking a break"
        elcord-quiet t)

  (elcord-mode 1))
