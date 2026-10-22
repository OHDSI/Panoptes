#' Panoptes: Database Platform Testing for HADES Packages
#'
#' Panoptes provides reusable infrastructure for testing database-platform
#' compatibility in HADES packages. Maintainers declare supported platforms in
#' one configuration file, and Panoptes validates the declaration, constructs
#' test contexts, manages temporary resources, and detects workflow drift.
#' Consuming packages retain responsibility for their fixtures, assertions,
#' database availability, and cleanup.
#'
#' @keywords internal
"_PACKAGE"
