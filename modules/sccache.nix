# Compilation cache for rust (rustup-managed toolchains in ~/.cargo/bin).
# Shared across all projects; size/eviction left at sccache defaults.
# Opt-in per host: it wraps every rustc invocation.
{
  config,
  pkgs,
  ...
}: {
  home.packages = [pkgs.sccache];

  home.sessionVariables = {
    RUSTC_WRAPPER = "${pkgs.sccache}/bin/sccache";
    SCCACHE_DIR = "${config.xdg.cacheHome}/sccache";
  };
}
