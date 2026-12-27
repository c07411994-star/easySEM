# Smoke test run by build-jmo.yml inside jamovi's own bundled R, against the built .jmo.
# Library paths are set for this session only, as jamovi does, so PSOCK workers must be told about them.
args <- commandArgs(trailingOnly = TRUE)
.libPaths(c(args, .libPaths()))
Sys.unsetenv("R_LIBS")
suppressMessages(library(pathweave))
cat("lavaan", as.character(packageVersion("lavaan")), "|", R.version.string, "| cores", parallel::detectCores(), "\n")

d <- utils::read.csv("data/amos_demo.csv")
cn <- c("\u58d3\u529b", "\u6eff\u610f", "\u96e2\u8077", "\u8ce6\u80fd") # Chinese column names
for (i in 1:4) d[[cn[i]]] <- d[[c("s1", "e1", "p1", "w1")[i]]]

check <- function(vars) {
    # do.call: the generated wrapper treats a bare symbol in obsVars as a column name
    r <- do.call(pathweave::pathweave, list(
        data = d, obsVars = vars,
        paths = list(
            list(from = vars[1], to = vars[2], label = ""),
            list(from = vars[2], to = vars[3], label = ""),
            list(from = vars[1], to = vars[3], label = "")
        ),
        moderations = list(list(predictor = vars[1], outcome = vars[3], moderator = vars[4])),
        # covPairs has no YAML default, so the generated wrapper requires it
        covPairs = list(),
        medBootstrap = TRUE, bootSamples = 200L, slopesSigOnly = FALSE
    ))
    info <- gsub("<[^>]+>", " ", r$modelInfo$content)
    cat(regmatches(info, regexpr("SE / CI:.{0,120}", info)), "\n")
    stopifnot(grepl("Bootstrap (B = 200", info, fixed = TRUE), !grepl("Bootstrap failed|fell back", info))
    stopifnot(all(is.finite(r$indirectTable$asDF$ci_lower)), r$simpleSlopesTable$rowCount == 3L)
}
check(c("s1", "e1", "p1", "w1"))
check(cn)
cat("[OK] Smoke test passed.\n")
