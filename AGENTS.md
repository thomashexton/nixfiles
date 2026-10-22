# Repository Guidelines

- Prefer minimal configuration. Do not add options, naming prefixes,
  abstractions, or boilerplate solely by convention; every included element
  must serve a concrete requirement in this repository.

- Preserve hxtn's SDDM greeter backport during refactors and input updates.
  Keep the package override in `modules/hosts/hxtn/hxtn.nix` and its patch until
  the pinned SDDM package includes upstream https://github.com/sddm/sddm/pull/2212.
  The upstream PR is already merged; that alone is not a reason to remove it.
  Before removal, verify the packaged greeter calls
  `setQuitOnLastWindowClosed(false)`, then verify boot and monitor reconnection
  on hxtn. See README.md, Operational constraints.

- Work directly on the existing primary branch (`main` in this repository).
  Do not create feature branches unless explicitly requested. Use NixOS
  generations for system rollback.
