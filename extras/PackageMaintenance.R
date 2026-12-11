# Copyright 2026 Observational Health Data Sciences and Informatics
#
# This file is part of Panoptes.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# On develop, update DESCRIPTION (version, date, and any Remotes) and NEWS.md.
# Confirm the target release and tag are unused before preparing the release.
# Then source this file and call preparePackageRelease() with an output directory
# outside the package checkout. Review the spelling results and generated files.
preparePackageRelease <- function(artifactDir, packageDir = ".") {
  packageDir <- normalizePath(path = packageDir, winslash = "/", mustWork = TRUE)
  if (!dir.exists(artifactDir)) {
    if (!dir.create(path = artifactDir, recursive = TRUE)) {
      stop("Could not create the artifact directory.", call. = FALSE)
    }
  }
  artifactDir <- normalizePath(path = artifactDir, winslash = "/", mustWork = TRUE)
  if (startsWith(paste0(artifactDir, "/"), paste0(packageDir, "/"))) {
    stop("Use an artifact directory outside the package checkout.", call. = FALSE)
  }

  roxygen2::roxygenise(package.dir = packageDir, roclets = c("rd", "namespace"))
  print(devtools::spell_check(pkg = packageDir))

  manual <- file.path(artifactDir, "Panoptes.pdf")
  status <- system2(
    command = file.path(R.home("bin"), "R"),
    args = c("CMD", "Rd2pdf", "--no-preview", "--force", "-o", shQuote(manual), shQuote(packageDir))
  )
  if (status != 0L) {
    stop("Package manual generation failed.", call. = FALSE)
  }
  vignettes <- list.files(file.path(packageDir, "vignettes"), pattern = "[.]Rmd$", full.names = TRUE)
  for (vignette in vignettes) {
    rmarkdown::render(input = vignette, output_format = "pdf_document", output_dir = artifactDir)
  }

  pkgdown::build_site(pkg = packageDir, preview = FALSE)
  OhdsiRTools::fixHadesLogo(path = packageDir)
  tarball <- devtools::build(pkg = packageDir, path = artifactDir)
  rcmdcheck::rcmdcheck(
    path = tarball,
    check_dir = file.path(artifactDir, "check"),
    args = "--no-manual",
    error_on = "warning"
  )
  invisible(tarball)
}

# Review any check NOTES and confirm the GitHub checks on Windows, macOS, and
# Linux. If releasing to CRAN, separately run Windows-devel and R-hub checks and
# follow the current CRAN submission process. After the maintainer merges the
# prepared develop branch to main, the configured workflow handles publication.
# Confirm the tag, release and drat record, then announce on the HADES forum.
