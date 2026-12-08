# Hyprland 與 Waybar 維護筆記

2026-12-08：以本機 **Hyprland 0.57.2-2、Waybar 0.16.0-3、hyprpaper 0.8.5-5、hypridle 0.1.8-2** 為準整理。初次移植只修改設定並做離線驗證；之後使用者已登入 Hyprland，完成 Waybar、Fcitx 自動啟動與停用底部 Dock 的調整。全程沒有安裝或更新套件，也沒有操作 VM。

## 現用設定與 SSOT

`~/.config/hypr`、`~/.config/waybar`、`~/.config/waypaper` 都連回此 repo。主要入口如下：

| 檔案 | 用途 |
| --- | --- |
| [hyprland.lua](../.config/hypr/hyprland.lua) | 螢幕、輸入、外觀、環境變數、啟動程式 |
| [lua/bindings.lua](../.config/hypr/lua/bindings.lua) | 快捷鍵、工作區、動畫／遊戲模式切換 |
| [lua/rules.lua](../.config/hypr/lua/rules.lua) | 視窗與通知圖層規則 |
| [lua/animations.lua](../.config/hypr/lua/animations.lua) | 原有動畫的 Lua 版本 |
| [hypridle.conf](../.config/hypr/hypridle.conf) | 閒置鎖屏、螢幕電源；不自動 suspend |
| [hyprpaper.conf](../.config/hypr/hyprpaper.conf) | 桌布後端的初始設定；啟動時由 Waypaper 恢復已選桌布 |
| [waybar/config.jsonc](../.config/waybar/config.jsonc) | 固定的 Waybar 模組設定 |
| [waybar/style.css](../.config/waybar/style.css) | 現用模組的樣式與右側功能分組；沿用暖色淺色配色 |
| [dotfiles-waybar.service](../.config/systemd/user/dotfiles-waybar.service) | 單一 Waybar 程序、異常退出後重啟、journal 記錄 |

Waybar unit 以單一檔案連結到 `~/.config/systemd/user/dotfiles-waybar.service`，沒有取代整個 systemd 設定目錄，也沒有 enable。只在 Hyprland 啟動事件中呼叫 launcher；設定 reload 不會重新執行 autostart。離開 graphical session 時，systemd 會停止這個 unit。

換機時除了原有 app 目錄連結，還需建立上述 unit 的 symlink。這個 repo 目前沒有自動部署程式。

## 修正項目

| 舊設定／行為 | 這次處理 |
| --- | --- |
| Hyprlang `hyprland.conf`、`source =`、`bind =` | 0.57.2 使用 Lua。新增 `hyprland.lua` 與三個模組；舊入口在本機驗證會報 `unexpected symbol near '#'` |
| `gestures.workspace_swipe` | 此選項已不存在；新的語法是 `hl.gesture(...)`。原設定先開後關，實際是關閉，所以維持關閉並留啟用範例 |
| `dwindle.pseudotile` | 已不存在，移除。`preserve_split` 仍有效，保留 |
| 舊 `windowrule`／`layerrule` 逗號語法 | 改成 `hl.window_rule`／`hl.layer_rule`；`ignorezero` 的需求由 `ignore_alpha = 0.5` 涵蓋 |
| 舊 `idleinhibit` 與 `class:([window])` | 改成 `idle_inhibit = "fullscreen"` 與 `class = ".*"`；原本的字元集合不是「所有視窗」 |
| 舊 `hyprctl dispatch workspace/dpms/exit`、`keyword` | 現用快捷鍵改用 Lua dispatcher；hypridle 與登出腳本也改成 Lua 表達式 |
| `XF86Lock` | 本機 parser 不接受，改成 `XF86ScreenSaver`；`SUPER+CTRL+L` 仍可鎖屏 |
| 重複設定 `QT_QPA_PLATFORMTHEME` | 保留本機有安裝的 `qt6ct`；移除會覆蓋它的 `qt5ct` |
| hyprpaper `preload`、舊 `wallpaper = monitor,path` | 改成 0.8.5 的 `wallpaper { monitor; path; fit_mode }` 區塊 |
| ML4W `xdg.sh`、設定覆寫與歡迎程式 | 不再 autostart；不再殺掉 portal 或重啟 PipeWire、WirePlumber。使用 Hyprland 內建的 session 整合 |
| hypridle 閒置 30 分鐘 suspend | 移除；保留鎖屏與螢幕關閉，避免中斷 VM 工作 |

`decoration.blur.new_optimizations` 與 `misc.initial_workspace_tracking` 在 **0.57.2** 仍有效，已對照此版本的選項定義，沒有因為舊文章而刪除。

## Fcitx 5 繁體中文輸入

本機已安裝 Fcitx 5、新酷音（`fcitx5-chewing`）及 GTK／Qt 整合套件。`hyprland.lua` 在 `hyprland.start` 啟動 `fcitx5 -d`，下次登入便會自動執行，不需要手動開設定工具。

- `Ctrl+Space` 切換英文／新酷音；保留原有 Shift 切換設定。
- `QT_IM_MODULE=fcitx`、`XMODIFIERS=@im=fcitx` 由 Hyprland 設定並同步到 D-Bus／systemd，覆蓋先前 GNOME 留下的 IBus 值。
- 不設定全域 `GTK_IM_MODULE`，讓原生 GTK Wayland 程式使用 text-input-v3。這是 [Fcitx 官方 Wayland 建議](https://fcitx-im.org/wiki/Using_Fcitx_5_on_Wayland)。
- `~/.config/fcitx5` 已連回 repo 的 [.config/fcitx5](../.config/fcitx5)，保存原有 `config`、`profile` 與新酷音設定。鍵盤布局快取 `conf/cached_layouts` 不進 Git；學習詞庫仍保留在本機資料目錄。

原始設定目錄備份：`~/.local/state/dotfiles-backups/20261208T010952Z-fcitx5/fcitx5`。這次也已替目前的 Hyprland session 啟動 Fcitx，確認 D-Bus 可查到 `chewing` addon，且使用者已確認能輸入繁體中文；沒有更新套件。先前已開啟的程式若仍沿用舊輸入法環境，可重新開啟該程式。

## Waybar 穩定性

舊 launcher 會執行兩次全域終止（`killall`、`pkill`），切換主題的 fallback 只改字串、沒有重建解析結果，而且 bar 啟動與桌布腳本互相依賴。現在直接使用 `config.jsonc`、`style.css`，不讀 ML4W 的主題選擇器。

- `systemctl start` 對同一個 unit 不會開第二個程序。
- 異常退出後等待 2 秒重啟；30 秒內啟動達 5 次會停止重試，避免設定壞掉時無限重啟。
- `SUPER+SHIFT+B` 明確重啟 Waybar，也能解除上述啟動次數限制。
- `SUPER+CTRL+B` 用 Waybar 原生訊號隱藏／顯示，不終止程序。
- 保留工作區、視窗標題、音量、網路、藍牙、電池、硬體資訊、通知、系統匣與時鐘。時鐘改用內建月曆 tooltip；閒置抑制改用內建 `idle_inhibitor`。
- 關閉依賴 ML4W 的更新檢查、設定／歡迎程式、主題選擇器等模組。
- 工作區點擊與滾動交給 Waybar 0.16.0 的 Lua-aware IPC，不再執行舊 `hyprctl dispatch workspace ...`。
- 通知訂閱程序退出時，Waybar 每 5 秒重新嘗試連線。
- Waypaper 不再執行原本的 wallpaper post-command；換桌布不會產生主題、重啟 bar 或重載整份 Hyprland 設定。

在 Hyprland 中可用：

```sh
~/.config/waybar/launch.sh restart
~/.config/waybar/launch.sh reload
~/.config/waybar/launch.sh toggle
```

讀取狀態與錯誤不會重啟服務：

```sh
systemctl --user status dotfiles-waybar.service
journalctl --user -u dotfiles-waybar.service -b -n 80 --no-pager
```

## 保留與停用的舊功能

主要快捷鍵保留：`SUPER+Enter` 開 kitty、`SUPER+B` 開 Brave、`SUPER+E` 開 Nautilus、`SUPER+CTRL+Enter` 開 Rofi，原有工作區、視窗移動、截圖、剪貼簿與媒體按鍵均已移植。Waybar 的瀏覽器按鈕同樣開啟 Brave。`SUPER+CTRL+K` 從執行中的 Hyprland 查詢真正的快捷鍵清單。

應用程式啟動器是 **Rofi**：點 Waybar 左上角的 **Apps**，或按 `SUPER+CTRL+Enter` 開啟。底部的 **nwg-dock-hyprland（Dock）** 已從 `hyprland.start` 移除，不再隨登入啟動；其套件與舊設定仍保留。

舊 `hyprland.conf`、`conf/` 與 Waybar `themes/`、`modules.json` 仍保存供參考；新的 Hyprland 不會載入舊設定樹。Waybar 的 `style.css` 只匯入現有 `colors.css` 配色，不再匯入舊主題 CSS；舊各主題的 config 也不在現用路徑。之後請修改上表的檔案。

依賴 ML4W app 的設定／emoji/sidebar 快捷鍵、舊 Waybar 主題切換、桌布自動輪播及舊 hyprshade 切換暫未掛回。原有本地截圖、剪貼簿與登出選單腳本仍會使用，但不需要重新安裝 ML4W。不要手動執行存檔中的安裝器、`xdg.sh` 或舊設定生成工具。

已安裝的 Waypaper 2.9 會容忍 hyprpaper 移除 preload/unload，日常選圖仍走 wallpaper IPC；但它的 **Restart Hyprpaper** 按鈕仍使用舊的 Hyprland exec dispatcher，這次未修改套件程式碼。需要恢復桌布時可從 Hyprland 終端執行 `waypaper --restore`。

## Waybar 右側整理（已套用）

- [x] 加入內建 `power-profiles-daemon` 模組，常駐顯示圖示與完整模式名稱；左鍵循環切換，右鍵反向切換。啟動／重載 Waybar 只讀取現有模式，不會強制設定 performance。
- [x] 完成右側功能分組與硬體抽屜；系統匣常駐，方便查看 Fcitx 中英文狀態。

左側 Apps、工作區、瀏覽器與檔案管理器，以及中央視窗標題維持原有排列。右側由左至右如下：

| 區域 | 顯示與操作 |
| --- | --- |
| 連線與音量 | Wi-Fi SSID → 藍牙圖示 → 音量；訊號強度放進 tooltip。Wi-Fi 圖示後保留 4 個空白，音量圖示後也保留 4 個空白。點擊分別開啟網路、藍牙與音量設定，音量可用滾輪調整 |
| 電池 | 有電池時顯示；目前桌機自動隱藏 |
| 效能與硬體 | 模式名稱常駐；點晶片圖示展開／收起 CPU、RAM、Disk，展開時按鈕加深。硬體數值點擊開啟 htop。模式按鈕與抽屜分屬不同模組，互不觸發 |
| 防閒置 | 咖啡杯常駐；點擊切換，啟用時加深底色，暫時阻止閒置鎖屏 |
| 系統匣 | 不折疊、不過濾 Fcitx；使用較深底色，讓 Fcitx 提供的淺色圖示清楚可見 |
| 通知、電源、時鐘 | 通知左鍵開面板、右鍵切換勿擾；電源左鍵開選單、右鍵鎖屏；時鐘固定最右側 |

不再顯示 `hyprland/language`：它代表鍵盤布局，不是 Fcitx 的中英文狀態。硬體資訊使用 Waybar 0.16.0 原生 `click-to-reveal` 抽屜，效能模式使用 D-Bus 原生模組；沒有新增常駐腳本或套件。字型使用本機的 Fira Sans Semibold 與 JetBrainsMono Nerd Font，避免舊 Font Awesome 字型名稱造成圖示誤用其他字型。

收納參考：[Omarchy 的 tray 抽屜](https://github.com/omacom/omarchy/blob/master/config/waybar/config.jsonc)、[JaKooLit 的功能分組與抽屜](https://github.com/JaKooLit/Hyprland-Dots/blob/main/config/waybar/ModulesGroups)、[00Darxk 的常駐功能分組](https://github.com/00Darxk/dotfiles/blob/main/waybar/config.jsonc)。只借用配置方式，以現有 Waybar 0.16.0 內建功能和簡單維護為優先。

## 桌布

目前使用使用者放入 repo 的 [`.config/hypr/wallpapers/polly-bite.png`](../.config/hypr/wallpapers/polly-bite.png)，取代原本的 `cat.png`。`~/.config/hypr` 的現有 symlink 讓桌面直接使用 repo 裡的圖片。

`hyprpaper.conf` 的初始桌布與 Waypaper 的 `config.ini` 都指向 `~/.config/hypr/wallpapers/polly-bite.png`；下次登入時 `waypaper --restore` 會恢復這張圖。Waypaper 的選圖目錄也改為 `~/.config/hypr/wallpapers`，新增桌布可放在同一目錄。使用 cover 填滿螢幕，維持圖片比例；換桌布不會自動更改 Waybar 配色。

鎖屏的 [hyprlock.conf](../.config/hypr/hyprlock.conf) 也以 `$wallpaper` 指向同一張 Polly 圖片，供中央圖片與全螢幕背景共用。背景使用 Hyprlock 內建 `blur_passes = 3` 保留模糊效果，不再依賴 ML4W 的 `blurred_wallpaper.png`／`square_wallpaper.png` 快取；下次啟動鎖屏就會讀取新設定。

## 驗證與限制

- 本機 `Hyprland --verify-config` 自動找到透過 symlink 部署的 `hyprland.lua`，結果為 `config ok`；指定 repo 入口驗證也通過。
- Waybar JSON 使用 0.16.0 官方 `JsonParser` 與本機 jsoncpp 解析，並檢查所有列出的模組／群組都有定義。
- GTK 3 CSS parser 載入現用 stylesheet 與 import，沒有解析錯誤。
- `systemd-analyze --user verify` 驗證 unit；`bash -n` 驗證修改的腳本。
- launcher 以假的 systemctl 與臨時 socket 驗證 GNOME 防誤啟動、start/reload/restart/toggle/stop；沒有操作真正的服務。

以上是初次整理時的離線驗證。`--verify-config` 在隔離環境會額外印出無法建立 IPC socket 的訊息，但設定結果與 exit code 均成功，驗證命令沒有開啟 compositor。後續使用者已成功登入 Hyprland，並確認新酷音可輸入繁體中文；其他硬體與應用程式整合仍需日常使用驗證，不能保證 Waybar 永遠不會崩潰。

右側整理後已重新通過 JSON／GTK CSS 解析與圖示字型覆蓋檢查，並在目前桌面實測硬體抽屜點擊展開、再次點擊收起。Waybar 經 service reload 套用，主程序 PID 不變、`NRestarts=0`；效能模式仍為原先的 performance，沒有為了測試循環切換模式。桌布已透過 hyprpaper IPC 套用並查看實際畫面；原圖複製內容與兩個持久設定的 symlink 目標也已核對。

固定版本依據：

- [Hyprland 0.57.2 Lua 範例](https://github.com/hyprwm/Hyprland/blob/v0.57.2/example/hyprland.lua)
- [Hyprland 0.57.2 選項定義](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/config/values/ConfigValues.cpp)
- [Hyprland 0.57.2 Lua dispatchers](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/config/lua/bindings/LuaBindingsDispatchers.cpp)
- [Waybar 0.16.0 Hyprland IPC](https://github.com/Alexays/Waybar/blob/0.16.0/src/modules/hyprland/backend.cpp)
- [hyprpaper 0.8.5 parser](https://github.com/hyprwm/hyprpaper/blob/v0.8.5/src/config/ConfigManager.cpp)
