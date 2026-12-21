{
  # imv: native Wayland image viewer, fits niri directly (no XWayland).
  flake.modules.homeManager.imv =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.imv ];
    };
}
