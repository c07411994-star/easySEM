# pathweave：jamovi 的路徑分析與結構方程模型

[English](README.md)

**pathweave** 是 [jamovi](https://www.jamovi.org) 模組，用拖拉變項的方式做路徑分析、驗證性因素分析（CFA）和結構方程模型（SEM），由 R 套件 [lavaan](https://lavaan.ugent.be) 估計。中介、調節和調節式中介都不需要寫語法。

[更新紀錄](docs/CHANGELOG.zh-TW.md)｜[數值驗證（英文）](docs/VALIDATION.md)

## 功能

- **路徑分析、CFA、SEM**：可用潛在變項和觀察變項，也支援二階因素。
- **中介**：依你設定的路徑自動找出間接效果（簡單、平行、序列），可用 bootstrap 信賴區間。
- **調節**：放入 X、Y、W 即可。觀察變項會先平均數中心化，潛在變項使用雙重平均數中心化的乘積指標。簡單斜率表和圖預設只顯示顯著的交互作用，也可以全部顯示。
- **調節式中介**：提供調節式中介指標（IMM）；若 W 同時調節前後兩段路徑，則改列條件間接效果。
- **控制變項**：放進同一個欄位即可，類別變項會自動做虛擬編碼。
- **測量品質**：Cronbach's α、CR、AVE、Fornell-Larcker、HTMT。
- **多群組恆等性**：包含次序和二元題項。
- **診斷**：Mardia 檢定、Mahalanobis 距離、殘差、修正指標。
- **路徑圖**，以及可選的 APA 格式結果草稿（使用前請核對）。

預設只顯示通常需要報告的結果，其他表格可在 **7. Output, Psychometrics & Diagnostics** 開啟。

## 先檢查變項類型

年齡、照顧量、量表分數等數量請在 jamovi 設為 **Continuous**，性別、部門等類別設為 **Nominal**。

jamovi 會把不同值少於 50 個的整數欄位自動設為 Nominal。其中 10 個值以內的控制變項會被拆成虛擬變項，結果可能因此改變。發生時，結果最上方會出現提醒。

## 用範例資料試跑

在 jamovi 開啟 **≡ → Open → Data Library → pathweave → Organizational Survey (simulated)**，內含 300 筆模擬資料。

1. **Latent Variables**：建立 `Support`（s1–s4）、`Engagement`（e1–e4）、`Performance`（p1–p4）、`Autonomy`（w1–w3）。題項請依此順序放入，因為每個因素的第一題決定量尺。
2. **Control Variables**：放入 `Age` 和 `Edu`。
3. **1. Structural Paths**：把 `Support` 拖進 `Engagement` 框，再把 `Support` 和 `Engagement` 拖進 `Performance` 框。
4. **2. One-Step Moderation**：按 **+ Add Moderation**，設定 X = `Support`、Y = `Engagement`、W = `Autonomy`。

預期結果（ML，預設設定）：

| 結果 | 數值 |
| :--- | :--- |
| 模型適配 | χ²(169) = 325、CFI = .943、TLI = .929、RMSEA = .055、SRMR = .052 |
| Support × Autonomy → Engagement | B = 0.264，p < .001 |
| Support → Engagement → Performance | B = 0.324，95% CI [0.212, 0.436] |
| 調節式中介指標 | 0.140，95% CI [0.069, 0.211] |

題項順序不同時，交互作用的 B 會隨量尺改變，例如 `w3` 放第一個時 B = 0.421；適配度和標準化係數也會有小幅差異。

要用 bootstrap 信賴區間，請在第 1 區勾選 **Use Bootstrap CIs (Multi-Core)**。

## 安裝

1. 在 jamovi 右上角 `⋮` → **About** 查看版本，再到[下載頁](https://github.com/c07411994-star/pathweave/releases/latest)選對應的檔案：

   | 電腦 | jamovi 2.7.x | jamovi 28.x |
   | :--- | :--- | :--- |
   | Windows（64 位元） | `pathweave-win-x64-jamovi2.7.jmo` | `pathweave-win-x64-jamovi28.jmo` |
   | Mac（M 系列晶片） | `pathweave-macos-arm64-jamovi2.7.jmo` | `pathweave-macos-arm64-jamovi28.jmo` |

2. 在 jamovi 按 **模組 (+) → 管理已安裝 → 側載的模組**，按上傳圖示，選擇檔案。

請勿雙擊檔案、拖進 jamovi 視窗，或從「檔案 → 開啟」選取，否則會顯示「無法辨識的檔案格式」。裝好後若看不到圖示，請把視窗拉寬，圖示可能被「模組」按鈕蓋住。

**從原始碼安裝**：目前沒有 Intel Mac 和 Linux 的安裝檔。已安裝 R 和 jamovi 時，可[下載原始碼](https://github.com/c07411994-star/pathweave/archive/refs/heads/main.zip)並解壓縮，在該資料夾執行：

```r
source("build_module.R")
```

## 和其他模組的關係

`SEMLj` 涵蓋的模型更多，例如多層次 SEM、ESEM 和形成性指標，也提供語法介面。`pathj`、`medmod` 和 `jAMM` 處理觀察變項的路徑、中介和調節模型。pathweave 專注在一種常見情境：問卷研究需要在同一次分析裡處理測量模型、中介、調節和控制變項。

## 驗證

結果重現了七份以 PROCESS、Mplus 或 lavaan 分析的已發表研究（69 個數值），也和 semTools、psych 及 OLS 迴歸的獨立計算相符（48 個數值），詳見 [docs/VALIDATION.md](docs/VALIDATION.md)。尚未和 IBM SPSS Amos 比對。

## 限制

- 不支援多層次模型、調查權重、ESEM 和形成性指標。
- 使用次序題項（WLSMV）時，不會自動加入潛在與觀察預測變項之間的共變，輸出會顯示提醒。
- 標準化係數的 bootstrap 信賴區間需要 lavaan 0.7 以上，較舊版本使用常態近似。

## 作者、引用與授權

林敬馥（Jing-Fu Lin）。以 GPL-3 或更新版本授權，程式在 AI 協助下開發。引用時請註明使用的版本，並一併引用 lavaan（Rosseel, 2012）；引用格式可從 GitHub 頁面右側的 **Cite this repository** 取得。問題請回報到 [GitHub Issues](https://github.com/c07411994-star/pathweave/issues)。
