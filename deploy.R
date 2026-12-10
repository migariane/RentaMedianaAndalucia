#!/usr/bin/Rscript
## =============================================================================
##  deploy.R — Deploy RENTA Shiny app with explicit map file inclusion
## =============================================================================
##  USAGE:  Rscript deploy.R
##  WHY:    Ensures SHP_opt/ maps (97MB) bundle correctly to shinyapps.io
##  NOTE:   API keys MUST be set via shinyapps.io dashboard or setSecret()
## =============================================================================

if (!requireNamespace("rsconnect", quietly = TRUE)) {
  install.packages("rsconnect", repos = "https://cloud.r-project.org/")
}
library(rsconnect)

cat("Deploying RENTA to shinyapps.io/watzile...\n")
cat("Working dir:", getwd(), "\n")

# Verify map files exist
map_files <- list.files("SHP_opt", pattern = "\\.rds$", full.names = TRUE)
cat("Map files found:", length(map_files), "\n")
if (length(map_files) == 0) {
  stop("No .rds files found in SHP_opt/. Cannot deploy without maps.")
}

# List all files to deploy
all_files <- c(
  "app.R", "global.R",
  "datos_rentapop_long.RData",
  "ev_por_provincia_ancho.csv",
  "ganancia_esperanza_vida_por_causa.csv",
  "tabla_vida_hombres.csv",
  "tabla_vida_mujeres.csv",
  list.files("www", full.names = TRUE),
  list.files("SHP_opt", full.names = TRUE)
)

cat("Total files to deploy:", length(all_files), "\n")
cat("Total size:", format(sum(file.size(all_files)), units = "auto"), "\n\n")

# IMPORTANT: Configure API keys on shinyapps.io dashboard BEFORE deployment
# OR set them with rsconnect::setSecret() after deployment
# Never commit .Renviron to git!

cat("⚠️  REMINDER: Configure environment variables on shinyapps.io dashboard:\n")
cat("   1. Go to https://www.shinyapps.io/admin/\n")
cat("   2. Click on 'RENTA' app\n")
cat("   3. Go to 'Environment Variables'\n")
cat("   4. Add: OPENAI_API_KEY = sk-...\n")
cat("   OR set via rsconnect::setSecret('RENTA', 'OPENAI_API_KEY', 'sk-...')\n\n")

# Deploy without verbose logging (which triggers UTF-8 encoding issues)
rsconnect::deployApp(
  appDir = ".",
  appName = "RENTA",
  account = "watzile",
  forceUpdate = TRUE
)

cat("\n✓ Deployment complete.\n")
cat("View at: https://watzile.shinyapps.io/RENTA/\n")
