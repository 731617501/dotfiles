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
  (load-theme 'catppuccin :no-confirm))
  (catppuccin-set-color 'base "#11111b" 'mocha)
  (catppuccin-reload)

;; dired 设置
(setq dired-listing-switches "-alh")

;;; ---------- 3. Evil (vim 键位) ----------

;; 让 evil-collection 使用自己的键位体系（不加这句会键位冲突）
(setq evil-want-keybinding nil)

;; evil 本体：首次运行自动从 MELPA 安装
(unless (package-installed-p 'evil)
  (package-refresh-contents)
  (package-install 'evil))
(require 'evil)
(evil-mode 1)                  ; 全局开启 vim 键位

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
            ;; 终端里 jk 是普通按键，不禁用会被 evil-escape 吞掉
            (setq-local evil-escape-inhibit t)
            ;; 行号和高亮会干扰终端自己的渲染，在 vterm 里关掉
            (display-line-numbers-mode -1)
            (hl-line-mode -1)))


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
   '(catppuccin-theme vterm restart-emacs evil-escape evil-collection)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
