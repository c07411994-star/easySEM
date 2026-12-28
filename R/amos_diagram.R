# ==============================================================================
# pathweave: Pure R Grid AMOS-Style Path Diagram Renderer
# Draws iconic AMOS diagrams (ovals for latents, rectangles for observed,
# small e/d circles for residuals, straight regression/loading arrows,
# curved double-headed covariance arcs, R^2 badges, and estimate labels)
# with zero external plotting dependencies beyond base R `grid`.
# ==============================================================================

#' Format p-value into significance stars
amos_sig_stars <- function(p) {
    if (is.null(p) || is.na(p)) return("")
    if (p < 0.001) return("***")
    if (p < 0.01)  return("**")
    if (p < 0.05)  return("*")
    ""
}

#' Format a path estimate label according to user display mode
amos_fmt_est <- function(est, std_val, pval, mode = "std", show_sig = TRUE) {
    if (identical(mode, "none")) return("")
    stars <- if (isTRUE(show_sig)) amos_sig_stars(pval) else ""
    fmt_num <- function(v) {
        if (is.null(v) || is.na(v)) return("")
        sprintf("%.2f", v)
    }
    if (identical(mode, "std")) {
        s <- fmt_num(std_val)
        if (!nzchar(s)) s <- fmt_num(est)
        return(paste0(s, stars))
    }
    if (identical(mode, "unstd")) {
        return(paste0(fmt_num(est), stars))
    }
    if (identical(mode, "both")) {
        s1 <- fmt_num(std_val)
        s2 <- fmt_num(est)
        if (nzchar(s1) && nzchar(s2)) {
            return(paste0(s1, " (", s2, ")", stars))
        }
        return(paste0(if (nzchar(s1)) s1 else s2, stars))
    }
    ""
}

#' Get color palette for AMOS diagram themes
amos_get_palette <- function(theme_name = "amos") {
    if (identical(theme_name, "modern")) {
        return(list(
            bg = "#FFFFFF",
            latent_fill = "#E8F1FB",
            latent_border = "#1D4E89",
            obs_fill = "#F8FAFC",
            obs_border = "#334155",
            err_fill = "#FFFBEB",
            err_border = "#92400E",
            arrow_col = "#1E293B",
            cov_col = "#2563EB",
            text_col = "#0F172A",
            label_bg = "#FFFFFF",
            r2_col = "#1D4E89",
            footer_col = "#475569"
        ))
    }
    if (identical(theme_name, "bw")) {
        return(list(
            bg = "#FFFFFF",
            latent_fill = "#F3F4F6",
            latent_border = "#111827",
            obs_fill = "#FFFFFF",
            obs_border = "#111827",
            err_fill = "#FFFFFF",
            err_border = "#4B5563",
            arrow_col = "#111827",
            cov_col = "#374151",
            text_col = "#000000",
            label_bg = "#FFFFFF",
            r2_col = "#111827",
            footer_col = "#374151"
        ))
    }
    # Default: Classic AMOS
    list(
        bg = "#FFFFFF",
        latent_fill = "#FFFFFF",
        latent_border = "#000000",
        obs_fill = "#FFFFFF",
        obs_border = "#000000",
        err_fill = "#FFFFFF",
        err_border = "#222222",
        arrow_col = "#000000",
        cov_col = "#000000",
        text_col = "#000000",
        label_bg = "#FFFFFF",
        r2_col = "#0B5394",
        footer_col = "#333333"
    )
}

#' Compute topological layer for each structural node (0 = exogenous, 1+ = endogenous)
amos_compute_layers <- function(struct_nodes, reg_df) {
    layers <- stats::setNames(rep(0L, length(struct_nodes)), struct_nodes)
    if (is.null(reg_df) || nrow(reg_df) == 0L) return(layers)

    # Relax longest path up to |V| iterations (handles DAGs cleanly and stops on cycles)
    max_iter <- max(1L, length(struct_nodes))
    for (iter in seq_len(max_iter)) {
        changed <- FALSE
        for (i in seq_len(nrow(reg_df))) {
            u <- reg_df$rhs[i]
            v <- reg_df$lhs[i]
            if (u %in% names(layers) && v %in% names(layers)) {
                if (layers[[v]] < layers[[u]] + 1L) {
                    layers[[v]] <- min(layers[[u]] + 1L, max_iter)
                    changed <- TRUE
                }
            }
        }
        if (!changed) break
    }
    layers
}

# ------------------------------------------------------------------------------
# Geometry helpers. All coordinates are inches on a canvas sized to the model.
# ------------------------------------------------------------------------------

#' Approximate text width in inches (no graphics device needed, so size can be set before drawing)
amos_text_w <- function(txt, pt, bold = FALSE) {
    max(nchar(txt, type = "width"), 0) * pt * (if (bold) 0.60 else 0.55) / 72
}

#' Wrap a label into at most `max_lines` lines of about `width` characters
amos_wrap_label <- function(txt, width = 13L, max_lines = 3L) {
    txt <- trimws(as.character(txt))
    if (nchar(txt, type = "width") <= width) return(txt)
    tokens <- strsplit(gsub("([ _.-])", "\\1\u0001", txt), "\u0001", fixed = TRUE)[[1L]]
    # Keep the multiplication sign with the word before it
    k <- 2L
    while (k <= length(tokens)) {
        if (trimws(tokens[k]) == "\u00d7") {
            tokens[k - 1L] <- paste0(tokens[k - 1L], tokens[k]); tokens <- tokens[-k]
        } else k <- k + 1L
    }
    pieces <- unlist(lapply(tokens, function(tk) {
        if (nchar(trimws(tk), type = "width") <= width + 2L) return(tk)
        ch <- strsplit(tk, "")[[1L]]
        unname(vapply(split(ch, (cumsum(nchar(ch, type = "width")) - 1L) %/% width), paste, character(1), collapse = ""))
    }))
    lines <- character(0)
    for (pc in pieces) {
        n <- length(lines)
        if (n > 0L && nchar(trimws(paste0(lines[n], pc)), type = "width") <= width) {
            lines[n] <- paste0(lines[n], pc)
        } else lines <- c(lines, pc)
    }
    if (length(lines) > max_lines) {
        lines <- lines[seq_len(max_lines)]
        lines[max_lines] <- paste0(substr(trimws(lines[max_lines]), 1L, width - 1L), "\u2026")
    }
    trimws(lines)
}

#' Point where the ray from a node's centre towards (tx, ty) leaves the node
amos_clip_point <- function(nd, tx, ty) {
    dx <- tx - nd$x; dy <- ty - nd$y
    if (abs(dx) + abs(dy) < 1e-9) return(c(nd$x, nd$y))
    t_val <- if (identical(nd$shape, "ellipse")) {
        1 / sqrt((dx / nd$rx)^2 + (dy / nd$ry)^2)
    } else {
        min(if (dx != 0) nd$rx / abs(dx) else Inf, if (dy != 0) nd$ry / abs(dy) else Inf)
    }
    c(nd$x + dx * t_val, nd$y + dy * t_val)
}

#' Curve between two nodes; `bend` is the sideways offset of the control point (0 = straight)
amos_edge_curve <- function(n1, n2, bend = 0, n = 41L) {
    dx <- n2$x - n1$x; dy <- n2$y - n1$y
    len <- max(sqrt(dx^2 + dy^2), 1e-6)
    cx <- (n1$x + n2$x) / 2 - dy / len * bend
    cy <- (n1$y + n2$y) / 2 + dx / len * bend
    p1 <- amos_clip_point(n1, cx, cy); p2 <- amos_clip_point(n2, cx, cy)
    t <- seq(0, 1, length.out = n)
    list(x = (1 - t)^2 * p1[1L] + 2 * (1 - t) * t * cx + t^2 * p2[1L],
         y = (1 - t)^2 * p1[2L] + 2 * (1 - t) * t * cy + t^2 * p2[2L])
}

#' Number of times polyline `a` crosses polyline `b`
amos_n_cross <- function(a, b) {
    if (max(a$x) < min(b$x) || max(b$x) < min(a$x) || max(a$y) < min(b$y) || max(b$y) < min(a$y)) return(0L)
    na <- length(a$x); nb <- length(b$x)
    ax <- a$x[-na]; ay <- a$y[-na]; ux <- diff(a$x); uy <- diff(a$y)
    bx <- b$x[-nb]; by <- b$y[-nb]; vx <- diff(b$x); vy <- diff(b$y)
    den <- outer(ux, vy) - outer(uy, vx)
    dx <- outer(ax, bx, function(p, q) q - p); dy <- outer(ay, by, function(p, q) q - p)
    s <- (dx * rep(vy, each = na - 1L) - dy * rep(vx, each = na - 1L)) / den
    t <- (dx * uy - dy * ux) / den
    sum(is.finite(s) & is.finite(t) & s >= 0 & s < 1 & t >= 0 & t < 1)
}

#' Does a polyline pass through a box (centre x, y; half sizes rx, ry)?
amos_hits_box <- function(ln, x, y, rx, ry, pad = 0.05) {
    any(abs(ln$x - x) < rx + pad & abs(ln$y - y) < ry + pad)
}

#' Arrange the model: positions of all structural nodes and their indicators
#'
#' Positions use a main axis (direction of the paths) and a cross axis, so that the same
#' code serves left-to-right and top-to-bottom diagrams. The order within each layer and the
#' alignment of the layers are chosen to minimise crossings and lines running through nodes.
amos_layout_nodes <- function(nodes, layers, ind_by, edges, is_tb, has_err, lab_w = 0.5) {
    em <- vapply(nodes, function(z) if (is_tb) z$ry else z$rx, numeric(1))
    ec <- vapply(nodes, function(z) if (is_tb) z$rx else z$ry, numeric(1))
    L <- max(layers)
    err <- if (has_err) 0.48 else 0.08
    g_ind <- 0.13                                  # between indicators
    g_load <- if (is_tb) 0.80 else lab_w + 0.42    # indicator to latent
    g_layer <- if (is_tb) 0.95 else lab_w + 0.75   # latent to latent
    endo <- unique(edges$to)
    nm <- names(layers)

    info <- lapply(stats::setNames(nm, nm), function(v) {
        inds <- ind_by[[v]]; k <- length(inds)
        mid <- layers[[v]] > 0L && layers[[v]] < L
        ie_m <- if (k) max(em[inds]) else 0; ie_c <- if (k) max(ec[inds]) else 0
        d_sp <- if (has_err && v %in% endo) 0.42 else 0
        if (k && mid) {
            row_m <- (seq_len(k) - (k + 1) / 2) * (2 * ie_m + g_ind)
            off <- ec[[v]] + (if (is_tb) lab_w + 0.42 else 0.80) + ie_c
            list(k = k, mid = TRUE, half_m = max(em[[v]], max(row_m) + ie_m), size = ec[[v]] + d_sp + off + ie_c + err,
                 base = ec[[v]] + d_sp, row_m = row_m, off = off, ie_m = ie_m)
        } else {
            sp <- if (k) (seq_len(k) - (k + 1) / 2) * (2 * ie_c + g_ind) else 0
            half <- max(ec[[v]] + d_sp, if (k) max(sp) + ie_c else 0)
            list(k = k, mid = FALSE, half_m = em[[v]], size = 2 * half, base = half, sp = sp, ie_m = ie_m)
        }
    })

    # Main-axis position of each layer
    lay_nodes <- lapply(0:L, function(l) nm[layers == l])
    # Layers with a single node get equal bands, so that aligned layers are exactly level
    one <- unlist(Filter(function(v) length(v) == 1L && !(info[[v]]$mid), lay_nodes))
    if (length(one)) {
        half1 <- max(vapply(info[one], `[[`, numeric(1), "base"))
        for (v in one) { info[[v]]$base <- half1; info[[v]]$size <- 2 * half1 }
    }
    lay_em <- vapply(lay_nodes, function(v) max(em[v]), numeric(1))
    lay_half <- vapply(lay_nodes, function(v) max(vapply(info[v], `[[`, numeric(1), "half_m")), numeric(1))
    lay_m <- numeric(L + 1L)
    if (L > 0L) for (l in seq_len(L)) {
        lay_m[l + 1L] <- lay_m[l] + max(lay_em[l] + g_layer + lay_em[l + 1L],
                                        lay_half[l] + 0.30 + lay_em[l + 1L], lay_em[l] + 0.30 + lay_half[l + 1L])
        if (l >= 2L) lay_m[l + 1L] <- max(lay_m[l + 1L], lay_m[l] + lay_half[l] + 0.30 + lay_half[l + 1L] * (l < L))
    }

    g_band <- if (is_tb) lab_w + 0.30 else 0.45
    lay_T <- vapply(lay_nodes, function(v) sum(vapply(info[v], `[[`, numeric(1), "size")) + g_band * (length(v) - 1L), numeric(1))
    skip <- nrow(edges) > 0L && any(abs(layers[edges$to] - layers[edges$from]) >= 2L)
    H <- max(lay_T, if (skip) max(lay_T[-c(1L, L + 1L)]) + 1.6 else 0)

    place <- function(cfg) {
        m <- c0 <- stats::setNames(numeric(length(nm)), nm); up <- stats::setNames(rep(TRUE, length(nm)), nm)
        for (l in seq_along(lay_nodes)) {
            v <- cfg$ord[[l]]; n <- length(v)
            top <- switch(cfg$al[l], top = H, center = (H + lay_T[l]) / 2, bottom = lay_T[l])
            for (i in seq_len(n)) {
                z <- info[[v[i]]]
                is_up <- if (n == 1L) cfg$al[l] != "bottom" else i <= ceiling(n / 2)
                up[[v[i]]] <- is_up
                c0[[v[i]]] <- if (is_up && z$mid) top - z$size + z$base else top - z$base
                m[[v[i]]] <- lay_m[l]
                top <- top - z$size - g_band
            }
        }
        list(m = m, c = c0, up = up)
    }
    ind_pos <- function(pos) {
        out_v <- out_p <- character(0); mm <- cc <- numeric(0)
        for (v in nm) {
            z <- info[[v]]; if (!z$k) next
            if (z$mid) { mi <- pos$m[[v]] + z$row_m; ci <- pos$c[[v]] + (if (pos$up[[v]]) 1 else -1) * z$off
            } else {
                sgn <- if (layers[[v]] == 0L) -1 else 1
                mi <- pos$m[[v]] + sgn * (lay_em[layers[[v]] + 1L] + g_load + z$ie_m); ci <- pos$c[[v]] - z$sp
            }
            out_v <- c(out_v, ind_by[[v]]); out_p <- c(out_p, rep(v, z$k))
            mm <- c(mm, rep_len(mi, z$k)); cc <- c(cc, rep_len(ci, z$k))
        }
        list(name = out_v, parent = out_p, m = mm, c = cc)
    }
    cost <- function(cfg) {
        pos <- place(cfg); ip <- ind_pos(pos)
        am <- c(pos$m, stats::setNames(ip$m, ip$name)); ac <- c(pos$c, stats::setNames(ip$c, ip$name))
        fr <- c(edges$from, ip$parent); to <- c(edges$to, ip$name); ne <- length(fr); nr <- nrow(edges)
        if (ne == 0L || nr == 0L) return(0)
        x1 <- am[fr]; y1 <- ac[fr]; dx <- am[to] - x1; dy <- ac[to] - y1
        tt <- seq(0.05, 0.95, length.out = 15L)
        hit <- 0
        for (e in seq_len(nr)) {
            px <- x1[e] + tt * dx[e]; py <- y1[e] + tt * dy[e]
            oth <- setdiff(names(am), c(fr[e], to[e]))
            if (length(oth)) hit <- hit + sum(colSums(abs(outer(px, am[oth], `-`)) < rep(em[oth] + 0.08, each = 15L) &
                                                      abs(outer(py, ac[oth], `-`)) < rep(ec[oth] + 0.08, each = 15L)) > 0)
        }
        a <- seq_len(nr)
        den <- outer(dx[a], dy) - outer(dy[a], dx)
        ex <- outer(x1[a], x1, function(p, q) q - p); ey <- outer(y1[a], y1, function(p, q) q - p)
        s <- (ex * rep(dy, each = nr) - ey * rep(dx, each = nr)) / den; t <- (ex * dy[a] - ey * dx[a]) / den
        shared <- outer(fr[a], fr, "==") | outer(fr[a], to, "==") | outer(to[a], fr, "==") | outer(to[a], to, "==")
        x <- is.finite(s) & is.finite(t) & s > 0 & s < 1 & t > 0 & t < 1 & !shared
        10 * hit + 3 * sum(x) / (1 + (ne == nr)) + 0.12 * sum(abs(dy[a])) +
            0.9 * sum(abs(dy[a])[abs(layers[to[a]] - layers[fr[a]]) >= 2L])  + # keep X and Y level
            0.3 * sum(cfg$al[-c(1L, length(cfg$al))] != "top")                               # mediator above
    }

    perms <- function(v) if (length(v) <= 1L) list(v) else
        do.call(c, lapply(seq_along(v), function(i) lapply(perms(v[-i]), function(p) c(v[i], p))))
    best <- NULL; best_cost <- Inf
    starts <- list(rep("center", L + 1L))
    if (L >= 2L) starts[[2L]] <- c("bottom", rep("top", L - 1L), "bottom")
    for (al0 in starts) {
        cfg <- list(ord = lay_nodes, al = al0); cur <- cost(cfg)
        for (sweep in 1:4) {
            before <- cur
            for (l in seq_len(L + 1L)) {
                v <- cfg$ord[[l]]
                cand <- if (length(v) <= 4L) perms(v) else c(list(v), lapply(seq_len(length(v) - 1L), function(i) {
                    w <- v; w[c(i, i + 1L)] <- w[c(i + 1L, i)]; w }))
                for (o in cand) for (al in if (H - lay_T[l] > 0.05) c("center", "top", "bottom") else cfg$al[l]) {
                    try_cfg <- cfg; try_cfg$ord[[l]] <- o; try_cfg$al[l] <- al
                    cc <- cost(try_cfg)
                    if (cc < cur - 1e-6) { cur <- cc; cfg <- try_cfg }
                }
            }
            if (cur > before - 1e-6) break
        }
        if (cur < best_cost) { best <- cfg; best_cost <- cur }
    }
    pos <- place(best); ip <- ind_pos(pos)

    # Outward direction for error circles
    side <- vapply(seq_along(ip$name), function(i) {
        p <- ip$parent[i]
        if (info[[p]]$mid) (if (pos$up[[p]]) "c+" else "c-") else if (layers[[p]] == 0L) "m-" else "m+"
    }, character(1))
    to_xy <- function(m, c0) if (is_tb) list(x = -c0, y = -m) else list(x = m, y = c0)
    dir_xy <- list("c+" = to_xy(0, 1), "c-" = to_xy(0, -1), "m+" = to_xy(1, 0), "m-" = to_xy(-1, 0))
    all_n <- c(nm, ip$name); xy <- to_xy(c(unname(pos$m), ip$m), c(unname(pos$c), ip$c))
    for (i in seq_along(all_n)) {
        z <- nodes[[all_n[i]]]; z$x <- xy$x[i]; z$y <- xy$y[i]
        if (i > length(nm)) z$out <- dir_xy[[side[i - length(nm)]]]
        nodes[[all_n[i]]] <- z
    }
    nodes[all_n]
}

#' Build the complete drawing (nodes, curves, labels) for a diagram state
#'
#' @return NULL if there is nothing to draw, otherwise list(width, height, nodes, edges, labels, errors, ...)
amos_diagram_scene <- function(state) {
    opts <- state$opts
    if (is.null(opts$dashNonSig)) opts$dashNonSig <- TRUE
    pe <- state$pe
    if (is.null(pe) || nrow(pe) == 0L) return(NULL)

    ctrl_cols <- as.character(unlist(state$control_cols))
    var_labels <- as.list(state$control_labels)
    for (k in names(state$var_labels)) var_labels[[k]] <- state$var_labels[[k]]
    controls_hidden <- length(ctrl_cols) > 0L && !isTRUE(opts$showControls)
    if (controls_hidden) pe <- pe[!(pe$lhs %in% ctrl_cols | pe$rhs %in% ctrl_cols), , drop = FALSE]

    load_df <- pe[pe$op == "=~", , drop = FALSE]
    reg_df  <- pe[pe$op == "~", , drop = FALSE]
    cov_df  <- pe[pe$op == "~~" & pe$lhs != pe$rhs, , drop = FALSE]
    latents <- unique(load_df$lhs)
    indicators <- setdiff(unique(load_df$rhs), latents)
    so_df <- load_df[load_df$rhs %in% latents, , drop = FALSE]
    # An item that is also used in a structural path is placed as a structural node
    reg_nodes <- unique(c(reg_df$rhs, reg_df$lhs))
    struct_nodes <- unique(c(latents, setdiff(reg_nodes, latents)))
    if (length(struct_nodes) == 0L) struct_nodes <- unique(c(cov_df$lhs, cov_df$rhs))
    if (length(struct_nodes) == 0L) return(NULL)
    indicators <- setdiff(indicators, struct_nodes)

    layer_edges <- rbind(reg_df[, c("lhs", "rhs"), drop = FALSE],
                         data.frame(lhs = so_df$rhs, rhs = so_df$lhs, stringsAsFactors = FALSE))
    layers <- amos_compute_layers(struct_nodes, layer_edges)
    layers[] <- match(layers, sort(unique(layers))) - 1L
    endo_struct <- unique(c(reg_df$lhs, load_df$rhs[load_df$rhs %in% struct_nodes]))
    ind_by <- list(); used <- character(0)
    for (lv in latents) {
        ind_by[[lv]] <- setdiff(unique(load_df$rhs[load_df$lhs == lv]), c(struct_nodes, used))
        used <- c(used, ind_by[[lv]])
    }

    is_tb <- identical(opts$layout, "tb")
    has_err <- isTRUE(opts$showErrors)
    r2 <- if (isTRUE(opts$showR2)) state$r2 else NULL

    # --- Nodes sized to their text; R2 is written inside the node ---
    make_node <- function(v) {
        lat <- v %in% latents; ind <- v %in% indicators
        nm <- if (!is.null(var_labels[[v]])) as.character(var_labels[[v]]) else sub("^Mod_(.+)_x_(.+)$", "\\1 \u00d7 \\2", v)
        pt <- if (lat) 11 else 9.5
        lines <- amos_wrap_label(nm, width = if (lat) 14L else 12L)
        r2_txt <- if (v %in% names(r2) && is.finite(r2[[v]])) sprintf("R\u00b2 = %.2f", r2[[v]]) else ""
        tw <- max(vapply(lines, amos_text_w, numeric(1), pt = pt, bold = lat), if (nzchar(r2_txt)) amos_text_w(r2_txt, 8.5) else 0)
        th <- length(lines) * pt * 1.18 / 72 + if (nzchar(r2_txt)) 0.145 else 0
        list(name = v, lines = lines, pt = pt, r2 = r2_txt, th = th, shape = if (lat) "ellipse" else "rect",
             kind = if (lat) "latent" else if (ind) "indicator" else "observed",
             rx = if (lat) max(0.72, tw / 2 * 1.32) else max(if (ind) 0.40 else 0.55, tw / 2 + 0.09),
             ry = if (lat) max(0.36, th / 2 * 1.45) else max(0.17, th / 2 + 0.06))
    }
    all_nodes <- c(struct_nodes, indicators)
    nodes <- lapply(stats::setNames(all_nodes, all_nodes), make_node)
    for (kd in c("latent", "indicator", "observed")) {
        same <- names(nodes)[vapply(nodes, function(z) z$kind == kd, logical(1))]
        if (length(same)) {
            mx <- max(vapply(nodes[same], `[[`, numeric(1), "rx")); my <- max(vapply(nodes[same], `[[`, numeric(1), "ry"))
            for (v in same) { nodes[[v]]$ry <- my; if (kd != "indicator" || is_tb) nodes[[v]]$rx <- mx }
        }
    }
    for (lv in latents) if (length(ind_by[[lv]])) {
        mx <- max(vapply(nodes[ind_by[[lv]]], `[[`, numeric(1), "rx")); for (v in ind_by[[lv]]) nodes[[v]]$rx <- mx
    }

    s_edges <- data.frame(from = layer_edges$rhs, to = layer_edges$lhs, stringsAsFactors = FALSE)
    s_edges <- s_edges[s_edges$from %in% struct_nodes & s_edges$to %in% struct_nodes, , drop = FALSE]
    lab_txt <- vapply(seq_len(nrow(pe)), function(i) amos_fmt_est(pe$est[i], pe$std.all[i], pe$pvalue[i], opts$estimates, opts$showSig), character(1))
    lab_w <- max(0.4, vapply(lab_txt[pe$op == "=~" | pe$op == "~" | pe$lhs != pe$rhs], amos_text_w, numeric(1), pt = 9, bold = TRUE))
    nodes <- amos_layout_nodes(nodes, layers, ind_by, s_edges, is_tb, has_err, lab_w)

    # --- Error circles of indicators ---
    err_r <- 0.155
    errors <- list(); e_i <- 0L; d_i <- 0L
    add_err <- function(v, dx, dy, lbl) {
        nd <- nodes[[v]]; b <- amos_clip_point(nd, nd$x + dx, nd$y + dy)
        ln <- sqrt(dx^2 + dy^2); g <- 0.18 + err_r
        list(name = paste0("err:", v), of = v, lbl = lbl, x = b[1L] + dx / ln * g, y = b[2L] + dy / ln * g,
             rx = err_r, ry = err_r, shape = "ellipse", bx = b[1L], by = b[2L])
    }
    if (has_err) for (v in indicators) {
        e_i <- e_i + 1L; errors[[v]] <- add_err(v, nodes[[v]]$out$x, nodes[[v]]$out$y, paste0("e", e_i))
    }

    # --- Curves ---
    boxes <- function() c(unname(nodes), unname(errors))
    edges <- list()
    fixed <- function(skip) Filter(function(e) !any(e$ends %in% skip), edges)
    pick_curve <- function(n1, n2, ends, bends, w_bend, w_cross) {
        best <- NULL; bc <- Inf
        obst <- Filter(function(z) !(z$name %in% c(n1$name, n2$name)), boxes()); oth <- fixed(character(0))
        for (b in bends) {
            cv <- amos_edge_curve(n1, n2, b)
            hit <- sum(vapply(obst, function(z) amos_hits_box(cv, z$x, z$y, z$rx, z$ry), logical(1)))
            cost <- 30 * hit + w_bend * abs(b)
            if (cost < bc) cost <- cost + w_cross * sum(vapply(oth, function(e) amos_n_cross(cv, e), integer(1)))
            if (cost < bc) { bc <- cost; best <- cv }
        }
        best
    }
    lty_of <- function(p) if (isTRUE(opts$dashNonSig) && !is.na(p) && p >= 0.05) "dashed" else "solid"
    add_edge <- function(cv, row, ends, type) {
        edges[[length(edges) + 1L]] <<- c(cv, list(
            ends = ends, type = type, lty = lty_of(row$pvalue),
            label = amos_fmt_est(row$est, row$std.all, row$pvalue, opts$estimates, opts$showSig)
        ))
    }
    for (i in seq_len(nrow(load_df))) {
        a <- load_df$lhs[i]; b <- load_df$rhs[i]
        if (!(b %in% struct_nodes)) add_edge(amos_edge_curve(nodes[[a]], nodes[[b]]), load_df[i, ], c(a, b), "loading")
    }
    bends <- c(0, as.vector(rbind(c(.4, .8, 1.2, 1.7, 2.3, 3), -c(.4, .8, 1.2, 1.7, 2.3, 3))))
    st <- rbind(data.frame(from = reg_df$rhs, to = reg_df$lhs, reg_df[, c("est", "pvalue", "std.all")], stringsAsFactors = FALSE),
                data.frame(from = so_df$lhs, to = so_df$rhs, so_df[, c("est", "pvalue", "std.all")], stringsAsFactors = FALSE),
                { cr <- load_df[load_df$rhs %in% setdiff(struct_nodes, latents), , drop = FALSE]
                  data.frame(from = cr$lhs, to = cr$rhs, cr[, c("est", "pvalue", "std.all")], stringsAsFactors = FALSE) })
    st <- st[st$from != st$to, , drop = FALSE]
    if (nrow(st) > 0L) for (i in order(abs(layers[st$to] - layers[st$from]))) {
        a <- st$from[i]; b <- st$to[i]
        rev_edge <- any(st$from == b & st$to == a)
        cv <- pick_curve(nodes[[a]], nodes[[b]], c(a, b), if (rev_edge) c(.4, .8, 1.2) else bends, 0.8, 1)
        add_edge(cv, st[i, ], c(a, b), "path")
    }
    if (nrow(cov_df) > 0L) {
        cov_df <- cov_df[cov_df$lhs %in% names(nodes) & cov_df$rhs %in% names(nodes), , drop = FALSE]
        dist <- vapply(seq_len(nrow(cov_df)), function(i) {
            a <- nodes[[cov_df$lhs[i]]]; b <- nodes[[cov_df$rhs[i]]]; sqrt((a$x - b$x)^2 + (a$y - b$y)^2)
        }, numeric(1))
        for (i in order(dist)) {
            a <- cov_df$lhs[i]; b <- cov_df$rhs[i]
            n1 <- if (!is.null(errors[[a]])) errors[[a]] else nodes[[a]]
            n2 <- if (!is.null(errors[[b]])) errors[[b]] else nodes[[b]]
            cv <- pick_curve(n1, n2, c(a, b), as.vector(rbind(-c(.3, .6, 1, 1.5, 2, 2.6, 3.3, 4.2, 5.2, 6.5, 8), c(.3, .6, 1, 1.5, 2, 2.6, 3.3, 4.2, 5.2, 6.5, 8))), 0.5, 1)
            add_edge(cv, cov_df[i, ], c(a, b), "cov")
        }
    }

    # --- Disturbances of structural nodes: the free direction with the fewest conflicts ---
    if (has_err) for (v in struct_nodes) if (v %in% endo_struct) {
        lat <- nodes[[v]]$kind == "latent"
        if (lat) d_i <- d_i + 1L else e_i <- e_i + 1L
        lbl <- if (lat) paste0("d", d_i) else paste0("e", e_i)
        best <- NULL; bc <- Inf
        for (ang in c(90, 270, 60, 120, 240, 300, 0, 180, 30, 150, 210, 330) * pi / 180) {
            cand <- add_err(v, cos(ang), sin(ang), lbl)
            ln <- list(x = seq(cand$bx, cand$x, length.out = 8L), y = seq(cand$by, cand$y, length.out = 8L))
            cost <- 5 * sum(vapply(edges, function(e) amos_hits_box(e, cand$x, cand$y, err_r, err_r, 0.05), logical(1))) +
                3 * sum(vapply(edges, function(e) amos_n_cross(ln, e), integer(1))) +
                20 * sum(vapply(boxes(), function(z) z$name != v && abs(z$x - cand$x) < z$rx + err_r + .05 && abs(z$y - cand$y) < z$ry + err_r + .05, logical(1)))
            if (cost < bc - 1e-9) { bc <- cost; best <- cand }
        }
        errors[[v]] <- best
    }

    # --- Labels: the spot along each line with the least overlap ---
    labels <- list(); lab_h <- 0.155
    bx <- boxes()
    err_ln <- lapply(unname(errors), function(z) list(x = seq(z$bx, z$x, length.out = 8L), y = seq(z$by, z$y, length.out = 8L)))
    for (i in order(match(vapply(edges, `[[`, character(1), "type"), c("path", "cov", "loading")))) {
        e <- edges[[i]]; if (!nzchar(e$label)) next
        hw <- amos_text_w(e$label, 9, TRUE) / 2 + 0.03; hh <- lab_h / 2
        best <- NULL; bc <- Inf
        for (k in 6:36) {
            x <- e$x[k]; y <- e$y[k]
            ov <- function(z, p) max(0, z$rx + hw + p - abs(z$x - x)) * max(0, z$ry + hh + p - abs(z$y - y))
            cost <- 200 * sum(vapply(bx, ov, numeric(1), p = 0.03)) + 200 * sum(vapply(labels, ov, numeric(1), p = 0.03)) +
                0.05 * abs(k - 21)
            if (cost < bc) cost <- cost + 1.5 * sum(vapply(c(edges[-i], err_ln), function(o) amos_hits_box(o, x, y, hw, hh, 0.02), logical(1)))
            if (cost < bc) { bc <- cost; best <- list(x = x, y = y, rx = hw, ry = hh, txt = e$label) }
        }
        labels[[length(labels) + 1L]] <- best
    }

    # --- Title, footer, canvas size ---
    title <- "Path Diagram"
    if (!is.null(state$group_label) && nzchar(state$group_label)) title <- paste0(title, " \u2014 Group: ", state$group_label)
    title <- paste0(title, " (", switch(opts$estimates, std = "Standardized Estimates", unstd = "Unstandardized Estimates",
        both = "Standardized (Unstandardized) Estimates", none = "Model Specification"), ")")
    legend <- c(
        if (controls_hidden && length(state$control_orig)) paste0("Controls (hidden): ", paste(unlist(state$control_orig), collapse = ", ")),
        if (isTRUE(opts$showSig) && !identical(opts$estimates, "none")) "* p < .05, ** p < .01, *** p < .001",
        if (isTRUE(opts$dashNonSig) && !identical(opts$estimates, "none")) "Dashed = non-significant (p \u2265 .05)"
    )
    footer <- c(if (!is.null(state$fit_badge) && nzchar(state$fit_badge)) state$fit_badge, if (length(legend)) paste(legend, collapse = "  |  "))
    footer <- unlist(lapply(footer, function(z) strwrap(z, 120L)))
    items <- c(boxes(), labels)
    rng <- function(k, r) range(unlist(lapply(items, function(z) z[[k]] + c(-1, 1) * z[[r]])), unlist(lapply(edges, `[[`, k)))
    xr <- rng("x", "rx"); yr <- rng("y", "ry")
    need <- max(amos_text_w(title, 12, TRUE), vapply(footer, amos_text_w, numeric(1), pt = 9)) + 0.4
    W <- max(diff(xr) + 0.5, need); top <- 0.55; bot <- 0.30 + 0.19 * length(footer)
    H <- diff(yr) + top + bot
    sx <- (W - diff(xr)) / 2 - xr[1L]; sy <- bot - yr[1L]
    mv <- function(z) { z$x <- z$x + sx; z$y <- z$y + sy; if (!is.null(z$bx)) { z$bx <- z$bx + sx; z$by <- z$by + sy }; z }
    list(width = W, height = H, nodes = lapply(nodes, mv), errors = lapply(errors, mv), edges = lapply(edges, mv),
         labels = lapply(labels, mv), title = title, footer = footer)
}

#' Image size in pixels (72 per inch) that shows the diagram without shrinking the text too much
amos_diagram_size <- function(scene, max_width = 900) {
    if (is.null(scene)) return(c(820, 200))
    s <- min(1, max_width / (scene$width * 72))
    ceiling(c(scene$width, scene$height) * 72 * s)
}

#' Count overlaps in a scene (used by the tests)
amos_scene_overlaps <- function(scene) {
    ov <- function(a, b) !(!is.null(a$of) && identical(a$of, b$name)) && !(!is.null(b$of) && identical(b$of, a$name)) &&
         abs(a$x - b$x) < a$rx + b$rx - 0.01 && abs(a$y - b$y) < a$ry + b$ry - 0.01
    pairs <- function(z) if (length(z) < 2L) 0L else sum(utils::combn(length(z), 2L, function(i) ov(z[[i[1L]]], z[[i[2L]]])))
    bx <- c(unname(scene$nodes), unname(scene$errors))
    c(boxes = pairs(bx), labels = pairs(scene$labels),
      label_box = sum(vapply(scene$labels, function(l) sum(vapply(bx, ov, logical(1), b = l)), numeric(1))),
      line_box = sum(vapply(scene$edges, function(e) sum(vapply(unname(scene$nodes), function(z)
          !(z$name %in% e$ends) && amos_hits_box(e, z$x, z$y, z$rx, z$ry, 0), logical(1))), numeric(1))))
}

#' Draw the path diagram from a prepared diagram state
#'
#' @param state List containing:
#'   - pe: parameterEstimates data.frame (filtered to selected group)
#'   - r2: named numeric vector of R^2 values (for selected group)
#'   - fit_badge: character summary string for footer
#'   - group_label: optional character group title
#'   - opts: list(estimates, layout, theme, showErrors, showR2, showSig, dashNonSig)
amos_render_diagram <- function(state) {
    grid::grid.newpage()
    pal <- amos_get_palette(state$opts$theme)
    grid::grid.rect(gp = grid::gpar(fill = pal$bg, col = NA))
    sc <- amos_diagram_scene(state)
    if (is.null(sc)) {
        grid::grid.text("Define at least one latent factor or structural path to display the path diagram.",
                        gp = grid::gpar(col = pal$footer_col, fontsize = 11))
        return(invisible(NULL))
    }
    dev_w <- grid::convertWidth(grid::unit(1, "npc"), "inches", valueOnly = TRUE)
    dev_h <- grid::convertHeight(grid::unit(1, "npc"), "inches", valueOnly = TRUE)
    k <- min(dev_w / sc$width, dev_h / sc$height)
    grid::pushViewport(grid::viewport(width = grid::unit(sc$width * k, "inches"), height = grid::unit(sc$height * k, "inches"),
                                      xscale = c(0, sc$width), yscale = c(0, sc$height)))
    on.exit(grid::popViewport(), add = TRUE)
    u <- function(v) grid::unit(v, "native")
    txt <- function(s, x, y, pt, col, face = "plain") grid::grid.text(s, u(x), u(y), gp = grid::gpar(fontsize = pt * k, col = col, fontface = face))
    lines <- function(x, y, col, lwd, lty = "solid", ends = "last", len = 0.10) grid::grid.lines(u(x), u(y),
        arrow = grid::arrow(ends = ends, type = "closed", angle = 20, length = grid::unit(len * k, "inches")),
        gp = grid::gpar(col = col, fill = col, lwd = lwd * k, lty = lty, linejoin = "mitre"))
    shape <- function(z, fill, border, lwd) {
        gp <- grid::gpar(fill = fill, col = border, lwd = lwd * k)
        if (identical(z$shape, "ellipse")) {
            th <- seq(0, 2 * pi, length.out = 72L)
            grid::grid.polygon(u(z$x + z$rx * cos(th)), u(z$y + z$ry * sin(th)), gp = gp)
        } else grid::grid.rect(u(z$x), u(z$y), u(2 * z$rx), u(2 * z$ry), gp = gp)
    }

    for (tp in c("loading", "cov", "path")) for (e in sc$edges) if (e$type == tp) {
        lines(e$x, e$y, if (tp == "cov") pal$cov_col else pal$arrow_col, c(loading = 1.1, cov = 1.1, path = 1.7)[[tp]],
              e$lty, if (tp == "cov") "both" else "last", if (tp == "path") 0.13 else 0.095)
    }
    for (z in sc$errors) {
        lines(c(z$x, z$bx), c(z$y, z$by), pal$err_border, 0.9, len = 0.07)
        shape(z, pal$err_fill, pal$err_border, 1)
        txt(z$lbl, z$x, z$y, 7.5, pal$err_border)
    }
    for (l in sc$labels) grid::grid.rect(u(l$x), u(l$y), u(2 * l$rx), u(2 * l$ry), gp = grid::gpar(fill = pal$label_bg, col = NA))
    for (l in sc$labels) txt(l$txt, l$x, l$y, 9, pal$text_col, "bold")
    for (z in sc$nodes) {
        lat <- identical(z$kind, "latent")
        shape(z, if (lat) pal$latent_fill else pal$obs_fill, if (lat) pal$latent_border else pal$obs_border, if (lat) 1.7 else 1.3)
        lh <- z$pt * 1.18 / 72; y <- z$y + z$th / 2 - lh / 2
        for (s in z$lines) { txt(s, z$x, y, z$pt, pal$text_col, if (lat) "bold" else "plain"); y <- y - lh }
        if (nzchar(z$r2)) txt(z$r2, z$x, z$y - z$th / 2 + 0.06, 8.5, pal$r2_col)
    }
    txt(sc$title, sc$width / 2, sc$height - 0.24, 12, pal$text_col, "bold")
    for (i in seq_along(sc$footer)) txt(sc$footer[i], sc$width / 2, 0.10 + 0.19 * (length(sc$footer) - i) + 0.04, 9, pal$footer_col)
    invisible(TRUE)
}
