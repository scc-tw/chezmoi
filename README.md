# Linux dotfiles

目前使用 Arch Linux + Hyprland 0.57.2，預設 shell 是 fish，GNOME 仍保留。這裡保存個人設定，之後自行維護，不再透過 ML4W 更新。已完成現有版本的設定移植，並確認能登入 Hyprland 與使用新酷音輸入繁體中文。

## 參考筆記

- [Dotfiles 架構參考筆記](docs/architecture-notes.md)：朋友 repo 的分工、chezmoi 與目前 symlink 的差異，以及適合借用的設計。
- [Hyprland 與 Waybar 維護筆記](docs/hyprland.md)：0.57.2 相容性修正、現用檔案、快捷鍵與 Waybar 維護方式。

## 目錄

沿用家目錄結構：`.bashrc`、`.zshrc` 等放在根目錄，應用程式設定放在 `.config/`。repo 內保存實體檔案，家目錄的設定入口透過符號連結指向這裡，這個 repo 是這批設定的唯一維護來源（SSOT）。目前使用一般檔案結構，尚未轉換成 chezmoi 的來源格式，也沒有自動安裝流程。

例如 `~/.bashrc` 指向 `~/git/chezmoi/.bashrc`，`~/.config/fish` 指向 `~/git/chezmoi/.config/fish`。編輯任一入口都會修改 repo 內同一份檔案；程式是否需要重載設定，依各程式的行為而定。

## 終端

使用 kitty 與 Catppuccin Latte 淺色主題，背景不透明。設定與配色保存在：

- [kitty.conf](.config/kitty/kitty.conf)：載入 Latte，背景透明度設為 `1.0`。
- [catppuccin-latte.conf](.config/kitty/themes/catppuccin-latte.conf)：官方配色的本機副本。
- [xdg-terminals.list](.config/xdg-terminals.list)：內容為 `kitty.desktop`，家目錄的 `~/.config/xdg-terminals.list` 連到這份檔案。

GNOME 的預設終端啟動命令是 `xdg-terminal-exec`，需要安裝同名套件；在 Arch 可執行 `sudo pacman -S --needed kitty xdg-terminal-exec`。設定好後，`xdg-terminal-exec --print-id` 應輸出 `kitty.desktop`。Nautilus 的 open-any-terminal 設定使用 kitty，GNOME Dock 的 Console 圖示也已換成 kitty。

GNOME 的這些整合設定存於 dconf，沒有隨上述檔案連結自動部署。這次修改前的本機設定備份位於 `~/.local/state/dotfiles-backups/20261208T004729Z-kitty/terminal.json`。

配色來源固定為 [catppuccin/kitty 的 `177d447` 版本](https://github.com/catppuccin/kitty/blob/177d447f0c3626959ef001b4605f5d844541fd63/themes/latte.conf)，附有 [MIT 授權](.config/kitty/themes/LICENSE.catppuccin)。重新開啟 kitty 即會載入；既有視窗可用 `Ctrl+Shift+F5` 重載設定。

## 匯入來源

以家目錄當時實際連結的版本為準，重複項目沒有混合兩個版本：

- `~/.mydotfiles/com.ml4w.dotfiles`：bash、zsh、fish、kitty、Neovim、btop、quickshell 等。
- `~/dotfiles`：Hyprland、Waybar、Rofi、GTK、oh-my-posh、ML4W 腳本與素材等。

共複製 400 個檔案，保留原始內容與執行權限。`.profile` 和 `.zshrc.pre-oh-my-zsh` 原本是失效連結，未匯入。

管理範圍是上述來源的現用設定，沒有匯出 GNOME 的 dconf 設定。家目錄的現用連結已改指向本 repo；兩個原本失效的連結仍保持原狀。

`.config/ml4w` 與 `config.dotinst` 保存原有腳本、素材和安裝器描述。新的 Hyprland 入口不再啟動 ML4W 管理程式；仍使用少量本地素材與剪貼簿、截圖、登出選單腳本。舊版設定與工具未全面移植，使用範圍見 Hyprland 維護筆記。

## 連結備份

切換前已確認 400 個檔案的內容與權限一致。舊來源目錄仍保留，之後只維護本 repo。

本機原始連結位置記錄於 `~/.local/state/dotfiles-backups/20261208T003322Z-38359f18/links.json`，每筆包含家目錄入口、原目標及新目標，供需要時還原。這份本機備份不在 repo 內。
