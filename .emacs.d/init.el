;;; init.el --- wj 的 Emacs 配置 -*- lexical-binding: t; -*-

;; 当前 macOS 的 Emacs 内置 GCC 会误判系统版本；编译 Lisp / vterm 共用此目标。
;; Linux 使用自身编译器默认值，不覆盖环境。
(when (eq system-type 'darwin)
  (setenv "MACOSX_DEPLOYMENT_TARGET" "15.0"))

(require 'package)
(require 'package-vc)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(require 'use-package)
(setq use-package-always-ensure t)    ;;启用自动启用/安装

;; Customize 自动生成的机器状态留在本机；手写设置统一在下面维护。
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror 'nomessage)

;;; 2. 基本编辑

;; 备份与自动保存集中存放，避免在代码 / dotfiles 目录里留下临时文件。
(dolist (dir '("backup" "auto-save"))
  (make-directory (expand-file-name dir user-emacs-directory) t))
(setq make-backup-files t
      backup-directory-alist `(("." . ,(expand-file-name "backup/" user-emacs-directory)))
      auto-save-file-name-transforms
      `((".*" ,(expand-file-name "auto-save/" user-emacs-directory) t)))

;; s- 表示 Super（macOS 上是 Command）；只改变显示，不改文件内容。
(global-set-key (kbd "s--") #'text-scale-decrease)
(global-set-key (kbd "s-+") #'text-scale-increase)

(defun my/toggle-line-wrap ()
  "切换当前 buffer 的长行折行显示。"
  (interactive)
  (setq-local truncate-lines (not truncate-lines))
  (recenter)
  (message "长行自动折行: %s" (if truncate-lines "关闭" "开启")))

(global-set-key (kbd "s-w") #'my/toggle-line-wrap)

;;; 3. 字体与外观

(require 'seq)

;; 按顺序选择已安装的字体；没有匹配时保留 Emacs 默认字体。
(defvar my/mono-font
  (seq-find (lambda (f) (and (display-graphic-p) (find-font (font-spec :family f))))
            '("JetMap Mono" "JetBrains Mono" "Menlo" "DejaVu Sans Mono")))

(when (display-graphic-p)
  (let ((cjk (seq-find (lambda (f) (find-font (font-spec :family f)))
                       '("PingFang SC" "Noto Sans CJK SC" "AR PL UMing CN"))))
    (set-face-attribute 'default nil :height 230)
    (when my/mono-font
      (set-face-attribute 'default nil :family my/mono-font)
      (set-face-attribute 'fixed-pitch nil :family my/mono-font))
    (when cjk (set-fontset-font t 'han cjk nil 'prepend))))

(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)
(global-hl-line-mode 1)

(use-package ghostel
  :ensure t)

(use-package magit
  :ensure t)

(use-package catppuccin-theme
  :init (setq catppuccin-flavor 'mocha)
  :config
  (load-theme 'catppuccin :no-confirm)
  (catppuccin-set-color 'base "#11111b" 'mocha)
  (catppuccin-reload))

(defun my/apply-ui-faces (&rest _)
  "切换主题后恢复标签栏、状态栏和分隔线的对比度。"
  (dolist (spec '((tab-bar :background "#11111b" :foreground "#7f849c" :box nil)
                  (tab-bar-tab :background "#a6e3a1" :foreground "#11111b" :weight bold)
                  (tab-bar-tab-inactive :background "#202035" :foreground "#7f849c")
                  (mode-line :background "#a6e3a1" :foreground "#11111b" :weight bold)
                  (mode-line-inactive :background "#181825" :foreground "#6c7086")
                  (vertical-border :foreground "#45475a")
                  (window-divider :foreground "#45475a")))
    (apply #'set-face-attribute (car spec) nil (cdr spec))))

(add-hook 'enable-theme-functions #'my/apply-ui-faces)
(my/apply-ui-faces)

;;; 4. Evil 与个人键位

;; Y 切换自动居中；普通模式 U 重做，visual U 仍转大写；jk 仅在插入模式生效。
(defun my/recenter-in-evil-normal-state ()
  (when (and my/center-cursor-mode (evil-normal-state-p)) (recenter)))

(define-minor-mode my/center-cursor-mode
  "在 Evil 普通模式移动时保持光标垂直居中。"
  :global t
  (funcall (if my/center-cursor-mode #'add-hook #'remove-hook)
           'post-command-hook #'my/recenter-in-evil-normal-state))

(use-package evil
  :init (setq evil-want-keybinding nil)
  ;; 使用 Emacs 内置 undo/redo；C-r 和 U 都能重做。
  :custom (evil-undo-system 'undo-redo)
  :config
  (evil-mode 1)
  ;; 只改普通模式的 U，不覆盖 visual 模式的转大写。
  (define-key evil-normal-state-map (kbd "U") #'evil-redo)
  (define-key evil-normal-state-map (kbd "Y") #'my/center-cursor-mode)

  ;; :q / :q! / :wq 关闭 buffer 而不删除窗口；! 丢弃修改。
  (evil-define-command my/evil-kill-buffer (&optional bang)
    "关闭当前 buffer；BANG 非 nil 时丢弃修改。"
    :repeat nil
    (interactive "<!>")
    (when bang
      (set-buffer-modified-p nil)
      (when-let* ((process (get-buffer-process (current-buffer))))
        (set-process-query-on-exit-flag process nil)))
    (kill-current-buffer))

  (evil-define-command my/evil-write-and-kill (file &optional bang)
    "保存到 FILE 后关闭当前 buffer。"
    :repeat nil
    (interactive "<f><!>")
    (evil-write nil nil nil file bang)
    (my/evil-kill-buffer bang))

  (evil-ex-define-cmd "q[uit]" #'my/evil-kill-buffer)
  (evil-ex-define-cmd "wq" #'my/evil-write-and-kill))

(use-package evil-collection
  :after evil
  :config (evil-collection-init))

(use-package evil-escape
  :custom
  (evil-escape-key-sequence "jk")
  (evil-escape-delay 0.3)
  (evil-escape-unordered-key-sequence nil)
  ;; visual 模式下的 j/k 保持移动和选区，不退出。
  (evil-escape-inhibit-functions '((lambda () (not (evil-insert-state-p)))))
  :config (evil-escape-mode 1))

;;; 5. vterm 终端

;; C-u M-x vterm 新建终端；C-S-v 粘贴。终端中不把 jk 当作退出键。
(defun my/vterm-setup ()
  (setq-local evil-escape-inhibit t ring-bell-function #'ignore)
  ;; 排除全局高亮，否则切换窗口后仍可能重新出现。
  (setq-local global-hl-line-mode nil)
  (global-hl-line-unhighlight)
  (display-line-numbers-mode -1)
  (hl-line-mode -1))

(use-package vterm
  :commands (vterm vterm-other-window)
  :init
  (when (eq system-type 'darwin)
    (setq vterm-module-cmake-args "-DCMAKE_OSX_DEPLOYMENT_TARGET=15.0"))
  :hook (vterm-mode . my/vterm-setup)
  :custom
  (vterm-min-window-width 20)
  (vterm-copy-mode-remove-fake-newlines t)
  :config (define-key vterm-mode-map (kbd "C-S-v") #'vterm-yank))

;;; 6. 文件浏览与工具

;; Linux 的 ls 支持 GNU 参数；macOS 优先用 gls，没有则用系统 ls。
(use-package dired
  :ensure nil
  :config
  (let ((gnu-ls (if (eq system-type 'darwin)
                    (executable-find "gls")
                  (executable-find "ls"))))
    (setq dired-use-ls-dired (and gnu-ls t)
          dired-listing-switches (if gnu-ls "-alh --group-directories-first" "-alh"))
    (when gnu-ls (setq insert-directory-program gnu-ls)))
  (setq dired-auto-revert-buffer t))

(use-package autorevert
  :ensure nil
  :custom
  (global-auto-revert-non-file-buffers t)
  (auto-revert-remote-files t)
  (auto-revert-verbose nil)
  :config
  (global-auto-revert-mode 1)
  (add-hook 'dired-mode-hook
            (lambda ()
              (when (file-remote-p default-directory)
                (setq-local auto-revert-use-notify nil))
              (auto-revert-mode 1))))

(use-package restart-emacs :commands restart-emacs)

;;; 7. 编程语言

;; 添加语言包时放在这里；独立功能各用一个 use-package。
(use-package simpc-mode
  :ensure nil
  :init
  (unless (package-installed-p 'simpc-mode)
    (package-vc-install '(simpc-mode :url "https://github.com/rexim/simpc-mode")))
  :mode ("\\.[hc]\\(pp\\)?\\'" . simpc-mode))

;;; init.el ends here
