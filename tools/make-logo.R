# Run from the package root: Rscript tools/make-logo-light-veins.R
# Or, from that root in an R session: source("tools/make-logo-light-veins.R")
# Writes man/figures/logo-light-veins.png. Only base/recommended R packages are used.
#
# Ink blue & bronze, using the large left-hand leaf in the reference photo.
# All artwork is drawn here; no fonts or image assets are downloaded.
# The curves depict an ILLUSTRATIVE distribution, not a fitted dataset:
# H ~ lognormal(log(0.35), 0.43), M(t | H) = 2^(-t / H).
# Thus the lower density is exactly the distribution of time to half mass.
# Ribbon edges are pointwise 5th/95th percentiles; the heavy curve is E[M(t)].
# Its half-mass crossing is generally NOT E[H], because averaging and
# inversion do not commute. The middle dot intentionally marks that crossing.

# These are the appearance settings most likely to change.
output <- "man/figures/logo.png"
photo_weight <- .9
leaf_x_offset <- -.27
background <- "#142B3C"
bronze <- "#CD885A"
ink <- "#465861"
ivory <- "#FFF7E6"
interval <- "#B5D8E0"

# A sampled cubic Bezier segment, reused for the stem and veins.
bezier <- function(start, control1, control2, end) {
  u <- seq(0, 1, length.out = 60)
  outer((1 - u)^3, start) +
    outer(3 * (1 - u)^2 * u, control1) +
    outer(3 * (1 - u) * u^2, control2) +
    outer(u^3, end)
}

# Blend the photo contour with the user's drawing, matching anatomical
# landmarks before interpolation so corresponding lobes stay aligned.
# See tools/artwork/ATTRIBUTION.md for the source and artwork license.
outline <- read.csv("tools/artwork/leaf-outline-photo.csv")
hand_outline <- read.csv("tools/artwork/leaf-outline.csv")
petiole <- c(377, 336)
terminal_notch <- c(149, 415)
axis <- terminal_notch - petiole
rotation <- -pi / 2 - atan2(axis[2], axis[1])
place_leaf <- function(p) {
  p <- sweep(p, 2, petiole)
  cbind(-.08 + .0025 * (p[, 1] * cos(rotation) - p[, 2] * sin(rotation)),
        -.24 - .0025 * (p[, 1] * sin(rotation) + p[, 2] * cos(rotation)))
}
align_outline <- function(points, landmarks) {
  points <- as.matrix(points)
  points <- points[c(TRUE, rowSums(diff(points)^2) > 0), , drop = FALSE]
  if (sum((points[1, ] - points[nrow(points), ])^2) < 1e-10) {
    points <- points[-nrow(points), , drop = FALSE]
  }
  indices <- apply(landmarks, 1, function(p) {
    which.min(rowSums(sweep(points, 2, p)^2))
  })
  arcs <- vector("list", length(indices))
  for (i in seq_along(indices)) {
    start <- indices[i]
    end <- indices[if (i == length(indices)) 1 else i + 1]
    rows <- if (end > start) start:end else c(start:nrow(points), seq_len(end))
    arc <- points[rows, , drop = FALSE]
    distance <- c(0, cumsum(sqrt(rowSums(diff(arc)^2))))
    at <- seq(0, tail(distance, 1), length.out = 61)[-61]
    arcs[[i]] <- cbind(approx(distance, arc[, 1], xout = at)$y,
                       approx(distance, arc[, 2], xout = at)$y)
  }
  do.call(rbind, arcs)
}

photo <- align_outline(outline, rbind(
  c(377, 336), c(208, 205), c(201, 227), c(111, 217), c(150, 290),
  c(19, 347), c(149, 415), c(139, 535), c(252, 498), c(276, 584),
  c(322, 533), c(331, 548)
))
hand <- align_outline(hand_outline, rbind(
  c(295, 128), c(145, 6), c(123, 32), c(72, 27), c(99, 80),
  c(6, 125), c(99, 194), c(83, 274), c(189, 256), c(198, 318),
  c(242, 283), c(249, 296)
))
hand <- sweep(hand, 2, c(295, 128))
hand_rotation <- -pi / 2 - atan2(194 - 128, 99 - 295)
hand <- cbind(-.08 + .0031 * (hand[, 1] * cos(hand_rotation) - hand[, 2] * sin(hand_rotation)),
               -.24 - .0031 * (hand[, 1] * sin(hand_rotation) + hand[, 2] * cos(hand_rotation)))
stopifnot(photo_weight >= 0, photo_weight <= 1)
leaf <- photo_weight * place_leaf(photo) + (1 - photo_weight) * hand

# Round only the six convex lobe tips; preserve the intervening notches.
# Each cap replaces about 0.018 units of contour on either side of its tip.
# Work backwards so earlier landmark indices remain unchanged.
for (tip in rev(1 + 60 * c(1, 3, 5, 7, 9, 11))) {
  before <- tip
  distance <- 0
  while (distance < .018 && before > 1) {
    distance <- distance + sqrt(sum((leaf[before, ] - leaf[before - 1, ])^2))
    before <- before - 1
  }
  after <- tip
  distance <- 0
  while (distance < .018 && after < nrow(leaf)) {
    distance <- distance + sqrt(sum((leaf[after + 1, ] - leaf[after, ])^2))
    after <- after + 1
  }
  start <- leaf[before, ]
  end <- leaf[after, ]
  cap <- bezier(start, start + (leaf[tip, ] - start) * 2 / 3,
                end + (leaf[tip, ] - end) * 2 / 3, end)
  leaf <- rbind(leaf[seq_len(before - 1), ], cap,
                 leaf[(after + 1):nrow(leaf), ])
}

# A tapered filled vein, avoiding blunt stroke ends or heavy branch joins.
# Widths are half-widths, in the same coordinates as the leaf.
draw_taper <- function(path, from, to, col) {
  tangent <- rbind(path[2, ] - path[1, ],
                   path[3:nrow(path), ] - path[1:(nrow(path) - 2), ],
                   path[nrow(path), ] - path[nrow(path) - 1, ])
  normal <- cbind(-tangent[, 2], tangent[, 1]) / sqrt(rowSums(tangent^2))
  width <- seq(from, to, length.out = nrow(path))
  left <- path + normal * width
  right <- path - normal * width
  polygon(rbind(left, right[nrow(right):1, ]), col = col, border = NA)
}

# The same time coordinates place the curves, crossing dots and density.
times <- seq(0, .78, length.out = 600)
time_x <- function(t) -.4 + 1.52 * t
mass_y <- function(m) -.32 + .86 * m
half_mass_times <- qlnorm(c(.05, .95), log(.35), .43)
lower_mass <- 2^(-times / half_mass_times[1])
upper_mass <- 2^(-times / half_mass_times[2])

# Deterministic midpoint quadrature in probability space, no random seed
# or stochastic sampling needed. This is the mean of the curve distribution.
half_lives <- qlnorm((seq_len(6000) - .5) / 6000, log(.35), .43)
expected_mass <- function(t) mean(2^(-t / half_lives))
mean_mass <- vapply(times, expected_mass, numeric(1))
mean_crossing <- uniroot(function(t) expected_mass(t) - .5,
                         c(0, max(times)), tol = 1e-12)$root
crossings <- c(half_mass_times[1], mean_crossing, half_mass_times[2])
crossing_x <- time_x(crossings)
crossing_y <- mass_y(.5)

density_times <- seq(0, .82, length.out = 600)
density <- dlnorm(density_times, log(.35), .43)
density_x <- time_x(density_times)
density_y <- -.48 + .19 * density / max(density)
connector_y <- approx(density_times, density_y, xout = crossings)$y

dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
png(output, width = 1800, height = 2080, res = 600, bg = "transparent",
    type = if (capabilities("cairo")) "cairo" else getOption("bitmapType"))
par(mar = rep(0, 4), xaxs = "i", yaxs = "i", lend = "round", ljoin = "round")
plot.new()
plot.window(xlim = c(-.93, .93), ylim = c(-1.075, 1.075), asp = 1)

theta <- seq(pi / 2, 5 * pi / 2, length.out = 7)
polygon(cos(theta), sin(theta), col = background, border = bronze, lwd = 5)

# Shift the leaf, stem and venation together; the midvein stays straight.
leaf[, 1] <- leaf[, 1] + leaf_x_offset
polygon(leaf, col = bronze, border = NA)
base <- as.numeric(place_leaf(matrix(petiole, nrow = 1))) + c(leaf_x_offset, 0)
notch <- as.numeric(place_leaf(matrix(terminal_notch, nrow = 1))) + c(leaf_x_offset, 0)
stem <- bezier(base, base + c(0, -.04),
               base + c(-.015, -.11), base + c(-.025, -.16))

# Continue the midvein smoothly through the petiole, tapering toward its end.
draw_taper(stem, .009, .0025, ink)
midrib <- cbind(rep(base[1], 60),
                 seq(base[2], notch[2] - .007, length.out = 60))

# Primary branches point into actual lobes, not the previous generic outline.
tips <- place_leaf(rbind(
  c(214, 220), c(329, 531),
  c(137, 238), c(281, 558),
  c(150, 290), c(252, 498),
  c(43, 351), c(153, 514)
))
tips[, 1] <- tips[, 1] + leaf_x_offset
anchors <- c(.15, .15, .37, .37, 0.62, 0.62, .85, .85)

for (i in seq_len(nrow(tips))) {
  root <- midrib[round(1 + anchors[i] * (nrow(midrib) - 1)), ]
  tip <- tips[i, ]
  if (i %in% 5:6) tip <- root + .75 * (tip - root)
  delta <- tip - root

  branch <- bezier(
    root,
    root + c(delta[1] * .22, delta[2] * .12),
    root + c(delta[1] * .72, delta[2] * .45),
    tip
  )

  draw_taper(
    branch,
    if (i %in% 5:6) .0015 else if (i >= 7) .0022 else .003,
    if (i %in% 5:6) .0002 else .0004,
    if (i %in% 5:6) adjustcolor(ink, alpha.f = .55) else ink
  )
}
draw_taper(midrib, .009, .004, ink)

# The band is a real alpha overlay: leaf colour and veins remain visible.
x <- time_x(times)
polygon(c(x, rev(x)), c(mass_y(lower_mass), rev(mass_y(upper_mass))),
        col = adjustcolor(interval, alpha.f = .35), border = NA)
lines(x, mass_y(lower_mass), col = ivory, lwd = 1.2)
lines(x, mass_y(upper_mass), col = ivory, lwd = 1.2)
lines(x, mass_y(mean_mass), col = ivory, lwd = 3.2)

# Dots use explicit positions instead of device-dependent dotted linetypes.
# Horizontal dots reach the upper-CI intersection, with no right overshoot.
points(seq(time_x(0), crossing_x[3], length.out = 39),
       rep(crossing_y, 39), pch = 16, cex = .27, col = ivory)
for (i in seq_along(crossing_x)) {
  yy <- seq(crossing_y, connector_y[i],
            length.out = max(3, round((crossing_y - connector_y[i]) / .034)))
  points(rep(crossing_x[i], length(yy)), yy, pch = 16, cex = .27, col = ivory)
}

# These are genuine quantiles of the half-life distribution, not a hand-drawn
# bell curve. Connectors meet its outline at the corresponding time values.
polygon(c(density_x, rev(density_x)),
        c(density_y, rep(-.48, length(density_y))),
        col = adjustcolor(interval, alpha.f = .55), border = NA)
lines(density_x, density_y, col = ivory, lwd = 2.2)
segments(density_x[1], -.48, tail(density_x, 1), -.48, col = ivory, lwd = 2.4)
points(crossing_x, rep(crossing_y, 3), pch = 21, bg = ivory,
       col = background, lwd = 1.3, cex = 1.15)

text(0, -.65, "litterbayes", family = "sans", font = 2,
     cex = 1.75, col = ivory)
invisible(dev.off())
message("Wrote ", normalizePath(output, winslash = "/"))
