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
#'           D: existing female-specific subtopics (female cancers, female-specific conditions,
#'           osteoporosis) as % of WHR. Panel D uses the subtopic dollar split already stored
#'           in whr_topics.rds; it does not add or retag topics.
#' INPUTS   work_dir outputs of 03 and 05
#' OUTPUTS  out_dir/Figure1.{png,pdf}, out_dir/Figure2_v3.{png,pdf},
#'          out_dir/Figure2_v3_panelD.csv (values drawn in panel D)

source("R/00_setup.R")
source("R/topics_whr.R")
FONT <- if (CONFIG$font %in% systemfonts::system_fonts()$family) CONFIG$font else "sans"
RED <- CONFIG$red; INC <- CONFIG$incomplete_year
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
#' Overlapping bar chart: totals (grey, wide) with the WHR part (red, narrow, in front); FY2026 hatched.
bars <- function(y, tot, w, pct, ymax, step, off, legend, name) {
  d <- data.table(FY = y, tot = tot, w = w, pct = pct, inc = y == INC); di <- d[inc == TRUE]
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
    scale_x_continuous(breaks = y, labels = c(paste0("'", substr(head(y, -1), 3, 4)), paste0("'", substr(tail(y, 1), 3, 4), "*")), expand = expansion(add = 0.6)) +
    scale_y_continuous(limits = c(0, ymax), breaks = seq(0, ymax, step), expand = c(0, 0)) +
    labs(x = "Fiscal year", y = "Funding ($ billions)") + theme_min(14) +
    theme(legend.position = c(0.01, 0.99), legend.justification = c(0, 1))
  save_fig(p, name, 7.5, 4.6)
}

# ---- Figure 1: NIH funding bars ------------------------------------------------------------------
Y <- readRDS(work_path("whr", "yearly.rds"))
bars(Y$FY, Y$nih_B, Y$v3_B, Y$v3_pct, 50, 10, 0.6, c("Total NIH funding", "Women's health research"), "Figure1")

# ---- Figure 2: category and subtopic shares of WHR funding ---------------------------------------
T <- readRDS(work_path("topics", "whr_topics.rds")); y <- CONFIG$years
K <- "black"; G <- "grey55"
spA <- list(c("3 Female cancers", "Female cancers", RED, "solid"), c("5 Sex differences / conditions affecting women differently", "Sex differences / affect women differently", K, "solid"),
  c("2 Maternal / pregnancy health", "Maternal / pregnancy health", K, "dashed"), c("6 Violence / social determinants", "Violence / social determinants", G, "solid"),
  c("1 Female-specific conditions", "Female-specific conditions", K, "dotted"), c("4 Female-predominant conditions", "Female-predominant conditions", G, "dashed"),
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
panel <- function(spec, M, den, ylab, tag, gap) {
  d <- rbindlist(lapply(spec, function(s) data.table(FY = y, v = 100 * M[, s[1]] / den, lab = s[2], col = s[3], lt = s[4], hi = FALSE)))
  e <- d[FY == max(y)]; e[, ly := spread(v, gap)]
  # keep every end label inside the panel; spreading can move a label past the line's max
  ymax <- max(max(d$v) * 1.08, max(e$ly) + gap * 0.35)
  ggplot(d, aes(FY, v, group = lab)) +
    annotate("rect", xmin = INC - 0.5, xmax = INC + 0.5, ymin = -Inf, ymax = Inf, fill = "grey92") +
    geom_line(aes(colour = col, linetype = lt, linewidth = col == RED)) +
    geom_text(aes(x = INC + 0.65, y = ly, label = lab), data = e, hjust = 0, colour = "black", size = 13 / .pt, family = FONT) +
    { if (tag == "A") annotate("text", x = INC, y = Inf, label = "FY2026\nincomplete", vjust = -0.2, size = 12 / .pt, colour = "grey35", family = FONT) } +
    scale_colour_identity() + scale_linetype_identity() + scale_linewidth_manual(values = c(`FALSE` = 0.75, `TRUE` = 1.1), guide = "none") +
    scale_x_continuous(breaks = seq(2013, 2025, 2)) +
    scale_y_continuous(limits = c(0, ymax), expand = c(0, 0)) + coord_cartesian(xlim = c(2012.6, 2026.5), expand = FALSE, clip = "off") +
    labs(x = "Fiscal year", y = ylab, tag = tag) + theme_fig(250) +
    annotate("segment", x = 2012.6, xend = INC + 0.5, y = -Inf, yend = -Inf, linewidth = 0.4)
}
#' Panel D. spec rows are existing subtopic columns. A legend identifies every series;
#' direct labels would stack on the many series near the baseline.
panel_d <- function(spec, M, den, ylab, tag) {
  labs <- vapply(spec, `[`, character(1), 2)
  cols <- setNames(vapply(spec, `[`, character(1), 3), labs)
  lts <- setNames(vapply(spec, `[`, character(1), 4), labs)
  d <- rbindlist(lapply(spec, function(s) data.table(FY = y, v = 100 * M[, s[1]] / den, lab = s[2])))
  d[, lab := factor(lab, levels = unique(labs))]
  ggplot(d, aes(FY, v, colour = lab, linetype = lab)) +
    annotate("rect", xmin = INC - 0.5, xmax = INC + 0.5, ymin = -Inf, ymax = Inf, fill = "grey92") +
    geom_line(linewidth = 0.95) +
    scale_colour_manual(values = cols, name = NULL) +
    scale_linetype_manual(values = lts, name = NULL) +
    guides(colour = guide_legend(ncol = 1, byrow = FALSE, override.aes = list(linewidth = 1.15)),
           linetype = guide_legend(ncol = 1, byrow = FALSE)) +
    scale_x_continuous(breaks = seq(2013, 2025, 2)) +
    scale_y_continuous(limits = c(0, max(d$v) * 1.12), breaks = seq(0, 20, 5), expand = c(0, 0)) +
    coord_cartesian(xlim = c(2012.6, 2026.5), expand = FALSE, clip = "off") +
    labs(x = "Fiscal year", y = ylab, tag = tag) + theme_fig(8) +
    theme(legend.position = "right", legend.justification = "top",
          legend.key.width = unit(1.15, "cm"), legend.key.height = unit(0.38, "cm"),
          legend.spacing.y = unit(1.5, "pt"), legend.box.margin = margin(0, 0, 0, 4),
          legend.margin = margin(0, 0, 0, 0)) +
    annotate("segment", x = 2012.6, xend = INC + 0.5, y = -Inf, yend = -Inf, linewidth = 0.4)
}
#' Figure 2: predominant vs profound categories (see 05_topics.R). A: the four categories as % of
#' WHR funding that fiscal year; B: predominant families, % of WHR; C: profound conditions, % of
#' WHR (CVD in red); D: female-specific subtopics already on the subtopic split, % of WHR.
famcol <- function(cols) rowSums(T$fcs[, cols, drop = FALSE])
FAM <- cbind(`Female cancers` = famcol(WHR_TOPICS[group == "3 Female cancers"]$subtopic),
             `Maternal health` = famcol(WHR_TOPICS[group == "2 Maternal / pregnancy health"]$subtopic),
             `Female-specific conditions` = famcol(WHR_TOPICS[group == "1 Female-specific conditions"]$subtopic),
             `Female-predominant conditions` = famcol(intersect(T$PRED, c("Autoimmune (lupus, RA, MS, Sjogren, scleroderma)", "Osteoporosis / bone", "Thyroid", "Migraine / chronic pain / fibromyalgia", "Urinary incontinence / UTI"))))
spA <- list(c("Predominant", "Predominant", K, "solid"), c("Profound", "Profound", RED, "solid"), c("Cross-cutting", "Cross-cutting", G, "solid"), c("Unclassified", "Unclassified", G, "dotted"))
spB <- list(c("Female cancers", "Female cancers", K, "solid"), c("Maternal health", "Maternal health", K, "dashed"),
            c("Female-specific conditions", "Female-specific conditions", K, "dotted"), c("Female-predominant conditions", "Female-predominant conditions", G, "solid"))
spC <- list(c("Cardiovascular disease", "Cardiovascular disease", RED, "solid"), c("Diabetes / obesity", "Diabetes / obesity", G, "solid"),
            c("Depression / anxiety / PTSD / eating disorders", "Depression / anxiety", K, "dashed"), c("Alzheimer's / dementia / cognitive aging", "Alzheimer's / dementia", K, "solid"),
            if ("Osteoporosis / bone" %in% T$PROF) c("Osteoporosis / bone", "Osteoporosis / bone", G, "dashed") else c("Autoimmune (lupus, RA, MS, Sjogren, scleroderma)", "Autoimmune disease", G, "dashed"))
pA <- panel(spA, T$fcat, T$WT, "Share of WHR funding, %", "A", 6)
pB <- panel(spB, FAM, T$WT, "Share of WHR funding, %", "B", 5)
pC <- panel(spC, T$fcs, T$WT, "Share of WHR funding, %", "C", 0.9)
# Existing subtopics only: female cancers (breast and each gynecologic cancer), every
# subtopic in the female-specific group, and osteoporosis. Order is the pipeline group,
# then the FY2025 share within the group. Display labels are shortened; the CSV keeps
# the pipeline subtopic name.
spD <- list(
  c("Breast cancer", "Breast cancer", RED, "solid"),
  c("Ovarian cancer", "Ovarian cancer", K, "dashed"),
  c("Cervical cancer / HPV", "Cervical cancer / HPV", K, "dotted"),
  c("Uterine / endometrial cancer", "Uterine / endometrial cancer", K, "dotdash"),
  c("Gynecologic oncology networks (NRG/GOG) / gyn cancer general", "Gyn. oncology", K, "longdash"),
  c("Infertility / ART / reproductive biology", "Infertility / ART", "grey25", "solid"),
  c("Menopause / ovarian aging / hormone therapy", "Menopause", "grey25", "dashed"),
  c("Vulvovaginal / pelvic floor / gyn conditions", "Vulvovaginal / pelvic", "grey25", "dotted"),
  c("Contraception / family planning / abortion", "Contraception", "grey25", "dotdash"),
  c("Uterine fibroids", "Uterine fibroids", G, "solid"),
  c("Endometriosis / adenomyosis", "Endometriosis", G, "dashed"),
  c("PCOS", "PCOS", G, "dotted"),
  c("Osteoporosis / bone", "Osteoporosis", K, "twodash"))
stopifnot(all(vapply(spD, `[`, character(1), 1) %in% colnames(T$fs)))
pD <- panel_d(spD, T$fs, T$WT, "Share of WHR funding, %", "D")
grp_of <- function(s) { g <- WHR_TOPICS[subtopic == s, group]; if (length(g)) g[[1]] else NA_character_ }
cat_of <- function(s) if (s %in% T$PRED) "Predominant" else if (s %in% T$PROF) "Profound" else "Cross-cutting"
dD <- rbindlist(lapply(spD, function(s) data.table(
  FY = y, subtopic = s[1], topic_group = grp_of(s[1]), category = cat_of(s[1]),
  whr_share_pct = 100 * T$fs[, s[1]] / T$WT)))
fwrite(dD, out_path("Figure2_v3_panelD.csv"))
# four panels stacked vertically using base grid (no extra packages).
# Equal row heights: panel D's legend sits beside the lines, in the same right-hand
# band the other panels use for end labels.
png_pdf <- function(dev, file, ...) { dev(file, ...); grid::grid.newpage(); lay <- grid::grid.layout(4, 1)
  grid::pushViewport(grid::viewport(layout = lay)); for (i in 1:4) print(list(pA, pB, pC, pD)[[i]], vp = grid::viewport(layout.pos.row = i)); dev.off() }
png_pdf(ragg::agg_png, out_path("Figure2_v3.png"), width = 10.6, height = 15.6, units = "in", res = 300)
png_pdf(cairo_pdf, out_path("Figure2_v3.pdf"), width = 10.6, height = 15.6)
say("figures written to ", CONFIG$out_dir)
