# Replicates published analyses and compares pathweave with the printed output of PROCESS (Hayes),
# Mplus, and lavaan. The data are not shipped with pathweave. Usage:
#   Rscript tests/validation_published.R <folder> [jamovi]   (folder with pmi.csv, estress.csv, teams.csv, disaster.csv, glbwarm.csv, fobs.csv)
# Data and PROCESS output: https://github.com/nicolarighetti/mediation-moderation-and-conditional-process-analysis-with-r
suppressMessages({library(pathweave); library(lavaan)}); options(warn = -1)
dir <- commandArgs(TRUE)[1]; rd <- function(f) as_imported(read.csv(file.path(dir, f)))
# With "jamovi" as the second argument, whole-number columns with fewer than 50 distinct values become
# Nominal, as they do when jamovi imports a CSV file. Controls named in `cont` are then set to Continuous.
cont <- c("ideology", "RsStatus")
as_imported <- function(d) {
    if (!identical(commandArgs(TRUE)[2], "jamovi")) return(d)
    for (v in setdiff(names(d), cont)) if (is.numeric(d[[v]]) && all(d[[v]] %% 1 == 0, na.rm = TRUE)) {
        u <- sort(unique(stats::na.omit(d[[v]])))
        if (length(u) < 50L) { d[[v]] <- factor(d[[v]], levels = u); attr(d[[v]], "values") <- as.integer(u) }
    }
    d
}
out <- list()
add <- function(study, what, mine, ref, src, digits, tol = 0.5 * 10^-digits + 1e-9)
    out[[length(out) + 1]] <<- data.frame(study, what, pathweave = round(as.numeric(mine)[1], 4), published = ref, source = src, ok = abs(as.numeric(mine)[1] - ref) <= tol)
P <- function(a, b) list(from = a, to = b, label = ""); W <- function(x, y, w) list(predictor = x, outcome = y, moderator = w)
fit <- function(d, v, p, ...) pathweave::pathweave(data = d, obsVars = v, paths = p, ...)
b <- function(r, from, to, col = "est") { q <- r$regressionsTable$asDF; q[[col]][q$from == from & q$to == to] }
ie <- function(r, desc, col = "est") { q <- r$indirectTable$asDF; q[[col]][q$pathDesc == desc] }
H <- "PROCESS"; BT <- 0.02  # bootstrap limits use different random draws

# 1 Tal-Or et al. (2010), presumed media influence
d <- rd("pmi.csv")
r <- fit(d, c("cond","pmi","reaction"), list(P("cond","pmi"),P("pmi","reaction"),P("cond","reaction")), medBootstrap = TRUE, bootSamples = 5000L); s <- "Tal-Or 2010, Model 4"
add(s,"a",b(r,"cond","pmi"),.4765,H,4); add(s,"b",b(r,"pmi","reaction"),.5064,H,4); add(s,"direct",b(r,"cond","reaction"),.2544,H,4)
i <- "cond → pmi → reaction"; add(s,"indirect",ie(r,i),.2413,H,4); add(s,"total",ie(r,"cond → reaction (total)"),.4957,H,4)
add(s,"indirect CI lower",ie(r,i,"ci_lower"),.0143,H,4,BT); add(s,"indirect CI upper",ie(r,i,"ci_upper"),.5254,H,4,BT)
r0 <- fit(d, c("cond","pmi","reaction"), list(P("cond","pmi"),P("pmi","reaction"),P("cond","reaction")))
add(s,"SE of b (x sqrt(n/(n-k-1)))",b(r0,"pmi","reaction","se")*sqrt(123/120),.0970,H,4)
r <- fit(d, c("cond","import","pmi","reaction"), list(P("cond","import"),P("cond","pmi"),P("import","reaction"),P("pmi","reaction"),P("cond","reaction"))); s <- "Tal-Or 2010, parallel mediators"
add(s,"via import",ie(r,"cond → import → reaction"),.2033,H,4); add(s,"via pmi",ie(r,"cond → pmi → reaction"),.1890,H,4)
add(s,"direct",b(r,"cond","reaction"),.103,"Mplus",3); add(s,"import-pmi residual covariance",{q <- fit(d, c("cond","import","pmi","reaction"), list(P("cond","import"),P("cond","pmi"),P("import","reaction"),P("pmi","reaction"),P("cond","reaction")), showCovariances=TRUE)$covariancesTable$asDF; q$est[q$var1 %in% c("import","pmi") & q$var2 %in% c("import","pmi")]},.568,"Mplus",3)
r <- fit(d, c("cond","import","pmi","reaction"), list(P("cond","import"),P("cond","pmi"),P("import","pmi"),P("import","reaction"),P("pmi","reaction"),P("cond","reaction"))); s <- "Tal-Or 2010, Model 6"
add(s,"cond-import-reaction",ie(r,"cond → import → reaction"),.2033,H,4); add(s,"cond-pmi-reaction",ie(r,"cond → pmi → reaction"),.1402,H,4); add(s,"cond-import-pmi-reaction",ie(r,"cond → import → pmi → reaction"),.0488,H,4); add(s,"total",ie(r,"cond → reaction (total)"),.4957,H,4)

# 2 Pollack et al. (2012), economic stress
d <- rd("estress.csv"); p <- list(P("estress","affect"),P("affect","withdraw"),P("estress","withdraw")); i <- "estress → affect → withdraw"
r <- fit(d, c("estress","affect","withdraw"), p, medBootstrap = TRUE, bootSamples = 5000L); s <- "Pollack 2012, Model 4"
add(s,"a",b(r,"estress","affect"),.1729,H,4); add(s,"b",b(r,"affect","withdraw"),.7691,H,4); add(s,"direct",b(r,"estress","withdraw"),-.0768,H,4); add(s,"indirect",ie(r,i),.1330,H,4)
add(s,"indirect CI lower",ie(r,i,"ci_lower"),.0713,H,4,BT); add(s,"indirect CI upper",ie(r,i,"ci_upper"),.2033,H,4,BT)
z <- d; z$estress <- (d$estress-mean(d$estress))/sqrt(mean((d$estress-mean(d$estress))^2)); r <- fit(z, c("estress","affect","withdraw"), p, medBootstrap = TRUE, bootSamples = 5000L); s <- "Pollack 2012, standardized X"
add(s,"a",b(r,"estress","affect"),.246,"Mplus",3); add(s,"SE of a (bootstrap)",b(r,"estress","affect","se"),.057,"Mplus",3,.004); add(s,"direct",b(r,"estress","withdraw"),-.109,"Mplus",3); add(s,"indirect",ie(r,i),.189,"Mplus",3); add(s,"indirect CI lower",ie(r,i,"ci_lower"),.103,"Mplus",3,BT); add(s,"indirect CI upper",ie(r,i,"ci_upper"),.282,"Mplus",3,BT)
r <- fit(d, c("estress","affect","withdraw"), p, controlVars = c("ese","sex","tenure")); s <- "Pollack 2012, with covariates"
add(s,"a",b(r,"estress","affect"),.1593,H,4); add(s,"b",b(r,"affect","withdraw"),.7071,H,4); add(s,"direct",b(r,"estress","withdraw"),-.0935,H,4); add(s,"indirect",ie(r,i),.1127,H,4)
q <- r$regressionsTable$asDF; add(s,"ese → withdraw",q$est[q$from=="ese"&q$to=="withdraw"],-.2121,H,4); add(s,"tenure → affect",q$est[q$from=="tenure"&q$to=="affect"],-.0108,H,4)

# 3 Dating-app survey (N = 650)
d <- as_imported(subset(read.csv(file.path(dir, "fobs.csv")), RsStatus != 3)); s <- "Dating-app survey, with covariates"; r <- fit(d, c("DAuse","PartnerAvail","FOBS"), list(P("DAuse","PartnerAvail"),P("PartnerAvail","FOBS"),P("DAuse","FOBS")), controlVars = c("age","Dummy_Female","RsStatus"))
add(s,"a",b(r,"DAuse","PartnerAvail"),.15,H,2); add(s,"b",b(r,"PartnerAvail","FOBS"),.11,H,2); add(s,"direct",b(r,"DAuse","FOBS"),.14,H,2); add(s,"indirect",ie(r,"DAuse → PartnerAvail → FOBS"),.02,H,2)

# 4 Chapman & Lickel (2016), disaster framing
d <- rd("disaster.csv"); s <- "Chapman 2016, Model 1"
r <- fit(d, c("frame","justify","skeptic"), list(P("frame","justify")), moderations = list(W("frame","justify","skeptic")), modCentering = FALSE); q <- r$regressionsTable$asDF
add(s,"frame",b(r,"frame","justify"),-.5625,H,4); add(s,"skeptic",b(r,"skeptic","justify"),.1051,H,4); add(s,"frame x skeptic",q$est[q$role=="Moderation"],.2012,H,4)
r <- fit(d, c("frame","justify","skeptic"), list(P("skeptic","justify")), moderations = list(W("skeptic","justify","frame")), modCentering = FALSE); q <- r$simpleSlopesTable$asDF; add(s,"slope, frame = 0",q$slope[1],.11,H,2); add(s,"slope, frame = 1",q$slope[2],.31,H,2)
s <- "Chapman 2016, Model 8"; r <- fit(d, c("frame","justify","donate","skeptic"), list(P("frame","justify"),P("justify","donate"),P("frame","donate")), moderations = list(W("frame","justify","skeptic"),W("frame","donate","skeptic")), modCentering = FALSE, medBootstrap = TRUE, bootSamples = 5000L)
add(s,"justify → donate",b(r,"justify","donate"),-.92,H,2); q <- r$regressionsTable$asDF; add(s,"frame x skeptic → donate",q$est[q$role=="Moderation"&q$to=="donate"],.01,H,2)
q <- r$modMedTable$asDF; add(s,"index of moderated mediation",q$imm,-.19,H,2); add(s,"index CI lower",q$ci_lower,-.30,H,2,BT); add(s,"index CI upper",q$ci_upper,-.06,H,2,BT)

# 5 Cole et al. (2008), work teams
d <- rd("teams.csv"); s <- "Cole 2008, Model 14"; r <- fit(d, c("dysfunc","negtone","perform","negexp"), list(P("dysfunc","negtone"),P("negtone","perform"),P("dysfunc","perform")), moderations = list(W("negtone","perform","negexp")), modCentering = FALSE)
add(s,"dysfunc → negtone",b(r,"dysfunc","negtone"),.620,"Mplus",3); add(s,"negtone → perform",b(r,"negtone","perform"),-.436,"Mplus",3); add(s,"dysfunc → perform",b(r,"dysfunc","perform"),.366,"Mplus",3); add(s,"negexp → perform",b(r,"negexp","perform"),-.019,"Mplus",3)
q <- r$regressionsTable$asDF; add(s,"negtone x negexp",q$est[q$role=="Moderation"],-.517,"Mplus",3); add(s,"chi-square",r$fitTable$asDF$chisq,6.425,"Mplus",3); add(s,"df",r$fitTable$asDF$df,2,"Mplus",0); add(s,"index of moderated mediation",r$modMedTable$asDF$imm,-.32,H,2)

# 6 Climate policy survey (N = 815)
d <- rd("glbwarm.csv"); s <- "Climate policy survey, Model 1"; r <- fit(d, c("negemot","govact","age"), list(P("negemot","govact")), controlVars = c("posemot","ideology","sex"), moderations = list(W("negemot","govact","age")), modCentering = FALSE)
q <- r$regressionsTable$asDF; add(s,"negemot",b(r,"negemot","govact"),.120,H,3); add(s,"age",b(r,"age","govact"),-.024,H,3); add(s,"negemot x age",q$est[q$role=="Moderation"],.006,H,3); add(s,"ideology",q$est[q$from=="ideology"],-.212,H,3); add(s,"posemot",q$est[q$from=="posemot"],-.021,H,3)

# 7 Bollen (1989), industrialization and democracy: latent mediation with correlated errors
s <- "Bollen 1989, latent SEM"; cv <- function(a, b) list(i1 = a, i2 = b)
r <- pathweave::pathweave(data = PoliticalDemocracy, factors = list(list(label="ind60",vars=paste0("x",1:3)),list(label="dem60",vars=paste0("y",1:4)),list(label="dem65",vars=paste0("y",5:8))),
    paths = list(P("ind60","dem60"),P("ind60","dem65"),P("dem60","dem65")), covariances = lapply(list(c("y1","y5"),c("y2","y4"),c("y2","y6"),c("y3","y7"),c("y4","y8"),c("y6","y8")), function(k) list(var1=k[1],var2=k[2])))
f <- r$fitTable$asDF; L <- "lavaan tutorial"; add(s,"chi-square",f$chisq,38.125,L,3); add(s,"df",f$df,35,L,0); add(s,"p",f$pvalue,.329,L,3)
add(s,"ind60 → dem60",b(r,"ind60","dem60"),1.483,L,3); add(s,"ind60 → dem65",b(r,"ind60","dem65"),.572,L,3); add(s,"dem60 → dem65",b(r,"dem60","dem65"),.837,L,3)
add(s,"SE, ind60 → dem60",b(r,"ind60","dem60","se"),.399,L,3); add(s,"beta, dem60 → dem65",b(r,"dem60","dem65","std_all"),.885,L,3)

o <- do.call(rbind, out); options(width = 160); print(o); cat(sum(o$ok), "/", nrow(o), "\n"); if (!all(o$ok)) stop("Mismatch")
