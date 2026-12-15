# Sanity checks for the within-person / monitoring analyses (Fig. 5d-e; Table S12e, S12f, S12h)
# Run in the R session after knitting analysis/MASLD_bile_acid_fibrosis_analysis.Rmd (needs: wz, fl, Z, BA_FIB from the v19-additions chunk).
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(pROC) })

# ---- 0. Rebuild the first/last pairs with dates, so every check uses the same participants ------------------------
pairs <- wz |> filter(is.finite(ba)) |> group_by(person) |> filter(n() >= 2) |> arrange(visit_date, .by_group = TRUE) |>
  summarise(first_id = first(SampleID), last_id = last(SampleID),
            first_visit = first(visit_date), last_visit = last(visit_date),
            first_vdate = first(vcte_date), last_vdate = last(vcte_date),
            gap_first = first(vcte_gap_days), gap_last = last(vcte_gap_days),
            lsm0 = first(vcte), lsm1 = last(vcte), ba0 = first(ba), ba1 = last(ba),
            alt0 = first(alt), alt1 = last(alt), .groups = "drop") |>
  inner_join(fl, by = "person")
p_lsm <- pairs |> filter(is.finite(ratio_lsm), is.finite(d_ba))
cat("Pairs with FibroScan at first and last sample:", nrow(p_lsm), "(expected 221)\n")

# ---- 1. Concurrency: how far was FibroScan from each plasma sample? (up to 365 days allowed) -------------------------
print(summary(abs(c(p_lsm$gap_first, p_lsm$gap_last))))
cat("FibroScan > 90 days from plasma at either visit:", sum(abs(p_lsm$gap_first) > 90 | abs(p_lsm$gap_last) > 90, na.rm = TRUE), "\n")
# The same FibroScan used for both samples would make the stiffness change 0 by construction
cat("Same FibroScan date at first and last sample:", sum(p_lsm$first_vdate == p_lsm$last_vdate, na.rm = TRUE), "\n")
cat("Exactly zero stiffness change:", sum(p_lsm$lsm0 == p_lsm$lsm1, na.rm = TRUE), "\n")

# ---- 2. Interval between samples and drift in the score ---------------------------------------------------------------
print(summary(p_lsm$years))
cat("Mean change in score (all pairs):", round(mean(p_lsm$d_ba), 3), "\n")
print(summary(lm(d_ba ~ years, data = p_lsm))$coefficients["years", ])   # drift with time/storage?

# ---- 3. Main model, then with the interval, baseline values, and without influential pairs -------------------------
m0 <- lm(d_ba ~ d_lsm_z + age + sex + bmi0 + d_bmi, data = p_lsm)
m1 <- update(m0, . ~ . + years)                                       # interval
m2 <- update(m0, . ~ . + ba0 + log(lsm0))                             # baseline values (regression to the mean)
m3 <- MASS::rlm(d_ba ~ d_lsm_z + age + sex + bmi0 + d_bmi, data = p_lsm)  # robust to outliers
cooks <- cooks.distance(m0); m4 <- update(m0, data = p_lsm[cooks < 4 / nrow(p_lsm), ])
rbind(main = coef(m0)["d_lsm_z"], interval = coef(m1)["d_lsm_z"], baseline = coef(m2)["d_lsm_z"],
      robust = coef(m3)["d_lsm_z"], no_influential = coef(m4)["d_lsm_z"])   # expected main 0.27; others similar

# ---- 4. Is the association symmetric? (separate slopes for rises and falls in stiffness) -----------------------------
p_lsm <- p_lsm |> mutate(d_up = pmax(d_lsm_z, 0), d_down = pmin(d_lsm_z, 0))
print(summary(lm(d_ba ~ d_up + d_down + age + sex + bmi0 + d_bmi, data = p_lsm))$coefficients[c("d_up", "d_down"), ])
# if d_up >> d_down, the score follows rises but not falls -> relevant to "treatment response"

# ---- 5. Reproduce Table S12f and S12h ---------------------------------------------------------------------------------
p_lsm <- p_lsm |> mutate(dir = case_when(ratio_lsm >= 1.2 ~ "rose", ratio_lsm <= 0.8 ~ "fell", TRUE ~ "stable"))
p_lsm |> group_by(dir) |> summarise(n = n(), mean_d_ba = round(mean(d_ba), 3))   # expected 54 / 90 / 77; 0.32, -0.11, -0.12
rise <- as.integer(p_lsm$ratio_lsm >= 1.2); fall <- as.integer(p_lsm$ratio_lsm <= 0.8)
r_ba <- roc(rise, p_lsm$d_ba, direction = "<", quiet = TRUE); ci.auc(r_ba)        # expected 0.62 (0.54-0.70)
ci.auc(roc(fall, -p_lsm$d_ba, direction = "<", quiet = TRUE))                    # expected 0.55 (0.47-0.63)
ok <- is.finite(p_lsm$d_elf_z)
roc.test(roc(rise[ok], p_lsm$d_ba[ok], direction = "<", quiet = TRUE),
         roc(rise[ok], p_lsm$d_elf_z[ok], direction = "<", quiet = TRUE), paired = TRUE)   # expected P = 0.44

# ---- 6. Is the stiffness change real or noise? (rise >= 20% AND >= 2 kPa) -----------------------------------------------
big <- as.integer(p_lsm$ratio_lsm >= 1.2 & (p_lsm$lsm1 - p_lsm$lsm0) >= 2)
cat("Rises >= 20% and >= 2 kPa:", sum(big), "\n")
ci.auc(roc(big, p_lsm$d_ba, direction = "<", quiet = TRUE))

# ---- 7. Does stiffness change also follow inflammation? (ALT change vs stiffness change) ------------------------------
cor.test(p_lsm$d_alt_z, log(p_lsm$ratio_lsm), method = "spearman")   # if positive, stiffness changes partly reflect activity

# ---- 8. Do all nine bile acids move with stiffness? ("all nine moved in the same direction") ------------------------
M <- Z[["Metabolome"]]
per_ba <- sapply(BA_FIB, function(f) {
  d1 <- M[p_lsm$last_id, f] - M[p_lsm$first_id, f]
  coef(lm(d1 ~ p_lsm$d_lsm_z + p_lsm$age + p_lsm$sex + p_lsm$bmi0 + p_lsm$d_bmi))[2] })
round(sort(per_ba), 3)   # all positive?

# ---- 9. Weight: is "not with weight" a true null or just imprecise? -------------------------------------------------
confint(lm(d_ba ~ d_bmi_z + age + sex + bmi0, data = fl))["d_bmi_z", ]   # Table S12e: 0.21 (-0.06 to 0.48)
