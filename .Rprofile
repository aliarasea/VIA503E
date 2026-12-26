source("renv/activate.R")

# Supply SDK headers and build tools that Nix R cannot discover automatically.
if (Sys.info()[["sysname"]] == "Darwin" && startsWith(R.home(), "/nix/store/")) {
  local({
    dsymutil <- system2("xcrun", c("--find", "dsymutil"),
                        stdout = TRUE, stderr = FALSE)
    if (length(dsymutil) == 1L && file.exists(dsymutil)) {
      # Use the real tool; /usr/bin/dsymutil fails under Nix's DEVELOPER_DIR.
      Sys.setenv(PATH = paste(dirname(dsymutil), Sys.getenv("PATH"),
                             sep = .Platform$path.sep))
    }
    # Expose the dev outputs R itself was built against (libpng, zlib, ...)
    # to pkg-config, so configure scripts such as unigd's can find them.
    # They live in R's closure, so they are not garbage-collected under it.
    nix_store <- Sys.which("nix-store")
    if (!nzchar(nix_store)) {
      nix_store <- "/nix/var/nix/profiles/default/bin/nix-store"
    }
    deps <- suppressWarnings(system2(
      nix_store, c("--query", "--requisites",
                   sub("^(/nix/store/[^/]+).*$", "\\1", R.home())),
      stdout = TRUE, stderr = FALSE
    ))
    pc_dirs <- c(file.path(deps, "lib/pkgconfig"),
                 file.path(deps, "share/pkgconfig"))
    pc_dirs <- pc_dirs[dir.exists(pc_dirs)]
    if (length(pc_dirs) > 0L) {
      old <- Sys.getenv("PKG_CONFIG_PATH")
      Sys.setenv(PKG_CONFIG_PATH = paste(c(pc_dirs, old[nzchar(old)]),
                                         collapse = .Platform$path.sep))
    }
    # R is built with NLS, so its FLIBS links -lintl and packages such as
    # Matrix and nlme include <libintl.h>. Point the compiler and linker at
    # the gettext in R's closure; otherwise RcppEigen, Matrix, ... fail.
    intl <- deps[file.exists(file.path(deps, "include/libintl.h")) &
                 file.exists(file.path(deps, "lib/libintl.dylib"))]
    prepend_env <- function(var, dirs) {
      old <- Sys.getenv(var)
      value <- list(paste(c(dirs, old[nzchar(old)]),
                          collapse = .Platform$path.sep))
      names(value) <- var
      do.call(Sys.setenv, value)
    }
    if (length(intl) > 0L) {
      prepend_env("CPATH", file.path(intl, "include"))
      prepend_env("LIBRARY_PATH", file.path(intl, "lib"))
    }
    sdk <-system2("xcrun", c("--sdk", "macosx", "--show-sdk-path"),
                   stdout = TRUE, stderr = FALSE)
    if (length(sdk) == 1L &&
        file.exists(file.path(sdk, "usr/include/libxml2/libxml/tree.h"))) {
      # R uses Apple's clang for Objective-C files, which also needs an SDK.
      if (!nzchar(Sys.getenv("SDKROOT"))) Sys.setenv(SDKROOT = sdk)
      vars <- getOption("configure.vars", character())
      if (!("xml2" %in% names(vars))) {
        vars["xml2"] <- paste0(
          "INCLUDE_DIR=", shQuote(file.path(sdk, "usr/include/libxml2")),
          " LIB_DIR=", shQuote(file.path(sdk, "usr/lib"))
        )
        options(configure.vars = vars)
      }
    }
  })
}
