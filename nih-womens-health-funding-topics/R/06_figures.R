#' 06_figures.R -- the two figures of the report, drawn with ggplot2.
#'
#' Style (all figures): Arial, black and grey, red (#c0392b) only where the published figure
#' uses it, no gridlines, minimal formatting. FY2026 (incomplete) is marked: hatched-look open
#' bars with an asterisk in bar charts, dotted/shaded in line charts.
#' Figure 1  Total NIH funding (grey bars) with WHR funding (red bars, partial tier v3),
#'           labelled with the WHR % of NIH dollars.
#' Figure 2  Four stacked panels. A: predominant / profound / cross-cutting / unclassified
#'           as % of WHR funding; B: predominant families as % of WHR; C: profound conditions
#'           as % of WHR (CVD in red; autoimmune disease in place of osteoporosis under v10);
#'           D: two small multiples of the existing subtopics (female cancers; gynecologic and
#'           reproductive conditions and osteoporosis), each with its own y-axis, as % of WHR.
#'           Panel D uses the subtopic dollar split already stored in whr_topics.rds; it does
#'           not add or retag topics.
#' INPUTS   work_dir outputs of 03 and 05
#' OUTPUTS  out_dir/Figure1.{png,pdf}, out_dir/Figure2_v3.{png,pdf},
#'          out_dir/Figure2_v3_panelD.csv (values drawn in panel D)

source("R/00_setup.R")
source("R/topics_whr.R")
FONT <- if (CONFIG$font %in% systemfonts::system_fonts()$family) CONFIG$font else "sans"
RED <- CONFIG$red
INC_YRS <- if (length(CONFIG$incomplete_years)) CONFIG$incomplete_years else CONFIG$incomplete_year
INC <- max(INC_YRS)
FIG_SERIES <- list()
theme_min <- function(size = 9) theme_classic(base_size = size, base_family = FONT) +
  theme(axis.line = element_line(linewidth = 0.4), axis.ticks = element_line(linewidth = 0.4),
        axis.text = element_text(colour = "black", size = size), legend.text = element_text(size = size), plot.title = element_text(size = size, hjust = 0),
        legend.key.size = unit(0.35, "cm"))

#' Save a ggplot as 300-dpi PNG and vector PDF (no author metadata is written).
save_fig <- function(p, name, w, h) {
  ggsave(out_path(paste0(name, ".png")), p, width = w, height = h, dpi = 300, device = ragg::agg_png)
  ggsave(out_path(paste0(name, ".pdf")), p, width = w, height = h, device = cairo_pdf)
}

#' Overlapping bar chart: totals (grey, wide) with the WHR part (red, narrow, in front).
#' Diagonal hatch segments clipped to rectangles (x0, x1, 0, h), as in the CV Figure 1 (06b);
#' asp converts x to y units so lines look ~45 degrees on this panel.
hatch <- function(x0, x1, h, gap = 0.12, asp = 5.6) {
  out <- list()
  for (i in seq_along(x0)) {
    for (c0 in seq(-h[i] / asp, x1[i] - x0[i], by = gap)) {
      ya <- max(0, -c0 * asp); yb <- min(h[i], (x1[i] - x0[i] - c0) * asp)
      if (yb > ya) out[[length(out) + 1]] <- data.table(x = x0[i] + c0 + ya / asp, y = ya, xend = x0[i] + c0 + yb / asp, yend = yb)
    }
  }
  rbindlist(out)
}
#' Overlapping bar chart: totals (grey, wide) with the WHR part (red, narrow, in front).
#' Incomplete fiscal years are hatched and marked with an asterisk.
bars <- function(y, tot, w, pct, ymax, step, off, legend, name) {
  d <- data.table(FY = y, tot = tot, w = w, pct = pct, inc = y %in% INC_YRS); di <- d[inc == TRUE]
  xlabs <- paste0("'", substr(y, 3, 4)); xlabs[y %in% INC_YRS] <- paste0(xlabs[y %in% INC_YRS], "*")
  p <- ggplot(d) +
    geom_col(aes(FY, tot, fill = "a"), width = 0.7, data = d[inc == FALSE]) +
    geom_col(aes(FY, tot), width = 0.7, data = di, fill = "white", colour = "grey45", linewidth = 0.35) +
    geom_segment(aes(x, y, xend = xend, yend = yend), data = hatch(di$FY - 0.35, di$FY + 0.35, di$tot), colour = "grey55", linewidth = 0.25) +
    geom_col(aes(FY, w, fill = "b"), width = 0.5, data = d[inc == FALSE]) +
    geom_col(aes(FY, w), width = 0.5, data = di, fill = "#e8a59d", colour = RED, linewidth = 0.35) +
    geom_segment(aes(x, y, xend = xend, yend = yend), data = hatch(di$FY - 0.25, di$FY + 0.25, di$w, gap = 0.1), colour = RED, linewidth = 0.25) +
    geom_text(aes(FY, w + off, label = sprintf("%.1f%%", pct)), vjust = 0, colour = RED, size = 12 / .pt, family = FONT, data = d[inc == FALSE]) +
    geom_label(aes(FY, w + off, label = sprintf("%.1f%%", pct)), vjust = 0, colour = RED, size = 12 / .pt, family = FONT, data = di,
               fill = "white", label.size = 0, label.padding = unit(0.04, "lines"), label.r = unit(0, "lines")) +
    scale_fill_manual(values = c(a = "grey85", b = RED), labels = legend, name = NULL) +
    scale_x_continuous(breaks = y, labels = xlabs, expand = expansion(add = 0.6)) +
    scale_y_continuous(limits = c(0, ymax), breaks = seq(0, ymax, step), expand = c(0, 0)) +
    labs(x = "Fiscal year", y = "Funding ($ billions)") + theme_min(14) +
    theme(legend.position = c(0.01, 0.99), legend.justification = c(0, 1))
  save_fig(p, name, if (max(y) > 2026) 8.4 else 7.5, 4.6)
}

# ---- Figure 1: NIH funding bars ------------------------------------------------------------------
Y <- readRDS(work_path("whr", "yearly.rds"))
bars(Y$FY, Y$nih_B, Y$v3_B, Y$v3_pct, 50, 10, 0.6, c("Total NIH funding", "Women's health research"), "Figure1")

# ---- Figure 2: category and subtopic shares of WHR funding ---------------------------------------
T <- readRDS(work_path("topics", "whr_topics.rds")); y <- CONFIG$years
K <- "black"; G <- "grey55"
spA <- list(c("3 Female cancers", "Female cancers", RED, "solid"), c("5 Sex differences / conditions affecting women differently", "Sex differences / affect women differently", K, "solid"),
  c("2 Maternal / pregnancy health", "Maternal / pregnancy health", K, "dashed"), c("6 Violence / social determinants", "Violence / social determinants", G, "solid"),
  c("Gynecologic and reproductive conditions", "Gynecologic and reproductive conditions", K, "dotted"), c("4 Female-predominant conditions", "Female-predominant conditions", G, "dashed"),
  c("7 Other / general women's health", "Other / general women's health", G, "dotted"))
spB <- list(c("Breast cancer", "Breast cancer", RED, "solid"), c("Health equity / social determinants in women", "Health equity / social determinants", K, "solid"),
  c("HIV / STIs in women", "HIV / STIs", G, "solid"), c("Pregnancy cohorts / prenatal exposures (ECHO, nuMoM2b)", "Pregnancy / birth cohorts", G, "dashed"),
  c("Sex-differences biology", "Sex-differences biology", K, "dashed"), c("Postpartum / lactation / breastfeeding", "Postpartum / lactation", K, "dotted"))
#' push end-of-line labels apart so they do not overlap (iterative pairwise spreading)
spread <- function(v, gap) { o <- order(v); s <- v[o]
  for (it in 1:200) for (i in 2:length(s)) if (s[i] - s[i - 1] < gap) { m <- (s[i] + s[i - 1]) / 2; s[i - 1] <- m - gap / 2; s[i] <- m + gap / 2 }
  out <- numeric(length(v)); out[o] <- s; out }
#' Shared Figure 2 theme: Arial, large type, panel letter in the margin (not on the panel),
#' white background, no grid. `right` is the right margin in pt (end labels, or a small
#' pad when a legend occupies that space).
theme_fig <- function(right = 250) theme_min(15) +
  theme(axis.line.x = element_blank(),
        axis.text = element_text(colour = "black", size = 13, family = FONT),
        axis.title = element_text(colour = "black", size = 15, family = FONT),
        axis.title.y = element_text(colour = "black", size = 15, family = FONT, margin = margin(r = 8)),
        axis.title.x = element_text(colour = "black", size = 15, family = FONT, margin = margin(t = 6)),
        plot.margin = margin(16, right, 8, 10),
        plot.tag = element_text(face = "bold", size = 18, colour = "black", family = FONT, margin = margin(r = 14, b = 8, l = 2, t = 0)),
        plot.tag.position = "topleft", plot.tag.location = "margin",
        panel.grid.major = element_blank(), panel.grid.minor = element_blank(),
        panel.background = element_rect(fill = "white", colour = NA),
        plot.background = element_rect(fill = "white", colour = NA),
        legend.background = element_rect(fill = "white", colour = NA),
        legend.box.background = element_rect(fill = "white", colour = NA),
        legend.key = element_rect(fill = "white", colour = NA),
        legend.text = element_text(colour = "black", size = 12.5, family = FONT))
x_breaks <- function(yy) seq(min(yy), max(yy) - (max(yy) - min(yy)) %% 2, by = 2)
x_lim <- function(yy) c(min(yy) - 0.4, max(yy) + 0.5)
inc_label <- function() if (length(INC_YRS) == 1L) sprintf("FY%d\nincomplete", INC_YRS) else sprintf("FY%d-%02d\nincomplete", min(INC_YRS), max(INC_YRS) %% 100)
shade_inc <- function() lapply(INC_YRS, function(iy) annotate("rect", xmin = iy - 0.5, xmax = iy + 0.5, ymin = -Inf, ymax = Inf, fill = "grey92"))
panel <- function(spec, M, den, ylab, tag, gap) {
  d <- rbindlist(lapply(spec, function(s) data.table(FY = y, v = 100 * M[, s[1]] / den, lab = s[2], col = s[3], lt = s[4], hi = FALSE)))
  FIG_SERIES[[length(FIG_SERIES) + 1]] <<- d[, .(panel = tag, FY, series = lab, share_pct = v)]
  e <- d[FY == max(y)]; e[, ly := spread(v, gap)]
  # a partial final year can pile several series on zero; keep those labels inside the scale
  if (any(e$ly <= 0)) {
    ord <- order(e$v); s <- pmax(e$v[ord], gap * 0.25)
    for (it in 1:400) {
      moved <- FALSE
      for (i in 2:length(s)) if (s[i] - s[i - 1] < gap) { s[i] <- s[i - 1] + gap; moved <- TRUE }
      if (!moved) break
    }
    ly2 <- numeric(nrow(e)); ly2[ord] <- s
    set(e, j = "ly", value = ly2)
  }
  # keep every end label inside the panel; spreading can move a label past the line's max
  ymax <- max(max(d$v) * 1.08, max(e$ly) + gap * 0.35)
  ggplot(d, aes(FY, v, group = lab)) +
    shade_inc() +
    geom_line(aes(colour = col, linetype = lt, linewidth = col == RED)) +
    geom_text(aes(x = max(y) + 0.65, y = ly, label = lab), data = e, hjust = 0, colour = "black", size = 13 / .pt, family = FONT) +
    { if (tag == "A") annotate("text", x = mean(INC_YRS), y = Inf, label = inc_label(), vjust = -0.2, size = 12 / .pt, colour = "grey35", family = FONT) } +
    scale_colour_identity() + scale_linetype_identity() + scale_linewidth_manual(values = c(`FALSE` = 0.75, `TRUE` = 1.1), guide = "none") +
    scale_x_continuous(breaks = x_breaks(y)) +
    scale_y_continuous(limits = c(0, ymax), expand = c(0, 0)) + coord_cartesian(xlim = x_lim(y), expand = FALSE, clip = "off") +
    labs(x = "Fiscal year", y = ylab, tag = tag) + theme_fig(if (max(y) > 2026) 320 else 250) +
    annotate("segment", x = min(y) - 0.4, xend = max(y) + 0.5, y = -Inf, yend = -Inf, linewidth = 0.4)
}
#' One facet of panel D. Own y-axis. End labels are repelled with `spread` so they do not
#' overlap. `plot_in` is the line-panel height used to pick that gap. `show_tag` is FALSE on
#' the lower facet; a white letter is still drawn so the left margin matches the facet above.
panel_facet <- function(spec, M, den, ylab, title, plot_in, show_tag) {
  d <- rbindlist(lapply(spec, function(s) data.table(
    FY = y, v = 100 * M[, s[1]] / den, lab = s[2], col = s[3], lt = s[4],
    hi = s[3] == RED || s[2] == "Menopause")))
  e <- d[FY == max(y)]
  ymax0 <- max(d$v) * 1.1
  gap <- max(0.12, (22 / 72) * ymax0 / plot_in)
  FIG_SERIES[[length(FIG_SERIES) + 1]] <<- d[, .(panel = "D", FY, series = lab, share_pct = v)]
  e[, ly := spread(v, gap)]
  if (any(e$ly <= 0)) {
    ord <- order(e$v); s <- pmax(e$v[ord], gap * 0.25)
    for (it in 1:400) {
      moved <- FALSE
      for (i in 2:length(s)) if (s[i] - s[i - 1] < gap) { s[i] <- s[i - 1] + gap; moved <- TRUE }
      if (!moved) break
    }
    ly2 <- numeric(nrow(e)); ly2[ord] <- s
    set(e, j = "ly", value = ly2)
  }
  ymax <- max(ymax0, max(e$ly) + gap * 0.55)
  e[, `:=`(x0 = max(y), x1 = max(y) + 0.5)]
  ggplot(d, aes(FY, v, group = lab)) +
    shade_inc() +
    geom_line(aes(colour = col, linetype = lt, linewidth = hi)) +
    geom_segment(aes(x = x0, y = v, xend = x1, yend = ly, colour = col), data = e[abs(ly - v) > gap * 0.2], linewidth = 0.35, inherit.aes = FALSE) +
    geom_text(aes(x = max(y) + 0.65, y = ly, label = lab), data = e, hjust = 0, colour = "black", size = 13 / .pt, family = FONT) +
    scale_colour_identity() + scale_linetype_identity() +
    scale_linewidth_manual(values = c(`FALSE` = 0.8, `TRUE` = 1.35), guide = "none") +
    scale_x_continuous(breaks = x_breaks(y)) +
    scale_y_continuous(limits = c(0, ymax), expand = c(0, 0)) +
    coord_cartesian(xlim = x_lim(y), expand = FALSE, clip = "off") +
    labs(x = "Fiscal year", y = ylab, title = title, tag = "D") + theme_fig(if (max(y) > 2026) 320 else 250) +
    theme(plot.title = element_text(size = 15, family = FONT, colour = "black", face = "plain", hjust = 0, margin = margin(l = 2, b = 2)),
          plot.tag = element_text(face = "bold", size = 18, family = FONT, colour = if (show_tag) "black" else "white", margin = margin(r = 14, b = 8, l = 2, t = 0))) +
    annotate("segment", x = min(y) - 0.4, xend = max(y) + 0.5, y = -Inf, yend = -Inf, linewidth = 0.4)
}
#' Figure 2: predominant vs profound categories (see 05_topics.R). A: the four categories as % of
#' WHR funding that fiscal year; B: predominant families, % of WHR; C: profound conditions, % of
#' WHR (CVD in red); D: female cancers, and gynecologic and reproductive conditions with osteoporosis,
#' each facet scaled to its own series, % of WHR.
famcol <- function(cols) rowSums(T$fcs[, cols, drop = FALSE])
FAM <- cbind(`Female cancers` = famcol(WHR_TOPICS[group == "3 Female cancers"]$subtopic),
             `Maternal health` = famcol(WHR_TOPICS[group == "2 Maternal / pregnancy health"]$subtopic),
             `Gynecologic and reproductive conditions` = famcol(WHR_TOPICS[group == "Gynecologic and reproductive conditions"]$subtopic),
             `Female-predominant conditions` = famcol(intersect(T$PRED, c("Autoimmune (lupus, RA, MS, Sjogren, scleroderma)", "Osteoporosis / bone", "Thyroid", "Migraine / chronic pain / fibromyalgia", "Urinary incontinence / UTI"))))
spA <- list(c("Predominant", "Predominant", K, "solid"), c("Profound", "Profound", RED, "solid"), c("Cross-cutting", "Cross-cutting", G, "solid"), c("Unclassified", "Unclassified", G, "dotted"))
spB <- list(c("Female cancers", "Female cancers", K, "solid"), c("Maternal health", "Maternal health", K, "dashed"),
            c("Gynecologic and reproductive conditions", "Gynecologic and reproductive conditions", K, "dotted"), c("Female-predominant conditions", "Female-predominant conditions", G, "solid"))
spC <- list(c("Cardiovascular disease", "Cardiovascular disease", RED, "solid"), c("Diabetes / obesity", "Diabetes / obesity", G, "solid"),
            c("Depression / anxiety / PTSD / eating disorders", "Depression / anxiety", K, "dashed"), c("Alzheimer's / dementia / cognitive aging", "Alzheimer's / dementia", K, "solid"),
            if ("Osteoporosis / bone" %in% T$PROF) c("Osteoporosis / bone", "Osteoporosis / bone", G, "dashed") else c("Autoimmune (lupus, RA, MS, Sjogren, scleroderma)", "Autoimmune disease", G, "dashed"))
pA <- panel(spA, T$fcat, T$WT, "Share of WHR funding, %", "A", 6)
pB <- panel(spB, FAM, T$WT, "Share of WHR funding, %", "B", 5)
pC <- panel(spC, T$fcs, T$WT, "Share of WHR funding, %", "C", 0.9)
# Panel D small multiples. Same subtopic dollars as before (T$fs / T$WT). Breast is red;
# menopause is the darker solid line. Osteoporosis shares the gynecologic and reproductive scale.
# plot_in is the line-panel height inside each facet viewport, for label spacing only.
spD_can <- list(
  c("Ovarian cancer", "Ovarian", K, "dashed"),
  c("Cervical cancer / HPV", "Cervical/HPV", K, "dotted"),
  c("Uterine / endometrial cancer", "Uterine/endometrial", G, "dotdash"),
  c("Gynecologic oncology networks (NRG/GOG) / gyn cancer general", "Gyn oncology (general)", G, "dashed"),
  c("Breast cancer", "Breast", RED, "solid"))
spD_fs <- list(
  c("Infertility / ART / reproductive biology", "Infertility/ART", K, "dashed"),
  c("Vulvovaginal / pelvic floor / gyn conditions", "Vulvovaginal/pelvic floor", G, "twodash"),
  c("Contraception / family planning / abortion", "Contraception", K, "dotted"),
  c("Uterine fibroids", "Fibroids", G, "dashed"),
  c("Endometriosis / adenomyosis", "Endometriosis", K, "dotdash"),
  c("PCOS", "PCOS", G, "dotted"),
  c("Osteoporosis / bone", "Osteoporosis", "grey30", "longdash"),
  c("Menopause / ovarian aging / hormone therapy", "Menopause", K, "solid"))
stopifnot(all(vapply(c(spD_can, spD_fs), `[`, character(1), 1) %in% colnames(T$fs)))
pD1 <- panel_facet(spD_can, T$fs, T$WT, "Share of WHR funding, %", "Female cancers", 2.84, TRUE)
pD2 <- panel_facet(spD_fs, T$fs, T$WT, "Share of WHR funding, %", "Gynecologic and reproductive conditions and osteoporosis", 3.14, FALSE)
# CSV keeps pipeline subtopic names and the same shares. Row order is the previous order.
spD_csv <- list(
  c("Breast cancer"), c("Ovarian cancer"), c("Cervical cancer / HPV"), c("Uterine / endometrial cancer"),
  c("Gynecologic oncology networks (NRG/GOG) / gyn cancer general"),
  c("Infertility / ART / reproductive biology"), c("Menopause / ovarian aging / hormone therapy"),
  c("Vulvovaginal / pelvic floor / gyn conditions"), c("Contraception / family planning / abortion"),
  c("Uterine fibroids"), c("Endometriosis / adenomyosis"), c("PCOS"), c("Osteoporosis / bone"))
grp_of <- function(s) { g <- WHR_TOPICS[subtopic == s, group]; if (length(g)) g[[1]] else NA_character_ }
cat_of <- function(s) if (s %in% T$PRED) "Predominant" else if (s %in% T$PROF) "Profound" else "Cross-cutting"
dD <- rbindlist(lapply(spD_csv, function(s) data.table(
  FY = y, subtopic = s[1], topic_group = grp_of(s[1]), category = cat_of(s[1]),
  whr_share_pct = 100 * T$fs[, s[1]] / T$WT)))
fwrite(dD, out_path("Figure2_v3_panelD.csv"))
# A–C keep the previous 3.9 in row height. Panel D is two facets under that block.
row_h <- c(3.9, 3.9, 3.9, 4.25, 4.55)
png_pdf <- function(dev, file, ...) { dev(file, ...); grid::grid.newpage()
  lay <- grid::grid.layout(5, 1, heights = grid::unit(row_h, "in"))
  grid::pushViewport(grid::viewport(layout = lay))
  for (i in seq_along(list(pA, pB, pC, pD1, pD2))) print(list(pA, pB, pC, pD1, pD2)[[i]], vp = grid::viewport(layout.pos.row = i))
  dev.off() }
fig_w <- 10.6
png_pdf(ragg::agg_png, out_path("Figure2_v3.png"), width = fig_w, height = sum(row_h), units = "in", res = 300)
png_pdf(cairo_pdf, out_path("Figure2_v3.pdf"), width = fig_w, height = sum(row_h))
fwrite(data.table(FY = Y$FY, nih_projects = Y$nih_projects, nih_B = Y$nih_B, whr_n = Y$v3_n, whr_B = Y$v3_B, whr_pct = Y$v3_pct,
                  incomplete = Y$FY %in% INC_YRS), out_path("figure1_values.csv"))
fwrite(rbindlist(FIG_SERIES), out_path("figure2_values.csv"))
say("figures written to ", CONFIG$out_dir)
