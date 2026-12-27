# Numerical validation

pathweave 1.8.0 with lavaan 0.6-17. All 48 comparisons agree. Reproduce them from the package root with `Rscript tests/validation.R` (needs semTools and psych).

**Data.** `HolzingerSwineford1939` from lavaan for the CFA, reliability, and invariance checks; the simulated `data/amos_demo.csv` for the rest.

**Reference sources**

- *Rosseel (2012)*: published CFA results in the lavaan paper, Journal of Statistical Software, 48(2). Compared to three decimals.
- *lavaan tutorial*: published multi-group invariance results, compared to three decimals.
- *OLS regression (PROCESS algorithm)*: coefficients computed separately with `lm()`, the regression method that the PROCESS macro uses. Model numbers follow Hayes. The PROCESS macro itself was not run.
- *semTools, psych, stats, Mardia (1970) formula*: independent implementations or a direct calculation.

**Definitions that differ between programs**

- AVE and CR use standardized loadings (Fornell & Larcker, 1981). semTools uses unstandardized loadings by default, so indicators were standardized for the comparison.
- HTMT is the original arithmetic-mean version (Henseler et al., 2015). semTools reports HTMT2 by default.
- Mardia's coefficients use the covariance matrix with divisor *n*, as in Mardia (1970). psych uses *n* - 1, which gives slightly smaller values.

**Not covered.** Results have not been compared with IBM SPSS Amos or Mplus. Ordinal (WLSMV) models are covered only by the automated tests.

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
