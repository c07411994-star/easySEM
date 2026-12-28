# pathweave 1.8.5

- A highlighted box above the results now asks users to check variable types: when a control variable holding numbers is set to Nominal or Ordinal and is therefore split into dummy variables, when a category has fewer than 5 cases, and when a Nominal variable with numeric codes is analysed as a score. A short hint is shown below the Control Variables box.
- All interactions in the simple slopes table are plotted by default, instead of one. The table note lists the interactions that are not shown.
- The legend of the simple slopes plot no longer covers the lines.

# 1.8.4

- Rewrote the layout of the path diagram. Items no longer cover factors, R² is written inside each shape, coefficients are placed where they do not overlap, long names wrap instead of being cut, and the image size follows the size of the model.

# 1.8.3

- Added a message when a Nominal variable with 3 to 10 numeric values is used as a predictor, mediator, moderator, or outcome. It is analysed as a score, which is wrong if the numbers are category codes.

# 1.8.2

- Fixed: jamovi imports whole-number columns with fewer than 50 distinct values as Nominal. Such columns (ages, sum scores) were left out as controls when they had more than 10 values, refused as moderators and in the mediation shortcut, and entered as level codes instead of their values elsewhere. They are now used as numbers. Controls with 10 or fewer values are still dummy-coded unless set to Continuous.
- Fixed loadings show a blank instead of NaN for z and p.

# 1.8.1

- Fixed: numeric two-value moderators (such as 0/1) were probed at the mean and +/- 1 SD instead of at their two values. This affected simple slopes and conditional indirect effects, but not the interaction test or the index of moderated mediation. Moderators stored as text or factors were already correct.
- Added a comparison with published PROCESS, Mplus, and lavaan results.

# 1.8.0

- Renamed the package to pathweave. Statistical methods and results are unchanged.
- Clear message naming the variables when a model variable has no data or no variation.
- English documentation and a numerical validation report.

# 1.7.0

- Lean default output. The APA draft, covariances and variances, extra fit indices, parameter labels, and simple slopes of non-significant interactions are optional.

# 1.6.2

- Fixed: indirect effects through a mediator that is also a moderator were omitted, so the total effect equalled the direct effect.

# 1.6.1

- Fixed: parallel bootstrap failed on Windows inside jamovi.
- Fixed: non-English variable names failed with lavaan 0.6-19.

Earlier changes (in Chinese): [docs/CHANGELOG.zh-TW.md](docs/CHANGELOG.zh-TW.md)
