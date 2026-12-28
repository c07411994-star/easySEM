# pathweave — jamovi 的路徑分析與結構方程模型

[English](README.md)

**pathweave** 是 jamovi 模組，用拖拉方式設定路徑分析、驗證性因素分析與結構方程模型，由 R 套件 `lavaan` 估計。中介、調節與調節中介都不需要寫語法。

- 更新紀錄：[docs/CHANGELOG.zh-TW.md](docs/CHANGELOG.zh-TW.md)
- 數值驗證：[docs/VALIDATION.md](docs/VALIDATION.md)

---

## 控制變項

> **先檢查變項類型**：年齡、照顧量、量表分數等數量請在 jamovi 設為 **Continuous**，性別、部門等類別設為 **Nominal**。jamovi 會把不同值少於 50 個的整數欄位自動設為 Nominal；其中 10 個值以內的控制變項會被拆成虛擬變項，結果可能因此改變。發生時，結果最上方會出現提醒。

只要將人口統計或背景變項（如 `Age`、`Edu`、中文類別如 `教育程度`）拖入左側 **`Control Variables (Covariates)`** 欄位，其餘**全部自動完成**：
- **自動控制路徑**：一鍵將控制變項加入所有內生變項（中介與依變項 `All Endogenous`，預設），或切換為僅控制最終依變項（`Final Outcomes Only`）。
- **類別變項自動虛擬編碼（Dummy Coding）**：支援 2–10 類之文字／類別變項（含中文名稱與類別），自動以首類為參照組建立 0/1 虛擬變項，並於報表、殘差表、MI 表與路徑圖中顯示易讀標籤（例如 `Edu (Master vs Bachelor)`）。
- **自動與外生潛在因素共變**：預設開啟 `Allow Controls to Covary with Exogenous Latents`（保留 `lavaan` 的 `fixed.x = TRUE` 特性，不強制常態假設；WLSMV 次序模式會自動省略），且若控制變項與焦點預測／中介／調節變項重複會自動防護跳過並提示。
- **乾淨的報表與路徑圖**：
  - 迴歸係數表提供 **`Path Type`** 欄位，依 `Focal → Moderation → Control` 順序排列。
  - **路徑圖**預設隱藏控制變項箭頭避免雜亂（頁尾標註 `Controls (hidden): ...`），可隨時勾選 **`Show Control Variable Paths in Diagram`** 一鍵展開。
  - **自動中介追蹤、Hayes IMM 調節中介與 APA 7th 摘要**皆自動將控制變項與核心假設路徑區分開來，摘要會自動補上 *"All structural paths were estimated while controlling for ..."*。

---

## 與其他工具的比較

以下依各模組公開原始碼整理（2026 年 12 月）；各工具持續更新，請以其最新版本為準。

| 功能 | IBM SPSS AMOS | `pathj` | `SEMLj` | `jAMM` / `medmod` | **pathweave** |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 潛在變項 SEM | ✅ | ❌（觀察變項路徑分析） | ✅ | ❌（觀察變項） | ✅ |
| 間接效果 | ✅ | ✅ 自動 | ✅ 自動 | ✅ 自動 | ✅ 自動，附 Zhao et al. 分類 |
| 調節中介 | 自訂估計式 | 可加交互項，無 IMM | 可用語法 | ✅ `jAMM` 條件中介與簡單效果（`medmod` 無） | ✅ `X, Y, W` 設定，附 IMM 與條件間接效果 |
| 潛在交互作用（自動建立配對乘積指標） | 手動建立 | ❌ | 未見專用設定 | ❌ | ✅ |
| 控制變項專用欄位 | 手動拉箭頭 | 逐條設定 | 逐條設定 | 作為共變量 | ✅ |
| Mahalanobis `d²`（含 `p1` / `p2`） | ✅ | ❌ | ❌ | ❌ | ✅ |
| APA 結果草稿 | ❌ | ❌ | ❌ | ❌ | ✅（仍需人工核對） |
| 多層次／叢集、ESEM、形成性指標 | 有限或無 | ❌ | ✅ | ❌ | ❌ |

**何時改用其他模組**：需要多層次或叢集資料、ESEM、形成性指標時用 `SEMLj`；只有觀察變項時，單純的中介或調節用 `medmod`、調節中介用 `jAMM` 已足夠。

---

## 安裝方式

### 方式 A：直接下載打包好的 `.jmo` 側載
1. 前往 [**GitHub Releases 最新版本下載頁**](https://github.com/c07411994-star/pathweave/releases/latest)。
2. 打開 jamovi → 右上角 `⋮` → `About` 查看版號，並下載對應的 `.jmo` 檔（**不用解壓縮**）：
   - **Windows 64-bit**：`pathweave-win-x64-jamovi2.7.jmo`（jamovi 2.7.x）或 `pathweave-win-x64-jamovi28.jmo`（jamovi 28.x）
   - **macOS Apple Silicon**：若 Release 頁面列有對應版本的 `macos-arm64` 檔即可直接使用；沒有的話請改用下方的方式 B。
3. 打開 **jamovi** → 右上角 **`+`（模組 Modules）** → **管理已安裝（Manage installed）** → **側載的模組（Sideload）** 分頁 → 按中央的**上傳圖示** → 選擇 `.jmo` 檔。

> 請勿直接雙擊 `.jmo`、把它拖進 jamovi 視窗，或用「檔案 → 開啟」。這樣 jamovi 會把它當成資料檔，並顯示「無法辨識的檔案格式（Unrecognised file format）」。

### 方式 B：從 R / RStudio 一行自動下載安裝（macOS 使用者請用此方式；需先安裝 R 與 jamovi）
```r
options(timeout = 600)
zip_file <- tempfile(fileext = ".zip")
download.file("https://github.com/c07411994-star/pathweave/archive/refs/heads/main.zip", zip_file)
out_dir <- file.path(tempdir(), "pathweave_latest")
unlink(out_dir, recursive = TRUE)
unzip(zip_file, exdir = out_dir)
bm <- list.files(out_dir, pattern = "^build_module\\.R$", recursive = TRUE, full.names = TRUE)[1]
setwd(dirname(bm))
source("build_module.R")
```

---

## 內建範例資料集（`data/amos_demo.csv`）

300 筆模擬組織調查資料（18 欄），可直接測試 **4 個潛在因素、一步驟中介、控制變項、調節、調節中介與離群值**：
- 分組 / 類別調節變項：`Group`（`Branch_A` 150 筆 / `Branch_B` 150 筆）
- 示範控制變項（Covariates）：
  - `Age`（連續變項，23–58 歲）
  - `Edu`（3 類類別變項：`Bachelor` / `Master` / `PhD`）
- 4 個潛在因素：
  - `Support`（主管支持）：`s1` ~ `s4`
  - `Engagement`（工作投入）：`e1` ~ `e4`
  - `Performance`（工作績效）：`p1` ~ `p4`
  - `Autonomy`（工作自主性，調節變項）：`w1` ~ `w3`
- 內建結構關係：
  - 中介效果：`Support → Engagement → Performance`
  - 直接調節：`Autonomy` 正向調節 `Support → Performance`
  - 第一階段調節中介：`Support → Engagement → Performance`（`Support → Engagement` 受 `Autonomy` 調節）
  - 2 筆離群值：第 43 列、第 218 列（可用於測試 Mahalanobis `d²` 偵測）

---

## 快速操作範例

1. 開啟 `data/amos_demo.csv`。
2. 在 **Latent Variables** 建立 `Support`、`Engagement`、`Performance`、`Autonomy`，拖入對應題項（`s1–s4`、`e1–e4`、`p1–p4`、`w1–w3`）。題項請依此順序放入，因為每個因素的第一題決定量尺；順序不同時，交互作用的 B 會隨量尺改變；若做純觀察變項路徑分析，則直接將欄位拖進 **Observed Variables**。
3. 展開 **3. Quick Mediation Shortcut (Optional)**，按 **`+ Add Mediation`**，在 3 欄表格拖入 `Support` ｜ `Engagement` ｜ `Performance`（可勾選 **`Use Bootstrap CIs (Multi-Core)`**）。
4. 把 `Age` 與 `Edu` 拖進 **`Control Variables`** — 系統立刻自動控制 `Engagement` 與 `Performance`（含 `Edu` 自動虛擬編碼及與 `Support` 的共變關係）。
5. 展開 **2. One-Step Moderation (`X → Y by W`)**，按 **`+ Add Moderation`**，在 3 欄表格拖入 `Support` ｜ `Engagement` ｜ `Autonomy`。
6. 右側立即輸出：中介效果表（Specific / Total Indirect、`% Mediated`、Zhao et al. 2010 分類）、標示 **`Path Type`**（`Focal` / `Moderation` / `Control`）的迴歸表、三角形排版的路徑圖、Hayes IMM 調節中介與信效度；交互作用顯著時另附 Simple Slopes 表與交互作用圖。APA 7th 草稿等細節可在第 7 區勾選。

---

## 執行自動化測試

GitHub Actions CI（[`.github/workflows/r-check.yml`](.github/workflows/r-check.yml)）會於每次 push 自動執行 YAML 語法檢查、靜態一致性檢查、Node.js 前端 `jus: '3.0'` 事件測試、`NAMESPACE` 匯出驗證與完整 `lavaan` + `jmvcore` 整合測試：

```r
source("tests/test_pathweave.R")
```

---

## 作者

林敬馥（Jing-Fu Lin）
