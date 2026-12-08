# Linux dotfiles

目前使用 Arch Linux + GNOME，預設 shell 是 fish。這裡保存個人設定，之後自行維護，不再透過 ML4W 更新。Hyprland 相關設定先保留，之後再整理。

## 目錄

沿用家目錄結構：`.bashrc`、`.zshrc` 等放在根目錄，應用程式設定放在 `.config/`。目前是一般檔案副本，尚未轉換成 chezmoi 的來源格式，也沒有自動安裝或套用流程。

## 匯入來源

以家目錄當時實際連結的版本為準，重複項目沒有混合兩個版本：

- `~/.mydotfiles/com.ml4w.dotfiles`：bash、zsh、fish、kitty、Neovim、btop、quickshell 等。
- `~/dotfiles`：Hyprland、Waybar、Rofi、GTK、oh-my-posh、ML4W 腳本與素材等。

共複製 400 個檔案，保留原始內容與執行權限。`.profile` 和 `.zshrc.pre-oh-my-zsh` 原本是失效連結，未匯入。

這次只複製上述來源的現用設定，沒有匯出 GNOME 的 dconf 設定，也沒有改動家目錄或重新指定其連結。修改 repo 內的檔案暫時不會影響正在使用的環境。

`.config/ml4w` 與 `config.dotinst` 是原有腳本、素材和安裝器描述的存檔。部分設定仍會呼叫 ML4W 工具或使用本機路徑；本次沒有執行這些腳本或驗證整套桌面能否在新機器上運作。
