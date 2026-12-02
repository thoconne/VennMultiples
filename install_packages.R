# ============================================================
# Pairwise & Triple Venn Diagrams
# Install required R packages
# ============================================================

required_packages <- c(
  "shiny",
  "ggplot2",
  "ggtext",
  "colourpicker",
  "dplyr",
  "patchwork",
  "eulerr",
  "svglite"
)

missing_packages <- setdiff(
  required_packages, rownames(installed.packages())
)

if (length(missing_packages) > 0) {
  message("Installing: ", paste(missing_packages, collapse = ", "))
  install.packages(missing_packages,
                   repos = "https://cloud.r-project.org")
} else {
  message("All required packages are already installed.")
}

available <- vapply(required_packages, requireNamespace,
                    logical(1), quietly = TRUE)

if (!all(available)) {
  stop("Unable to load: ",
       paste(required_packages[!available], collapse = ", "))
}

message("All required packages are installed and loadable.")
message("To launch the application, run shiny::runApp().")
