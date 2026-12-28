# 更新紀錄

## v1.8.5 變項類型提醒與調節圖

- 結果最上方新增警示框，提醒檢查變項類型：數字型控制變項因設為 Nominal 或 Ordinal 而被拆成虛擬變項、類別人數少於 5 人、以數字編碼的 Nominal 變項被當成分數計算。Control Variables 欄位下方也加上簡短說明。
- 預設一次畫出簡單斜率表中的所有交互作用；未顯示的交互作用會列在表格註解。
- 簡單斜率圖的圖例不再遮住線條。

---

## v1.8.4 路徑圖重新排版

- 題項不再蓋住因素；R² 寫在圖形裡；係數自動避開其他元件；長名稱改為換行；圖的大小隨模型調整。

---

## v1.8.3 新增提醒

- 設為 Nominal、有 3–10 個數值的變項，若當作自變項、中介、調節或結果變項，會以分數計算並顯示提醒。若數字是類別代碼（如部門），請改放 Grouping Variable 或 Control Variables。

---

## v1.8.2 修正

- **被 jamovi 設成 Nominal 的整數變項**：jamovi 會把不同值少於 50 個的整數欄位（如年齡、總分）匯入為 Nominal。舊版會把超過 10 個值的控制變項略過、拒絕作為調節變項或放進中介捷徑，其他位置則使用類別順序而非原始數值。現在一律依原始數值計算。10 個值以內的控制變項仍做虛擬編碼；要當連續變項，請在 jamovi 設為 Continuous。
- 固定為 1 的因素負荷量，z 與 p 改為留白，不再顯示 NaN。

---

## v1.8.1 修正

- **以數字儲存的二元調節變項（如 0／1）**：簡單斜率與條件間接效果改在實際的兩個數值上計算。舊版誤用平均數 ±1 個標準差，會得到不存在的位置。以文字或類別儲存的二元變項、交互作用檢定與 IMM 不受影響。
- 新增與已發表研究的比對（`docs/VALIDATION.md`、`tests/validation_published.R`）。

---

## v1.8.0 改名為 pathweave 與文件整理

- 套件改名為 **pathweave**，選單名稱改為 **Path Analysis & SEM**；統計方法與數值不變。
- jamovi 會將它視為新模組：請先移除舊模組，再安裝 pathweave。舊的 `.omv` 檔仍保留原有結果，但重跑時需要重新設定分析。
- 變項沒有資料或沒有變異時，錯誤訊息會直接指出是哪些變項。
- 新增英文說明與數值驗證（`docs/VALIDATION.md`、`tests/validation.R`）。

---

## v1.7.0 精簡預設輸出

預設只顯示論文通常需要報告的內容，其餘改為選用。

| 輸出 | 預設 | 開關位置 |
| :--- | :--- | :--- |
| 模型資訊、適配度（χ²、CFI、TLI、RMSEA、SRMR）、路徑係數、R²、路徑圖 | 顯示 | 第 7、8 區 |
| 因素負荷量、信效度 | 有潛在變項時顯示 | 第 7 區 |
| 直接／間接／總效果 | 有中介時顯示 | 第 1 區 |
| 調節中介（IMM） | 有調節中介時顯示 | 第 2 區 |
| 簡單斜率表與交互作用圖 | 只顯示交互作用顯著（p < .05）者；取消勾選 `Simple slopes & plot only if interaction p < .05` 可全部顯示 | 第 2 區 |
| APA 草稿、共變異數與變異數、額外適配指標（GFI、AGFI、NFI、AIC、BIC）、參數標籤與技術註解、lavaan 語法 | 不顯示 | 第 7 區 Optional Details |
| 常態性、離群值、殘差、修正指標 | 不顯示 | 第 7 區 AMOS Diagnostics |

- 不適用的統計量（例如外生觀察變項的標準誤）改為留白並加註說明，不再顯示 `NaN`。
- 計算方法與數值不變。以舊版儲存的分析會保留原本的輸出設定。

---

## v1.6.2 修正

- **調節變項同時也是中介變項時，間接效果遺漏**：例如 `X → M → Y`，而 `M` 又被設為另一條路徑的調節變項時，舊版會漏列經過 `M` 的間接效果，使總效果等於直接效果。此類模型請以新版重跑；路徑係數、調節與適配度結果不受影響。

---

## v1.6.1 修正

- **Windows 平行 bootstrap 失敗**：修正勾選 bootstrap 後出現 `!is.null(tmp.boot) is not TRUE` 而沒有結果的問題。平行運算失敗時會自動改用單核心重跑；若仍失敗，會明確標示結果並非 bootstrap。
- **中文變項名稱**：修正在 lavaan 0.6-19（部分 jamovi 版本內建）使用中文變項或因素名稱時，出現 `unexpected character` 而無法估計的問題。
- **變項名稱被誤加刪除線**：路徑、調節與中介設定區的變項名稱不再誤顯示為刪除線。先前版本只是顯示錯誤，設定本身有效。

---

## v1.6.0 改名

- 本版更改套件名稱；統計功能與 v1.5.1 相同。
- jamovi 會將它視為新模組：若裝過 v1.5.1 或更早版本，請先移除舊模組，再安裝新版。
- 以舊模組建立的 `.omv` 檔仍保留原有結果，但可能需要在新版重新設定分析才能重跑；若需重現舊分析，請保留舊版安裝檔。

---

## v1.5.1 統計與報告修正

- **外生潛在因素與觀察預測變項的共變**：只要模型同時有兩者作為預測變項，就會自動估計共變，不再限於調節或控制變項模型；自動加入的共變會列在註解。使用者自訂語法（如 `F ~~ 0*Z`）與關閉控制變項共變的設定優先。次序（WLSMV）模式不自動加入，改為顯示警告。
- **恆等性檢定的 ΔCFI / ΔRMSEA**：整張表固定使用同一種指標（robust、scaled 或未校正），不再逐層混用，並於表註標明。
- **二分題項的多群組恆等性**：單一閾值無法分開檢定負荷量、閾值與殘差，改為聯合檢定。
- **APA 摘要草稿**：未標準化係數與其 CI 改為三位小數；`β` 附上自己的 CI；間接效果不顯著時不再報告 `% Mediated`；適配度用語同時檢查 TLI 與 SRMR，低自由度時提醒 RMSEA／TLI 不穩定。

> 若先前版本的模型含「潛在因素＋觀察變項」同為預測變項、且沒有調節或控制變項，請重跑，結果可能改變。

---

## v1.5.0 全面統計與穩定性體檢修正（13 項核心改進）

- **4 項關鍵統計設定錯誤修正**：
  1. **潛在 X × 觀察 W 調節自動補齊共變**：外生潛在因素（含交互作用潛在項）自動與外生觀察調節項建立共變（保留 `fixed.x = TRUE`），避免誤將兩者相關設為 0 而扭曲 CFI 與路徑係數。
  2. **次序資料（Ordinal / WLSMV）恆等性檢定修正**：改採 `parameterization = "theta"` 並於 Scalar 階層正確限制 `thresholds + intercepts`，同時加上嚴格嵌套防護（`Δdf ≤ 0` 絕不誤判為 `Supported`）。
  3. **遺漏值分析樣本中心化**：先鎖定實際分析樣本（listwise `complete.cases`），再計算中心化平均數與標準差；並於簡單斜率中直接使用 `lavInspect(fit, "case.idx")` / `sampstat` 驗證實際平均。
  4. **多群組簡單斜率各組真實平均**：不再將總平均標示為各組 `"Mean"`，改為分別於每一組自己的分析樣本平均數與 ±1 SD（`Group Low / Group Mean / Group High`）進行探測。
- **6 項報告與推論方式強化**：
  5. **雙階段調節中介（Hayes PROCESS Model 58）**：同一調節變項 `W` 同時調節 `X → M` 與 `M → Y` 時，改報低／中／高 `W`（或二元 0/1）之**條件間接效果與高低差異檢定**，取代不適用的線性 IMM。
  6. **簡單斜率與 IMM 直接套用 Bootstrap 抽樣**：勾選 Bootstrap 時直接從 `lavInspect(fit, "boot")` 計算百分位／BC／常態信賴區間與 SE，免重跑模型；互動圖頁腳同步標示 Bootstrap／Delta-method。
  7. **標準化 CI 版本透明化**：於 `lavaan >= 0.7` 主動傳入 `boot_ci_type` 確保 `Std. CI` 與未標準化方法一致，於 `lavaan < 0.7` 明確標註使用常態近似，並於摘要與表註顯示 `lavaan` 版本。
  8. **交互作用標準化係數加註**：`regressionsTable` 註記 `std.all` 使用 `SD(X×W)/SD(Y)`，並同步計算列出教科書版乘積標準差公式 `β_std = B × SD(X) × SD(W) / SD(Y)`。
  9. **`BCa` 正名為 `BC`**：`lavaan` 之 `bca.simple` 不含加速校正，介面顯示已更正為 **`Bias-Corrected (BC)`**（保留內部名稱 `bca.simple` 相容舊檔）。
  10. **關閉置中（`W = 0`）提示**：於 `indirectTable` 與 `regressionsTable` 明確加註受調節路徑的條件主效果與間接效果係數是在 `W = 0`（原始尺度）或 `Mean(W)`（已置中）下估計。
- **3 項穩定性與測試嚴謹度提升**：
  11. **變項名稱含空格／連字號／符號自動別名**：例如 `"BO total"`、`"TI-6"`、`"PE (score)"` 內部自動轉為安全代號傳給 `lavaan`，所有表格、圖表、APA 摘要與註記自動還原顯示原名（純中文變項名維持原生支援）。
  12. **強化測試套件防假通過**：Test 3／10d／11f 全面驗證收斂狀態、有限配適度與 `df` 嚴格遞增，並新增 **Test 14（14a–14j）** 涵蓋全部 13 項修正。
  13. **修正 `lavaan 0.6-17` `do.call()` 相容性**：全數改用 `do.call("sem", args, envir = asNamespace("lavaan"))`（`amos_call_lavaan_sem()`），避免舊版 `match.call()` 序列化錯誤。

---

## v1.4.3 自動多重中介＋防出血卡片與輸入框加寬 ＋ v1.4.2 多核心加速

- **v1.4.3 `pathj` 式全自動多重中介辨識與介面再修正**：
  - **1. Structural Paths & Auto-Mediation（主流程）**：只要像 `pathj` 一樣拖好每條結構路徑，系統即自動偵測**所有單一、平行多重與序列（混合）中介效果**、計算 Specific/Total Indirect、`% Mediated` 與 Zhao et al. (2010) 分類。
  - **新增 `Auto-Covary Parallel Mediators`（預設開啟）**：同一對 `(X, Y)` 下若有 2 個以上平行中介變項且彼此間無直接／遞移有向路徑，會自動補上 `M_i ~~ M_j` 殘差共變（序列鏈不會誤加）；同時把 `Use Bootstrap CIs (Multi-Core)` 直接放在 Section `1.`，Section `2.` 升為 **One-Step Moderation**，Section `3.` 保留為選用的 **Quick Mediation Shortcut**。
  - **徹底修正 `X/Y/W` 與 `X/M/Y` 拖拉框水平出血**：將 3 欄橫向表格改為單欄垂直卡片排版（`LayoutBox` + `valueKey`），縮短全部 `TargetLayoutBox` 標題並補上防溢出 CSS。
  - **加寬數字與字串輸入框**：`Bootstrap Samples` 與 `Random Seed` 由 `25px`（`small`）加寬至 `100px`（`large`），`5000`／`10000`／`1234` 皆可一次完整顯示；其餘門檻／核心數／組別欄位亦加寬至 `50px`（`normal`）。
- **v1.4.2 多核心 Bootstrap 平行加速與智慧結果快取（Performance Boost）**：
  - **預設開啟多核心平行加速（`Parallel Multi-Core Speedup`）**：突破 CRAN `lavaan` 預設僅使用 2 核心的限制，Auto 模式（`CPU Cores = 0`）自動依系統偵測核心數啟用「總核心數 − 1」（macOS/Linux 使用 `multicore`、Windows 使用 `snow`；自動安全限幅避免超過 `lavaan` 上限）。
  - **完全可重現（`iseed`）與自動單核心降級**：平行模式下自動透過 `lavaan` 的 `iseed` 確保每次重跑信賴區間一致（`bootSeed = 0` 則保持隨機且跳過快取）；若環境不支援平行運算，會自動無痛降級為單核心執行並顯示提示。
  - **智慧記憶體模型快取（Smart Fit Cache）**：以精確模型／資料／設定複合鍵快取最近 2 筆估計結果；跑完 Bootstrap 後切換路徑圖樣式、`CI Type`（`perc`/`bca.simple`/`norm`）、`CI %` 或勾選常態／離群值／殘差診斷皆**瞬間秒開免重算**，且 `modelInfo` 會直接顯示核心數、耗時或 `cached` 標記。
- **v1.4.1 版面防出血優化（Zero-Overflow UI）**：
  - 將 **`2. One-Step Mediation`**、**`3. One-Step Moderation`**、**`6. Estimation & Bootstrap`** 與 **`8. AMOS Path Diagram`** 中含下拉選單的過寬雙欄改為單欄垂直堆疊，並精簡全部選項、勾選框與下拉選單文字及數字框寬度，讓所有區塊都完整留在 jamovi 預設左側面板可視寬度內，不再水平裁切出血。
- **全新「2. One-Step Mediation (`X → M → Y`)」無腦一步驟中介面板**：
  - 在 3 欄式表格直接拖入 **`Predictor (X)`**、**`Mediator(s) (M)`**、**`Outcome (Y)`**，支援 **單一中介**、**平行多重中介**（同一列拖入多個 `M`，系統自動依 Preacher & Hayes, 2008 / PROCESS Model 4 補上中介殘差共變 `M1 ~~ M2`，並計算 Specific Indirect、Total Indirect、`% Mediated` 與 Zhao et al., 2010 分類）以及 **序列中介**（多列串接自動去重追蹤）。
  - 內建 **`Include Direct Path (X → Y)`**（預設勾選；關閉時正確標示 `Direct Omitted` 不誤判為完全中介）、**`Use Bootstrap CI for Mediation`** 一鍵切換 Bootstrap 信賴區間，以及預設開啟的 **`Compute Indirect, Direct & Total Effects`**（無中介鏈時自動隱藏表格且不額外標註 `b_1*` 標籤）。
  - 與 **`3. One-Step Moderation`** 及 **`Control Variables`** 無縫整合：同時設定中介與第一／二階段調節時，自動計算 **Hayes (2015) IMM 調節中介指數**，且自動排除純調節變項 `W` 與控制變項誤入中介路徑。
- **徹底修復 `jus: '3.0'` 下 `Structural Paths` / `Mediation` / `Moderation` / `Covariances` 空白不同步**：
  - 修正 jamovi `jus: '3.0'` 執行環境中 `utils` 為詞法全域變數（非 `this`/`context` 方法）所造成的供應器不同步與 `covSupplier` 錯誤，補上單一潛在因素重新命名自動追蹤、新變項不竊取既有預測項與完整過期變項清理。
- **AMOS 路徑圖與統計引擎全面強化**：
  - **經典中介三角形排版與避讓弧線**：`X → M → Y`（含直接路徑 `X → Y`）自動將單一中介節點 `M` 上提形成經典 AMOS／Hayes 三角形，跨層箭頭不再穿透 `M`；多重中介跨層直連自動改繪柔順曲線箭頭。
  - **修復觀察中介變項誤差圓重疊**：所有結構節點（潛在與觀察）之 `e`/`d` 殘差圓統一置於上方（由上而下模式則置於左側），`R²` 標章置於右下方，且依最大層節點數動態縮放高度。
  - **徹底解決中文／CJK 變項名稱碰撞**：交互項與自動定義參數全面改用精確複合鍵與無碰撞 ASCII 命名並搭配顯示對照表，同時修正飽和模型（`df = 0`）APA 敘述、觀察路徑多群組恆等性序列與 `doNotRun` 預覽一致性。
