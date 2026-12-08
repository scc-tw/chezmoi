# Dotfiles 架構參考筆記

記錄日期：2026-12-08。

參考 [CollieIsCute/dotfiles 的 `2c687f2` 版本][snapshot]。以下整理實際讀到的設計，以及對本 repo 的建議；尚未進行架構遷移或套用朋友的設定。

## 本 repo 的現況與方向

- Arch Linux，目前使用 GNOME，預設 shell 是 fish；Hyprland 之後再處理。
- 已保存原本使用中的 ML4W／dotfiles 設定，不再透過 ML4W 安裝或更新。
- 家目錄的 34 個設定入口以 symlink 指向本 repo，這裡是這批設定的 SSOT。
- 目前沿用 `.config/` 等一般檔案結構，尚未採用 chezmoi 的來源格式與套用流程。
- 維護原則是簡單、容易理解、可以還原。現有設定與連結細節見 [README](../README.md)。

## 朋友的架構怎麼分工

整體設計把「設定內容、共用資料、平台差異、安裝動作」分開，適合跨機器重建環境。

| 位置 | 責任 |
| --- | --- |
| [`.chezmoiroot`][root] | 內容是 `home`，指定設定來源根目錄；README、CI 和維護工具放在外層。 |
| [`home/dot_config/`][config] | 按應用程式分類，對應家目錄的 `.config/`；普通檔案與模板並存。 |
| `home/dot_local/` | 個人工具與其他需要管理的 `.local/` 內容。 |
| [`home/.chezmoidata/packages.yaml`][packages] | 集中描述要安裝的套件，分作業系統及 CLI／桌面用途。 |
| [`home/.chezmoitemplates/`][templates] | 放共用邏輯，例如 WSL 判斷、瀏覽器偏好設定的局部更新。 |
| [`home/.chezmoiscripts/`][scripts] | 安裝套件、設定工具及其他套用前後的動作。 |
| [`home/.chezmoiignore`][ignore] | 按作業系統、發行版、WSL 條件排除不適用的設定。 |
| [`home/.chezmoiexternal.toml`][external] | 宣告從外部取得的模板等資源；部分來源固定版本並核對 checksum。 |
| [`home/.chezmoiremove`][remove] | 明確列出套用時要移除的舊設定。 |
| [`.github/workflows/test-distros.yaml`][ci] | 格式檢查及 Arch、Ubuntu、macOS、Windows／WSL 的部署測試。 |

## SSOT 與套用流程

我們目前直接讓程式讀取 repo 裡的實體設定。朋友主要使用 chezmoi 保存來源，再產生家目錄中的實際檔案，例如：

```text
home/dot_config/fish/config.fish.tmpl
    ↓ 依作業系統展開模板，經 chezmoi 套用
~/.config/fish/config.fish
```

他的 [fish 模板][fish] 共用基本設定，macOS 專屬內容用條件包住，另保留 `~/.config/fish/local.fish` 作為本機擴充入口。

這代表兩種方式都可以讓 repo 成為 SSOT，但日常修改方式不同：目前的 symlink 讓編輯立即反映在同一份檔案；採用來源／產生檔分離後，應維護來源再套用，直接修改產生檔可能被後續套用覆蓋。

chezmoi 用檔名表達行為，例如 `dot_` 對應點開頭名稱、`.tmpl` 表示模板、`executable_` 設定執行權限、`modify_` 更新既有檔案。`private_` 控制檔案權限，本身不代表加密。詳見[來源命名規則][attributes]。

他的套用腳本也有分工：

- `run_once_`：相同內容尚未成功執行過時才執行，常用於初始化；內容改變仍可能再執行。
- `run_onchange_`：首次執行，或同名腳本展開模板後的內容改變時執行。套件清單、fish 插件清單的變更可藉此觸發更新。
- `run_` 未加上述限制時，每次套用都會執行；`before_`／`after_` 區分檔案更新前後。

這些是 chezmoi 的[腳本執行規則][script-rules]，不能只把它們當成一般備份檔。

## 值得借用的做法

1. **資料和動作分開。** 套件清單描述「需要什麼」，安裝腳本處理「怎麼安裝」，變更較容易審查。
2. **有差異才用模板。** 共用設定維護一份，必要的平台差異才加條件；目前只管理 Arch 時，不必預先加入完整跨平台支援。
3. **只接管需要的欄位。** 例如他的 [btop 設定][btop] 只更新配色，保留其他內容；[Brave 共用模板][brave] 只更新指定偏好。適合應用程式會自行寫回的大型設定檔。
4. **共用邏輯集中管理。** WSL 判斷、重複的設定更新邏輯放進共用模板，避免每個檔案各維護一份。
5. **清楚標示來源與產生物。** 例如 [Noctalia widgets 模板][widgets] 依螢幕資訊產生座標；需要調整時修改來源模板。

## 對本 repo 的取捨

以下是後續整理時的建議，尚未實作：

- 優先借用按應用程式分類、集中清單及少量共用模板的方式，維持可理解的規模。
- 把共用 CLI 設定與桌面設定分開；GNOME／Hyprland 應有明確的選擇條件。朋友目前主要按 OS／WSL 分流，Linux 桌面仍偏向 Hyprland＋Noctalia。
- 套件安裝、登入管理器與其他系統修改分開處理。他的 Arch 腳本會調整 pacman、更新系統並設定 greetd；這些不適合跟一般設定整理一起照搬。
- 硬體設定要獨立檢查。他的 [Hyprland 模板][hypr] 包含個人螢幕型號、排列與縮放，不是所有機器都能直接共用。
- 若日後轉成 chezmoi，要一併處理現有 symlink 與日常修改流程；不能只更名目錄，就把原始模板連給應用程式讀取。

這套分工有助於維護與重建環境，但不保證避開上游 breaking changes：仍有追蹤更新的外部依賴，CI 部署成功也不等於實際桌面與硬體都已驗證。以目前需求，先維持 GNOME 和現有 SSOT，等需要時再逐步採用上述設計。

[snapshot]: https://github.com/CollieIsCute/dotfiles/tree/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b
[root]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/.chezmoiroot
[config]: https://github.com/CollieIsCute/dotfiles/tree/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/dot_config
[packages]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/.chezmoidata/packages.yaml
[templates]: https://github.com/CollieIsCute/dotfiles/tree/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/.chezmoitemplates
[scripts]: https://github.com/CollieIsCute/dotfiles/tree/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/.chezmoiscripts
[ignore]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/.chezmoiignore
[external]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/.chezmoiexternal.toml
[remove]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/.chezmoiremove
[ci]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/.github/workflows/test-distros.yaml
[fish]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/dot_config/fish/config.fish.tmpl
[attributes]: https://www.chezmoi.io/reference/source-state-attributes/
[script-rules]: https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/
[btop]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/dot_config/btop/modify_btop.conf
[brave]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/.chezmoitemplates/brave_preferences
[widgets]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/dot_config/noctalia/20-widgets.generated.toml.tmpl
[hypr]: https://github.com/CollieIsCute/dotfiles/blob/2c687f2f12bf0d81bc03f74cff91ce21ccefe41b/home/dot_config/hypr/hyprland.lua.tmpl
