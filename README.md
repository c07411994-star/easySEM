# pathweave: Path Analysis & SEM for jamovi

[繁體中文](README.zh-TW.md)

**pathweave** is a [jamovi](https://www.jamovi.org) module for path analysis, confirmatory factor analysis (CFA), and structural equation modeling (SEM). Models are specified by dragging variables and are estimated with [lavaan](https://lavaan.ugent.be). Mediation, moderation, and moderated mediation need no syntax.

## What it does

- **Path analysis, CFA, and SEM** with latent and observed variables, including second-order factors.
- **Mediation**: indirect effects are detected from the paths you set (simple, parallel, and serial), with optional bootstrap confidence intervals.
- **Moderation**: drag X, Y, and W. Observed interactions are mean-centered; latent interactions use double-mean-centered product indicators. Simple slopes and plots are shown for significant interactions, or for all on request.
- **Moderated mediation**: index of moderated mediation, or conditional indirect effects when W moderates both stages.
- **Control variables**: one box, with automatic dummy coding of categorical controls. Set amounts and scores (such as age or caseload) to Continuous in jamovi and categories to Nominal: jamovi imports whole numbers with fewer than 50 distinct values as Nominal, and a Nominal control with 10 or fewer values is split into dummy variables. pathweave shows a warning when this happens.
- **Measurement quality**: Cronbach's alpha, CR, AVE, Fornell-Larcker, and HTMT.
- **Multi-group invariance**, including ordinal and binary items.
- **Diagnostics**: Mardia's test, Mahalanobis distance, residuals, and modification indices.
- **Path diagram** and an optional APA-style results draft that should be checked before use.

By default only the results that are usually reported are shown. Further tables are switched on under **7. Output, Psychometrics & Diagnostics**.

## How it relates to other modules

`SEMLj` covers more models, such as multilevel SEM, ESEM, and formative indicators, and offers a syntax interface. `pathj`, `medmod`, and `jAMM` cover observed-variable path, mediation, and moderation models. pathweave focuses on one common workflow: questionnaire studies that combine a measurement model, mediation, moderation, and control variables in a single analysis.

## Try it with the example data

In jamovi, open **≡ → Open → Data Library → pathweave → Organizational Survey (simulated)**. The data have 300 simulated cases.

1. **Latent Variables**: add `Support` (s1-s4), `Engagement` (e1-e4), `Performance` (p1-p4), and `Autonomy` (w1-w3). Keep the items in this order, because the first item of each factor sets its scale.
2. **Control Variables**: add `Age` and `Edu`.
3. **1. Structural Paths**: drag `Support` into the `Engagement` box, then `Support` and `Engagement` into the `Performance` box.
4. **2. One-Step Moderation**: click **+ Add Moderation** and set X = `Support`, Y = `Engagement`, W = `Autonomy`.

Expected results (ML, default settings):

| Result | Value |
| :--- | :--- |
| Model fit | χ²(169) = 325, CFI = .943, TLI = .929, RMSEA = .055, SRMR = .052 |
| Support × Autonomy → Engagement | B = 0.264, p < .001 |
| Support → Engagement → Performance | B = 0.324, 95% CI [0.212, 0.436] |
| Index of moderated mediation | 0.140, 95% CI [0.069, 0.211] |

With another item order, B for the interaction and its index change with the scale (for example, B = 0.421 when `w3` comes first). The latent product indicators are also paired differently, so fit and standardized estimates change slightly.

For bootstrap intervals, tick **Use Bootstrap CIs (Multi-Core)** under section 1.

## Installation

**From a release.** Download the `.jmo` file for your system and jamovi version from the [latest release](https://github.com/c07411994-star/pathweave/releases/latest). In jamovi choose **Modules (+) → Manage installed → Sideload**, click the upload icon, and select the file. Installers are available for 64-bit Windows and for Macs with Apple silicon, not for Intel Macs or Linux. Do not open the file by double-clicking or dragging it into jamovi, because jamovi then treats it as a data file.

**From source.** With R and jamovi installed, run in the package folder:

```r
jmvtools::install()
```

## Validation

Results reproduce seven published studies as analyzed with PROCESS, Mplus, or lavaan (69 values), and agree with independent calculations in semTools, psych, and OLS regression (48 values): see [docs/VALIDATION.md](docs/VALIDATION.md). They have not been compared with IBM SPSS Amos. Automated tests run on every push, and each build is checked inside jamovi's own R.

## Limitations

- No multilevel models, survey weights, ESEM, or formative indicators.
- With ordinal indicators (WLSMV), covariances between latent and observed predictors are not added automatically; a caution is shown.
- Standardized confidence intervals are bootstrapped only with lavaan 0.7 or later; earlier versions use a normal approximation.

## Author, citation, and license

Jing-Fu Lin (林敬馥). Released under GPL-3 or later. The code was developed with AI assistance. To cite pathweave, use **Cite this repository** on the GitHub page, give the version you used, and also cite lavaan (Rosseel, 2012). Please report problems through [GitHub Issues](https://github.com/c07411994-star/pathweave/issues).
