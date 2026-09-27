;;; -*- lexical-binding: t; -*-

;;; ---------- 7. 字号快捷键 ----------

;; Super-minus / Super-plus 调整当前 buffer 的显示字号。
;; s- 在 Emacs kbd 语法中写成 s--。
(global-set-key (kbd "s--")
               (lambda ()
                 (interactive)
                 (text-scale-decrease 1)))
(global-set-key (kbd "s-+")
               (lambda ()
                 (interactive)
                 (text-scale-increase 1)))


;;; ---------- 8. 自动换行显示开关 ----------

;; s-w 在当前 buffer 中切换长行的自动折行显示。
;; 只改变显示方式，不会向文件中插入换行符。
(defun my/toggle-line-wrap ()
  "切换当前 buffer 的长行自动折行显示。"
  (interactive)
  (setq-local truncate-lines (not truncate-lines))
  (recenter)
  (message "长行自动折行: %s" (if truncate-lines "关闭" "开启")))

(global-set-key (kbd "s-w") #'my/toggle-line-wrap)


;; ============================================================
;;  wj 的 Emacs 配置文件 (init.el)
;;  Emacs 29.3 + Evil (vim 键位) + vterm
;;
;;  最近整理: 2026-09-08
;;  模块一览:
;;    1. 外观: 字体 / 主题 / 相对行号 / 当前行高亮 / 隐藏工具栏
;;    2. 包管理: MELPA
;;    3. Evil: vim 键位 + evil-collection + jk 退出插入模式
;;    4. vterm: 终端增强（窄窗换行 / C-S-v 粘贴 / 禁用 jk 干扰）
;;    5. 光标居中滚动模式（normal 模式按 Y 切换）
;;    6. 小工具: restart-emacs 一键重启
;; ============================================================


;;; ---------- 1. 外观设置 ----------

;; 默认等宽字体（你机器上装的自定义字体 JetMap Mono）
(set-frame-font "JetMap Mono-13" nil t)

;; 中文字体兜底：系统里只有 AR PL UMing/UKai，用 UMing 渲染汉字
(set-fontset-font t 'han "AR PL UMing CN" nil 'prepend)

;; Catppuccin 主题在下方“包管理”部分加载。

;; 隐藏图形界面的工具栏（图标按钮那一排）
;; 注: 菜单栏用 M-x menu-bar-mode、滚动条用 M-x scroll-bar-mode 单独控制
(tool-bar-mode -1)

;; 相对行号: 当前行上下按"距离几行"显示（vim 的 relativenumber 习惯）
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

;; 高亮当前行（背景色变化，方便定位光标）
(global-hl-line-mode 1)

;; 取消保存时备份文件
(setq make-backup-files nil)

;;; ---------- 2. 包管理 (MELPA) ----------

(require 'package)
;; MELPA 是社区包源，evil / vterm / evil-collection 都在这里
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(package-initialize)

;; Catppuccin 深色主题；缺少时由 package.el 从 MELPA 自动安装。
(use-package catppuccin-theme
  :ensure t
  :init
  (setq catppuccin-flavor 'mocha)
  :config
  ;; 防止重新执行 init.el 时与已经启用的主题叠加。
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme 'catppuccin :no-confirm)

  ;; 可选：在 Mocha 的基础上进一步压暗编辑区背景。
  ;; 取消下一行注释后，再重新加载配置即可生效。
  (catppuccin-set-color 'base "#11111b" 'mocha)
  (catppuccin-reload))


;;; ---------- 1.1 高对比界面元素 ----------

;; Catppuccin 默认的当前/非当前 tab 和 mode-line 色差较小，
;; 在深色终端中尤其难以判断焦点。这里单独提高这些区域的对比度。
(defun my/high-contrast-ui-faces (&rest _)
  "增强 tab、mode-line 和窗口分隔线的对比度。"

  ;; 顶部 tab 栏的基础背景。
  (set-face-attribute
   'tab-bar nil
   :background "#11111b"
   :foreground "#7f849c"
   :box nil)

  ;; 当前 tab：使用醒目的 Catppuccin Green。
  (set-face-attribute
   'tab-bar-tab nil
   :background "#a6e3a1"
   :foreground "#11111b"
   :weight 'bold
   :box '(:line-width (2 . 2) :color "#a6e3a1"))

  ;; 非当前 tab：维持暗色，避免与当前 tab 争夺注意力。
  (set-face-attribute
   'tab-bar-tab-inactive nil
   :background "#202035"
   :foreground "#7f849c"
   :weight 'normal
   :box '(:line-width (2 . 2) :color "#181825"))

  ;; 当前窗口的状态栏：提高亮度并增加绿色边缘。
  (set-face-attribute
   'mode-line nil
   ;;:background "#45475a"
   ;;:foreground "#cdd6f4"
   :background "#a6e3a1"
   :foreground "#11111b"
   :weight 'bold
   :box '(:line-width 1 :color "#151525"))

  ;; 非当前窗口的状态栏：主动压暗，突出当前窗口。
  (set-face-attribute
   'mode-line-inactive nil
   :background "#181825"
   :foreground "#6c7086"
   :weight 'normal
   :box '(:line-width 1 :color "#313244"))

  ;; 提高左右窗口分隔线的可见度。
  (set-face-attribute 'vertical-border nil
                      :foreground "#45475a")
  (set-face-attribute 'window-divider nil
                      :foreground "#45475a"))

;; 以后切换或重新加载主题时，自动恢复上面的高对比设置。
(add-hook 'enable-theme-functions #'my/high-contrast-ui-faces)

;; 当前主题已经在上方加载，因此这里立即应用一次。
(my/high-contrast-ui-faces)

;; Markdown配置
(use-package markdown-mode
    :ensure t
    :mode ("\\.md\\'" . markdown-mode)
    :custom
    (markdown-header-scaling t))

;; 修改dired排序方式
(setq dired-listing-switches "-alh --group-directories-first")
;; 再次进入已有 Dired Buffer 时强制重新读取目录
(setq dired-auto-revert-buffer t)

;; 目录增加、删除、重命名文件时自动刷新 Dired
(setq global-auto-revert-non-file-buffers t)
(setq auto-revert-verbose nil)
(global-auto-revert-mode 1)
;;; ---------- 3. Evil (vim 键位) ----------

;; 让 evil-collection 使用自己的键位体系（不加这句会键位冲突）
(setq evil-want-keybinding nil)

;; evil 本体：首次运行自动从 MELPA 安装
(unless (package-installed-p 'evil)
  (package-refresh-contents)
  (package-install 'evil))
(require 'evil)
(evil-mode 1)                  ; 全局开启 vim 键位

;; :q 只关闭当前 buffer，保留窗口并显示之前的 buffer。
;; :q! 强制丢弃修改；:wq 保存当前 buffer 后再关闭它。
(evil-define-command my/evil-kill-current-buffer (&optional bang)
  "关闭当前 buffer，但不删除当前窗口。"
  :repeat nil
  (interactive "<!>")
  (when bang
    (set-buffer-modified-p nil)
    (dolist (process (process-list))
      (when (eq (process-buffer process) (current-buffer))
        (set-process-query-on-exit-flag process nil))))
  (kill-current-buffer))

(evil-define-command my/evil-write-and-kill-buffer (file &optional bang)
  "保存当前 buffer，然后关闭它但保留窗口。"
  :repeat nil
  (interactive "<f><!>")
  (evil-write nil nil nil file bang)
  (my/evil-kill-current-buffer bang))

(evil-ex-define-cmd "q[uit]" #'my/evil-kill-current-buffer)
(evil-ex-define-cmd "wq" #'my/evil-write-and-kill-buffer)

;; evil-collection: 给 dired / vterm / help 等模式也配上 vim 键位
(unless (package-installed-p 'evil-collection)
  (package-refresh-contents)
  (package-install 'evil-collection))
(evil-collection-init)

;; jk 退出插入模式（代替 ESC，evil-escape 提供）
;; 注意: vterm 里已禁用，见下方 vterm 段落
(setq evil-escape-unordered-keys nil)
(use-package evil-escape
  :ensure t
  :config
  (evil-escape-mode 1)
  (setq-default evil-escape-key-sequence "jk")
  (setq-default evil-escape-delay 0.3))   ; j 和 k 间隔超过 0.3 秒就不算退出


;;; ---------- 4. vterm 终端增强 ----------

(use-package vterm
  :ensure t
  :config
  ;; 允许窗口窄于 80 列时仍正常换行，而不是截断
  (setq vterm-min-window-width 20)
  ;; copy 模式下去掉假换行，长行自动换行、复制也干净
  (setq vterm-copy-mode-remove-fake-newlines t)
  ;; C-S-v 粘贴（默认会被 vterm 原样发给终端程序，这里改成粘贴命令）
  (define-key vterm-mode-map (kbd "C-S-v") #'vterm-yank))

;; 进入 vterm 时的 buffer 级设置
(add-hook 'vterm-mode-hook
            (lambda ()
              ;; vterm 中禁用 evil-escape 的 jk 检测
              (setq-local evil-escape-inhibit t)

              ;; 真正排除全局当前行高亮
              (setq-local global-hl-line-mode nil)
              (global-hl-line-unhighlight)
              (hl-line-mode -1)

              ;; 关闭行号
              ;;(display-line-numbers-mode -1)

              ;; 屏蔽补全失败等操作产生的 BEL 闪屏
              (setq-local ring-bell-function #'ignore)))

;;; ---------- 5. 光标居中滚动模式 ----------

;; 开启后: 在 normal 模式下每次移动光标，都会自动把光标所在行
;; 滚到屏幕正中央——效果相当于 vim 里每次按 j/k 后自动补一个 zz
;;
;; 用法: normal 模式下按大写 Y 切换开关（会覆盖 evil 默认的
;;       "Y = 复制整行"，需要复制整行时仍可用 yy）

(defvar my/center-cursor-mode nil
  "非 nil 表示光标居中模式开启。")

(defun my/center-cursor--recenter-maybe ()
  "居中模式的内部钩子：normal 状态下把当前行滚到屏幕中央。"
  (when (and my/center-cursor-mode
             (bound-and-true-p evil-mode)
             (evil-normal-state-p))
    (recenter)))

(defun my/center-cursor-toggle ()
  "切换光标居中模式：开启后移动光标时当前行始终位于窗口中央。"
  (interactive)
  (setq my/center-cursor-mode (not my/center-cursor-mode))
  (if my/center-cursor-mode		;
      (progn
        (add-hook 'post-command-hook #'my/center-cursor--recenter-maybe)
        (message "光标居中模式: 开启"))
    (remove-hook 'post-command-hook #'my/center-cursor--recenter-maybe)
    (message "光标居中模式: 关闭")))

;; 把 normal 模式的大写 Y 绑到居中模式开关
;; （若想让 insert 模式移动也居中，把下面的 evil-normal-state-map
;;   换成 evil-insert-state-map 并加上 (evil-insert-state-p) 判断）
(define-key evil-normal-state-map (kbd "Y") #'my/center-cursor-toggle)


;;; ---------- 6. 小工具 ----------

;; M-x restart-emacs 一键重启（改了配置后不用手动退出重开）
(use-package restart-emacs
  :ensure t
  :commands (restart-emacs))


;; ============================================================
;; 以下两个 custom-* 块是 Emacs 的 Customize 功能自动生成的，
;; 手动改容易出问题，一般不要动
;; ============================================================
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(markdown-mode catppuccin-theme vterm restart-emacs evil-escape evil-collection)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
