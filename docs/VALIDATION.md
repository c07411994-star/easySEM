# Numerical validation

**Part 1** compares pathweave with independent calculations. **Part 2** replicates published studies and compares the results with printed PROCESS, Mplus, and lavaan output.

## Part 1. Independent calculations

pathweave 1.8.0 with lavaan 0.6-17. All 48 comparisons agree. Reproduce them from the package root with `Rscript tests/validation.R` (needs semTools and psych).

**Data.** `HolzingerSwineford1939` from lavaan for the CFA, reliability, and invariance checks; the simulated `data/amos_demo.csv` for the rest.

**Reference sources**

- *Rosseel (2012)*: published CFA results in the lavaan paper, Journal of Statistical Software, 48(2). Compared to three decimals.
- *lavaan tutorial*: published multi-group invariance results, compared to three decimals.
- *OLS regression (PROCESS algorithm)*: coefficients computed separately with `lm()`, the regression method that the PROCESS macro uses. Model numbers follow Hayes. Actual PROCESS output is compared in Part 2.
- *semTools, psych, stats, Mardia (1970) formula*: independent implementations or a direct calculation.

**Definitions that differ between programs**

- AVE and CR use standardized loadings (Fornell & Larcker, 1981). semTools uses unstandardized loadings by default, so indicators were standardized for the comparison.
- HTMT is the original arithmetic-mean version (Henseler et al., 2015). semTools reports HTMT2 by default.
- Mardia's coefficients use the covariance matrix with divisor *n*, as in Mardia (1970). psych uses *n* - 1, which gives slightly smaller values.

**Not covered.** Results have not been compared with IBM SPSS Amos. Ordinal (WLSMV) models are covered only by the automated tests.

| Area | Quantity | pathweave | Reference | Source |
| :--- | :--- | ---: | ---: | :--- |
| CFA (Holzinger-Swineford) | chisq | 85.3055 | 85.3060 | Rosseel (2012) |
| CFA (Holzinger-Swineford) | df | 24.0000 | 24.0000 | Rosseel (2012) |
| CFA (Holzinger-Swineford) | cfi | 0.9306 | 0.9310 | Rosseel (2012) |
| CFA (Holzinger-Swineford) | tli | 0.8958 | 0.8960 | Rosseel (2012) |
| CFA (Holzinger-Swineford) | rmsea | 0.0921 | 0.0920 | Rosseel (2012) |
| CFA (Holzinger-Swineford) | srmr | 0.0652 | 0.0650 | Rosseel (2012) |
| Reliability | AVE visual | 0.3710 | 0.3710 | semTools |
| Reliability | CR visual | 0.6258 | 0.6258 | semTools |
| Reliability | alpha visual | 0.6261 | 0.6261 | psych |
| Reliability | AVE textual | 0.7195 | 0.7195 | semTools |
| Reliability | CR textual | 0.8850 | 0.8850 | semTools |
| Reliability | alpha textual | 0.8827 | 0.8827 | psych |
| Reliability | AVE speed | 0.4298 | 0.4298 | semTools |
| Reliability | CR speed | 0.6914 | 0.6914 | semTools |
| Reliability | alpha speed | 0.6885 | 0.6885 | psych |
| Reliability | HTMT visual textual | 0.4243 | 0.4243 | semTools |
| Reliability | HTMT visual speed | 0.4665 | 0.4665 | semTools |
| Reliability | HTMT textual speed | 0.2896 | 0.2896 | semTools |
| Invariance (by school) | 1. Configural (Unconstrained) | 115.8513 | 115.8510 | lavaan tutorial |
| Invariance (by school) | 2. Metric (Equal Loadings) | 124.0435 | 124.0440 | lavaan tutorial |
| Invariance (by school) | 3. Scalar (Equal Intercepts) | 164.1028 | 164.1030 | lavaan tutorial |
| Invariance (by school) | 4. Strict (Equal Residuals) | 181.5113 | 181.5110 | lavaan tutorial |
| Model 4 | indirect | 0.2302 | 0.2302 | OLS regression (PROCESS algorithm) |
| Model 4 | total | 0.4799 | 0.4799 | OLS regression (PROCESS algorithm) |
| Model 4 | indirect (psych) | 0.2302 | 0.2302 | psych::mediate |
| Model 1 | interaction | 0.3824 | 0.3824 | OLS regression (PROCESS algorithm) |
| Model 1 | slope Low (-1 SD) | 0.1264 | 0.1264 | OLS regression (PROCESS algorithm) |
| Model 1 | slope Mean (0 SD) | 0.4561 | 0.4561 | OLS regression (PROCESS algorithm) |
| Model 1 | slope High (+1 SD) | 0.7858 | 0.7858 | OLS regression (PROCESS algorithm) |
| Model 7 | index of moderated mediation | 0.1224 | 0.1224 | OLS regression (PROCESS algorithm) |
| Model 14 | index of moderated mediation | 0.0432 | 0.0432 | OLS regression (PROCESS algorithm) |
| Model 58 | Dual-Stage (Low (-1 SD)) | 0.0983 | 0.0983 | OLS regression (PROCESS algorithm) |
| Model 58 | Dual-Stage (Mean (0 SD)) | 0.2224 | 0.2224 | OLS regression (PROCESS algorithm) |
| Model 58 | Dual-Stage (High (+1 SD)) | 0.3808 | 0.3808 | OLS regression (PROCESS algorithm) |
| Model 6 | X-M-Y | 0.2135 | 0.2135 | OLS regression (PROCESS algorithm) |
| Model 6 | X-M2-Y | 0.0571 | 0.0571 | OLS regression (PROCESS algorithm) |
| Model 6 | X-M-M2-Y | 0.0167 | 0.0167 | OLS regression (PROCESS algorithm) |
| Model 6 | total | 0.4799 | 0.4799 | OLS regression (PROCESS algorithm) |
| Model 4 + covariates | indirect | 0.2259 | 0.2259 | OLS regression (PROCESS algorithm) |
| Model 4 bootstrap | CI lower | 0.1571 | 0.1562 | Independent bootstrap of OLS |
| Model 4 bootstrap | CI upper | 0.3080 | 0.3093 | Independent bootstrap of OLS |
| Latent interaction | interaction B | 0.4278 | 0.4278 | semTools::indProd + lavaan |
| Latent interaction | chi-square | 85.4947 | 85.4947 | semTools::indProd + lavaan |
| Diagnostics | Mardia skewness | 7.6635 | 7.6635 | Mardia (1970) formula |
| Diagnostics | Mardia kurtosis | 51.8677 | 51.8677 | Mardia (1970) formula |
| Diagnostics | Mahalanobis d2, rank 1 | 73.0703 | 73.0703 | stats::mahalanobis |
| Diagnostics | Mahalanobis d2, rank 2 | 67.9857 | 67.9857 | stats::mahalanobis |
| Diagnostics | Mahalanobis d2, rank 3 | 14.4262 | 14.4262 | stats::mahalanobis |

Bootstrap limits come from two separate sets of 5,000 random resamples, so they agree only approximately (tolerance .015).

## Part 2. Published studies

pathweave 1.8.1 with lavaan 0.6-19. All 69 comparisons agree with the printed values to the last printed digit. Bootstrap limits (5,000 draws) use different random draws and are compared with a tolerance of .02, and one bootstrap standard error with .004.

| Study | N | Published output |
| :--- | ---: | :--- |
| Tal-Or et al. (2010), presumed media influence | 123 | PROCESS 4 and 6; Mplus |
| Pollack et al. (2012), economic stress in entrepreneurs | 262 | PROCESS 4; Mplus |
| Dating-app survey (fear of being single) | 650 | PROCESS 4 with covariates |
| Chapman & Lickel (2016), disaster framing | 211 | PROCESS 1 and 8 |
| Cole et al. (2008), work teams | 60 | PROCESS 14; Mplus |
| Climate policy survey | 815 | PROCESS 1 with covariates |
| Bollen (1989), industrialization and democracy (latent SEM) | 75 | lavaan |

**Sources.** Data and PROCESS output: [Righetti, *Mediation, moderation, and conditional process analysis with R*](https://github.com/nicolarighetti/mediation-moderation-and-conditional-process-analysis-with-r). Mplus output: Muthén, Muthén & Asparouhov book examples [2.14](https://statmodel.com/mplusbook/chap2/ex2.14_Part1.html), [2.25](https://statmodel.com/mplusbook/chap2/ex2.25.html), and [8.19](https://statmodel.com/mplusbook/chap8/ex8.19.html). Bollen model: [lavaan tutorial](https://lavaan.ugent.be/tutorial/sem.html). Four-decimal Chapman coefficients: [PROCESS documentation addendum](https://www.afhayes.com/public/processdocaddendum.pdf). The data are not included here; `tests/validation_published.R` takes the folder that holds them.

**What to know when comparing with PROCESS**

- Coefficients are identical. Maximum-likelihood standard errors are slightly smaller than the OLS ones, by a factor of sqrt((n - k - 1) / n), and tests use *z* instead of *t*.
- Coefficients of X and W depend on centering. The comparisons with moderation switch **Auto mean-center X and W** off, as in the published analyses.
- *Bootstrap limits near zero can change sign between runs.* For Tal-Or Model 4, pathweave gives a lower limit of -.002 and PROCESS .014. Two million independent resamples give [.006, .519], and runs of 5,000 draws put the lower limit between about -.004 and .017. Use more draws when a limit is close to zero.

**Data types assigned by jamovi.** The table below was produced by calling pathweave from R with numeric columns. jamovi itself imports whole-number columns with fewer than 50 distinct values as Nominal. The seven studies were therefore run again in 1.8.3 with that rule applied (`tests/validation_published.R <folder> jamovi`), with `ideology` and `RsStatus` set to Continuous. Estimates were unchanged. Bootstrap was switched off for this second run, so the bootstrap intervals were not recomputed. Version 1.8.1 fails this check: `age` was left out of the dating-app model (fixed in 1.8.2). These runs imitate the import; they do not operate the jamovi interface.

This comparison found one error, fixed in 1.8.1: numeric two-value moderators were probed at the mean and +/- 1 SD instead of at their two values.

| Study | Quantity | pathweave | Published | Source |
| :--- | :--- | ---: | ---: | :--- |
| Tal-Or 2010, Model 4 | a | 0.4765 | 0.4765 | PROCESS |
| Tal-Or 2010, Model 4 | b | 0.5064 | 0.5064 | PROCESS |
| Tal-Or 2010, Model 4 | direct | 0.2544 | 0.2544 | PROCESS |
| Tal-Or 2010, Model 4 | indirect | 0.2413 | 0.2413 | PROCESS |
| Tal-Or 2010, Model 4 | total | 0.4957 | 0.4957 | PROCESS |
| Tal-Or 2010, Model 4 | indirect CI lower | -0.0016 | 0.0143 | PROCESS |
| Tal-Or 2010, Model 4 | indirect CI upper | 0.5149 | 0.5254 | PROCESS |
| Tal-Or 2010, Model 4 | SE of b (x sqrt(n/(n-k-1))) | 0.0970 | 0.0970 | PROCESS |
| Tal-Or 2010, parallel mediators | via import | 0.2033 | 0.2033 | PROCESS |
| Tal-Or 2010, parallel mediators | via pmi | 0.1890 | 0.1890 | PROCESS |
| Tal-Or 2010, parallel mediators | direct | 0.1034 | 0.1030 | Mplus |
| Tal-Or 2010, parallel mediators | import-pmi residual covariance | 0.5675 | 0.5680 | Mplus |
| Tal-Or 2010, Model 6 | cond-import-reaction | 0.2033 | 0.2033 | PROCESS |
| Tal-Or 2010, Model 6 | cond-pmi-reaction | 0.1402 | 0.1402 | PROCESS |
| Tal-Or 2010, Model 6 | cond-import-pmi-reaction | 0.0488 | 0.0488 | PROCESS |
| Tal-Or 2010, Model 6 | total | 0.4957 | 0.4957 | PROCESS |
| Pollack 2012, Model 4 | a | 0.1729 | 0.1729 | PROCESS |
| Pollack 2012, Model 4 | b | 0.7691 | 0.7691 | PROCESS |
| Pollack 2012, Model 4 | direct | -0.0768 | -0.0768 | PROCESS |
| Pollack 2012, Model 4 | indirect | 0.1330 | 0.1330 | PROCESS |
| Pollack 2012, Model 4 | indirect CI lower | 0.0708 | 0.0713 | PROCESS |
| Pollack 2012, Model 4 | indirect CI upper | 0.2025 | 0.2033 | PROCESS |
| Pollack 2012, standardized X | a | 0.2456 | 0.2460 | Mplus |
| Pollack 2012, standardized X | SE of a (bootstrap) | 0.0565 | 0.0570 | Mplus |
| Pollack 2012, standardized X | direct | -0.1092 | -0.1090 | Mplus |
| Pollack 2012, standardized X | indirect | 0.1889 | 0.1890 | Mplus |
| Pollack 2012, standardized X | indirect CI lower | 0.1006 | 0.1030 | Mplus |
| Pollack 2012, standardized X | indirect CI upper | 0.2878 | 0.2820 | Mplus |
| Pollack 2012, with covariates | a | 0.1593 | 0.1593 | PROCESS |
| Pollack 2012, with covariates | b | 0.7071 | 0.7071 | PROCESS |
| Pollack 2012, with covariates | direct | -0.0935 | -0.0935 | PROCESS |
| Pollack 2012, with covariates | indirect | 0.1127 | 0.1127 | PROCESS |
| Pollack 2012, with covariates | ese → withdraw | -0.2121 | -0.2121 | PROCESS |
| Pollack 2012, with covariates | tenure → affect | -0.0108 | -0.0108 | PROCESS |
| Dating-app survey, with covariates | a | 0.1478 | 0.1500 | PROCESS |
| Dating-app survey, with covariates | b | 0.1118 | 0.1100 | PROCESS |
| Dating-app survey, with covariates | direct | 0.1350 | 0.1400 | PROCESS |
| Dating-app survey, with covariates | indirect | 0.0165 | 0.0200 | PROCESS |
| Chapman 2016, Model 1 | frame | -0.5625 | -0.5625 | PROCESS |
| Chapman 2016, Model 1 | skeptic | 0.1051 | 0.1051 | PROCESS |
| Chapman 2016, Model 1 | frame x skeptic | 0.2012 | 0.2012 | PROCESS |
| Chapman 2016, Model 1 | slope, frame = 0 | 0.1051 | 0.1100 | PROCESS |
| Chapman 2016, Model 1 | slope, frame = 1 | 0.3063 | 0.3100 | PROCESS |
| Chapman 2016, Model 8 | justify → donate | -0.9227 | -0.9200 | PROCESS |
| Chapman 2016, Model 8 | frame x skeptic → donate | 0.0149 | 0.0100 | PROCESS |
| Chapman 2016, Model 8 | index of moderated mediation | -0.1856 | -0.1900 | PROCESS |
| Chapman 2016, Model 8 | index CI lower | -0.3075 | -0.3000 | PROCESS |
| Chapman 2016, Model 8 | index CI upper | -0.0637 | -0.0600 | PROCESS |
| Cole 2008, Model 14 | dysfunc → negtone | 0.6198 | 0.6200 | Mplus |
| Cole 2008, Model 14 | negtone → perform | -0.4357 | -0.4360 | Mplus |
| Cole 2008, Model 14 | dysfunc → perform | 0.3661 | 0.3660 | Mplus |
| Cole 2008, Model 14 | negexp → perform | -0.0192 | -0.0190 | Mplus |
| Cole 2008, Model 14 | negtone x negexp | -0.5170 | -0.5170 | Mplus |
| Cole 2008, Model 14 | chi-square | 6.4251 | 6.4250 | Mplus |
| Cole 2008, Model 14 | df | 2.0000 | 2.0000 | Mplus |
| Cole 2008, Model 14 | index of moderated mediation | -0.3204 | -0.3200 | PROCESS |
| Climate policy survey, Model 1 | negemot | 0.1196 | 0.1200 | PROCESS |
| Climate policy survey, Model 1 | age | -0.0239 | -0.0240 | PROCESS |
| Climate policy survey, Model 1 | negemot x age | 0.0063 | 0.0060 | PROCESS |
| Climate policy survey, Model 1 | ideology | -0.2115 | -0.2120 | PROCESS |
| Climate policy survey, Model 1 | posemot | -0.0214 | -0.0210 | PROCESS |
| Bollen 1989, latent SEM | chi-square | 38.1252 | 38.1250 | lavaan tutorial |
| Bollen 1989, latent SEM | df | 35.0000 | 35.0000 | lavaan tutorial |
| Bollen 1989, latent SEM | p | 0.3292 | 0.3290 | lavaan tutorial |
| Bollen 1989, latent SEM | ind60 → dem60 | 1.4830 | 1.4830 | lavaan tutorial |
| Bollen 1989, latent SEM | ind60 → dem65 | 0.5723 | 0.5720 | lavaan tutorial |
| Bollen 1989, latent SEM | dem60 → dem65 | 0.8373 | 0.8370 | lavaan tutorial |
| Bollen 1989, latent SEM | SE, ind60 → dem60 | 0.3991 | 0.3990 | lavaan tutorial |
| Bollen 1989, latent SEM | beta, dem60 → dem65 | 0.8852 | 0.8850 | lavaan tutorial |

### A study by the module's author

This comparison is listed separately because it is not independent: the author of pathweave is the first author of the paper, the data are not public, and the analysis was run by the author in jamovi 2.7 (macOS) with pathweave 1.8.4. It does test the complete route through the jamovi interface.

Lin et al. (2025), The association between obesity and depression, *Journal of Medical Sciences*, 45(6), 249-257, [doi:10.4103/jmedsci.jmedsci_84_25](https://doi.org/10.4103/jmedsci.jmedsci_84_25). N = 607; path model with serial and parallel mediators and three control variables. Published values are those given in the text of the paper; its tables were not compared.

| Quantity | pathweave | Published |
| :--- | ---: | ---: |
| chi-square (df = 4) | 18.106 | 18.106 |
| p | .001 | .001 |
| CFI | .989 | .989 |
| TLI | .942 | .942 |
| RMSEA | .076 | .076 |
| SRMR | .021 | .019 |
| BMI → perceived weight (beta) | .78 | .78 |
| Perceived weight → rejection sensitivity (beta) | .29 | .29 |
| Perceived weight → body dissatisfaction (beta) | .54 | .54 |
| Rejection sensitivity → depression (beta) | .33 | .33 |
| Body dissatisfaction → depression (beta) | .20 | .20 |
| Indirect via rejection sensitivity (beta) | .07 | .07 |
| Indirect via body dissatisfaction (beta) | .08 | .08 |

SRMR is the only value that differs. The likely reason is the mean structure: when means are modeled, SRMR is averaged over 44 elements instead of 36 for these 8 variables, and .021 x sqrt(36/44) = .019. pathweave reports SRMR for the covariance structure.
