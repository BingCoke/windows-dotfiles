{ pkgs, xdgDesktopPortalWlr, ... }:

let
  xwaylandSatelliteRevision = "eede1fd60293f2d2b49d4cbd7fb884b493e27854";
  xwaylandSatelliteSrc = pkgs.fetchFromGitHub {
    owner = "Supreeeme";
    repo = "xwayland-satellite";
    rev = xwaylandSatelliteRevision;
    hash = "sha256-93Knofs1oM9JxC6/+agzL1f+KUGgI3bh4ZFUAVTUxxA=";
  };
  xwaylandSatellite = pkgs.xwayland-satellite.overrideAttrs (_: {
    version = "0.8.3-dev-eede1fd";
    src = xwaylandSatelliteSrc;
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      src = xwaylandSatelliteSrc;
      hash = "sha256-oRvXq4lzVEoa1cUCmGyiJ814ZJnL9ouOGs85tHMqndM=";
    };
  });
  patchedXwaylandSatellite = xwaylandSatellite.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ../patches/xwayland-satellite-icccm-focus.patch
      ../patches/xwayland-satellite-dingtalk-popup.patch
      ../patches/xwayland-satellite-input-region-scale.patch
    ];
  });
in
{
  home.file.".config/systemd/user/niri.service.wants/xdg-desktop-portal-wlr.service".source =
    "${xdgDesktopPortalWlr}/share/systemd/user/xdg-desktop-portal-wlr.service";

  wayland.windowManager.niri = {
    enable = true;
    xwaylandSatellitePackage = patchedXwaylandSatellite;
  };

  xdg.portal.config.niri = {
    default = [ "gtk" ];
    "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
    "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
  };
}
