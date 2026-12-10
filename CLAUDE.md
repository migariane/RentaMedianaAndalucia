# CLAUDE.md

This file provides guidance to Claude Code when working with code in this repository.

**Project:** RENTA — Desigualdades Sociales en Andalucía
**DOI:** [10.5281/zenodo.21237758](https://doi.org/10.5281/zenodo.21237758)
**App:** Shiny, deployed at [watzile.shinyapps.io/RENTA/](https://watzile.shinyapps.io/RENTA/)
**Canonical docs:** [`README.md`](README.md) is the authoritative user-facing reference (features, data sources, citation). This file adds agent-facing conventions only.

---

## Project Structure

```
RENTA/
├── app.R                   # Main Shiny app UI+server (bslib, leaflet, plotly)
├── global.R                # Shared startup: data loading, packages, helpers
├── datos_rentapop_long.RData   # Long-format rent/population panel
├── tabla_vida_hombres.csv  # Life tables by sex
├── tabla_vida_mujeres.csv
├── ev_por_provincia_*.csv  # Life-expectancy breakdowns by province/sex
├── ganancia_esperanza_vida_por_causa.csv  # Gains by cause-of-death group (10 groups)
├── SHP/ SHP_opt/           # Census-section shapefiles (raw + optimized)
├── www/                    # Static assets (custom.css, logos, figures)
├── optimize_maps.R         # Shapefile optimization script
├── rsconnect/              # Deployment metadata
├── .openclaude/            # Local settings (not a shared project)
└── README.md               # User-facing docs + citation (authoritative)
```

## Key Commands

```bash
# Run locally (needs R packages: shiny, bslib, leaflet, dplyr, sf, stringr, htmltools, plotly)
Rscript -e "shiny::runApp('app.R')"

# Deploy to shinyapps.io
rsconnect::deployApp(appDir = ".", appName = "RENTA")
```

## Main Concepts

- **Scale:** socio-economic, demographic and life-expectancy indicators at census-section level (Andalucía, 2015–2022)
- **Life expectancy:** BDLPA cohort (IECA–UGR, 2011 cohort, follow-up to 2023); decomposition into 10 mortality cause groups
- **Inequality gaps:** P90/P10 ratio, Q1 vs Q5 comparisons
- **Data freshness:** `.RData`/`.csv` files build the working datasets; rerun the build from source, never hand-edit binaries

## Development Notes

- Cite as: Luque-Fernández MA, Massó Guijarro P, Rivas Gervilla G, et al. DOI 10.5281/zenodo.21237758 (full entry in README)
- Authors: UGR academics + Maja Nikšić (Univ. of Kent); funded by UGR Plan Propio (Programa 21, 2025)
- License: MIT (c) 2025 Universidad de Granada