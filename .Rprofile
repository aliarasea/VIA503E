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
    sdk <- system2("xcrun", c("--sdk", "macosx", "--show-sdk-path"),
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
