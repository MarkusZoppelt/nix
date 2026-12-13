{
  config,
  lib,
  pkgs,
  hex,
  ...
}:
let
  hexPkg = hex.packages.${pkgs.stdenv.hostPlatform.system}.default;
  supportDir = "${config.xdg.dataHome}/hex";
  target = config.wayland.systemd.target;
  # The target can come up before Hyprland's socket exists
  waitForWayland = pkgs.writeShellScript "hex-wait-for-wayland" ''
    for _ in $(${pkgs.coreutils}/bin/seq 30); do
      [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ] && exit 0
      ${pkgs.coreutils}/bin/sleep 1
    done
    echo "Hex: no Wayland socket; retrying." >&2
    exit 1
  '';
in
{
  home.packages = [ hexPkg ];

  systemd.user.services.hex = {
    Unit = {
      Description = "Hex local voice dictation";
      After = [ target ];
      PartOf = [ target ];
    };
    Service = {
      Type = "notify";
      NotifyAccess = "main";
      ExecStartPre = "${waitForWayland}";
      ExecStart = "${lib.getExe hexPkg} service";
      Environment = [ "HEX_APPLICATION_SUPPORT_DIR=${supportDir}" ];
      EnvironmentFile = "-${supportDir}/session.env";
      TimeoutStartSec = 35;
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStopSec = 30;
      UMask = "0077";
    };
    Install.WantedBy = [ target ];
  };
}
