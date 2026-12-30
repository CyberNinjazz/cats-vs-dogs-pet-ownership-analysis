#!/usr/bin/env Rscript
# Portfolio adaptation of Shannon Storts' original DAT 301 R Markdown analysis.
# Recreates its descriptive rankings, pairwise scatterplot, and signed gap
# using validated geography-level input and publication-ready static charts.

args <- commandArgs(trailingOnly = TRUE)
input <- if (length(args) >= 1L) args[1] else "data/catsvdogs.csv"
figure_dir <- if (length(args) >= 2L) args[2] else "figures"
output_dir <- if (length(args) >= 3L) args[3] else "outputs"
if (!file.exists(input)) stop("Missing authorized CSV: ", input, call. = FALSE)
if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("Install ggplot2 before running this script.", call. = FALSE)
}
suppressPackageStartupMessages(library(ggplot2))

# Read the file without altering its original column labels.
raw <- read.csv(input, check.names = FALSE, fileEncoding = "UTF-8-BOM",
                stringsAsFactors = FALSE, na.strings = c("", "NA"))
required <- c("Location", "Percentage of households with pets",
              "Percentage of Dog Owners", "Percentage of Cat Owners")
if (!all(required %in% names(raw))) {
  stop("Missing required fields: ", paste(setdiff(required, names(raw)), collapse = ", "),
       call. = FALSE)
}
nonblank <- !is.na(raw$Location) & nzchar(trimws(raw$Location))
pets <- raw[nonblank, required, drop = FALSE]
names(pets) <- c("location", "pets_pct", "dogs_pct", "cats_pct")
pets$location <- trimws(pets$location)
for (col in c("pets_pct", "dogs_pct", "cats_pct")) {
  original <- pets[[col]]
  pets[[col]] <- suppressWarnings(as.numeric(original))
  if (any(!is.finite(pets[[col]]) | pets[[col]] < 0 | pets[[col]] > 100)) {
    stop("Missing, malformed, or out-of-range percentage in ", col, call. = FALSE)
  }
}
if (anyDuplicated(pets$location)) stop("Duplicate geography names.", call. = FALSE)
if (nrow(pets) < 3L) stop("At least three geographic records are required.", call. = FALSE)

# One percentage-point difference per location. Categories overlap; do not sum.
pets$gap <- round(pets$dogs_pct - pets$cats_pct, 8)
pets$leader <- factor(ifelse(pets$gap > 0, "Dogs", ifelse(pets$gap < 0, "Cats", "Tie")),
                      levels = c("Dogs", "Cats", "Tie"))
r <- cor(pets$dogs_pct, pets$cats_pct, method = "pearson")
if (!is.finite(r)) stop("Correlation is undefined.", call. = FALSE)
counts <- table(pets$leader)
# Sensitivity check: D.C. is a district and sits apart from the other points.
without_dc <- pets[pets$location != "District of Columbia", ]
r_without_dc <- if (nrow(without_dc) >= 3L &&
                    nrow(without_dc) < nrow(pets)) {
  cor(without_dc$dogs_pct, without_dc$cats_pct, method = "pearson")
} else NA_real_

top <- head(pets[order(-pets$pets_pct, pets$location), ], 10)
dogs <- head(pets[pets$gap > 0, ][order(-pets$gap[pets$gap > 0],
                                      pets$location[pets$gap > 0]), ], 5)
cats <- head(pets[pets$gap < 0, ][order(pets$gap[pets$gap < 0],
                                      pets$location[pets$gap < 0]), ], 5)
extremes <- rbind(dogs, cats)
extremes$location <- factor(extremes$location,
                            levels = extremes$location[order(extremes$gap, extremes$location)])

dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
palette <- c("Dogs" = "#B95330", "Cats" = "#157C84", "Tie" = "#87939E")
ink <- "#203345"
base <- theme_minimal(base_size = 14) +
  theme(plot.background = element_rect(fill = "white", colour = NA),
        panel.grid.minor = element_blank(),
        panel.grid.major.y = element_blank(),
        plot.title = element_text(face = "bold", colour = ink, size = 20,
                                  margin = margin(b = 5)),
        plot.subtitle = element_text(colour = "#546574", size = 12, margin = margin(b = 14)),
        plot.caption = element_text(colour = "#657480", size = 10, hjust = 0,
                                    margin = margin(t = 12)),
        axis.title = element_text(colour = ink, size = 12),
        axis.text = element_text(colour = ink),
        plot.margin = margin(18, 24, 18, 20))
pct_labels <- function(x) paste0(x, "%")
source_note <- "Source: historical course CSV; survey year and sampling methodology not verified."

p_top <- ggplot(top, aes(x = pets_pct, y = reorder(location, pets_pct))) +
  geom_col(width = 0.68, fill = "#366E9B") +
  geom_text(aes(label = sprintf("%.1f%%", pets_pct)), hjust = -0.16,
            colour = ink, size = 4.4) +
  scale_x_continuous(labels = pct_labels, limits = c(0, 100),
                     breaks = seq(0, 100, 20), expand = expansion(mult = c(0, 0.01))) +
  labs(title = "Where pet ownership is most common",
       subtitle = "Ten highest reported shares of households with any pet",
       x = "Share of households", y = NULL, caption = source_note) + base

p_scatter <- ggplot(pets, aes(x = dogs_pct, y = cats_pct, colour = leader)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", linewidth = 0.7,
              colour = "#8D9AA5") +
  geom_point(size = 3.6, alpha = 0.88, stroke = 0) +
  geom_text(data = pets[pets$location == "District of Columbia", ],
            aes(label = "D.C."), hjust = -0.3, vjust = -0.55,
            colour = "#546574", size = 4, show.legend = FALSE) +
  scale_colour_manual(values = palette, drop = FALSE) +
  scale_x_continuous(labels = pct_labels, breaks = seq(10, 50, 10)) +
  scale_y_continuous(labels = pct_labels, breaks = seq(10, 50, 10)) +
  coord_equal(xlim = range(c(10, 50, pets$dogs_pct, pets$cats_pct)),
              ylim = range(c(10, 50, pets$dogs_pct, pets$cats_pct))) +
  labs(title = "Dog and cat ownership are positively related",
       subtitle = sprintf("One dot per geography (n = %d); Pearson r = %.2f", nrow(pets), r),
       x = "Households with dogs", y = "Households with cats",
       colour = NULL,
       caption = paste("Dashed line = equal ownership rates.", source_note, sep = "\n")) +
  base + theme(panel.grid.major.y = element_line(colour = "#E9EDF0"),
               legend.position = "bottom")

p_gap <- ggplot(extremes, aes(x = gap, y = location, fill = leader)) +
  geom_vline(xintercept = 0, colour = "#647787", linewidth = 0.7) +
  geom_col(width = 0.66) +
  geom_text(aes(label = sprintf("%+.1f", gap),
                hjust = ifelse(gap > 0, -0.18, 1.18)),
            size = 4.2, colour = ink) +
  scale_fill_manual(values = palette, drop = TRUE) +
  scale_x_continuous(limits = c(min(-15, min(extremes$gap) - 3),
                                max(20, max(extremes$gap) + 3)),
                     breaks = seq(-15, 20, 5)) +
  labs(title = "The largest dog–cat ownership gaps",
       subtitle = "Five strongest dog-leading and five strongest cat-leading geographies",
       x = "Dog ownership minus cat ownership (percentage points)", y = NULL,
       fill = NULL, caption = source_note) + base +
  theme(legend.position = "bottom")

ggsave(file.path(figure_dir, "top-pet-ownership.png"), p_top,
       width = 9.5, height = 6.2, dpi = 160, bg = "white")
ggsave(file.path(figure_dir, "dog-cat-relationship.png"), p_scatter,
       width = 9.5, height = 7.0, dpi = 160, bg = "white")
ggsave(file.path(figure_dir, "ownership-gap.png"), p_gap,
       width = 9.5, height = 6.3, dpi = 160, bg = "white")

summary <- c(
  "Pet ownership descriptive analysis",
  sprintf("Usable geography records: %d", nrow(pets)),
  sprintf("Blank location records removed: %d", sum(!nonblank)),
  sprintf("Dogs higher: %d | Cats higher: %d | Tie: %d",
          counts["Dogs"], counts["Cats"], counts["Tie"]),
  sprintf("Mean dog ownership (equal geography weights): %.2f%%", mean(pets$dogs_pct)),
  sprintf("Mean cat ownership (equal geography weights): %.2f%%", mean(pets$cats_pct)),
  sprintf("Pearson correlation: %.6f", r),
  sprintf("Pearson correlation without D.C. (sensitivity check): %.6f", r_without_dc),
  sprintf("Equal-rate geography: %s", paste(pets$location[pets$gap == 0], collapse = ", ")),
  sprintf("Top overall pet ownership: %s (%.1f%%)", top$location[1], top$pets_pct[1]),
  sprintf("Largest positive dog-cat gap: %s (%+.1f pp)",
          paste(pets$location[pets$gap == max(pets$gap)], collapse = ", "), max(pets$gap)),
  sprintf("Largest negative dog-cat gap: %s (%+.1f pp)",
          paste(pets$location[pets$gap == min(pets$gap)], collapse = ", "), min(pets$gap)),
  sprintf("Runtime: %s | ggplot2 %s", R.version.string, packageVersion("ggplot2")),
  "Interpretation: descriptive association only, not household-weighted or causal."
)
writeLines(summary, file.path(output_dir, "summary.txt"))
cat(paste(summary, collapse = "\n"), "\n")
