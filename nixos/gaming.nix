{
  config,
  lib,
  pkgs,
  user,
  ...
}:
{
  options.gaming = {
    enable = lib.mkEnableOption "gaming support (Steam, gamemode)";
    sunshine.enable = lib.mkEnableOption "Sunshine game streaming server";
  };

  config = lib.mkMerge [
    (lib.mkIf config.gaming.enable {
      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true; # includes SteamVR ports
        };
        gamemode = {
          enable = true;
          settings = {
            general.renice = 10;
            cpu.desiredgov = "performance";
          };
        };
      };

      users.users.${user}.extraGroups = [ "gamemode" ];

      # uhid: DualSense (DS5) gamepad emulation
      boot.kernelModules = [ "uhid" ];

      # Aggressive OOM handling for gaming
      systemd.oomd.enable = true;
      services.earlyoom.enable = lib.mkForce false;
    })

    (lib.mkIf (!config.gaming.enable) {
      # Conservative OOM handling when not gaming
      services.earlyoom.enable = true;
    })

    (lib.mkIf (config.gaming.enable && config.gaming.sunshine.enable) {
      users.users.${user}.extraGroups = [ "video" ];

      # The module enables mDNS announcements, useless for a tailnet-only host.
      services.avahi.enable = false;

      services.sunshine = {
        enable = true;
        autoStart = true;
        capSysAdmin = true;
        # Tailscale only. Add the host in Moonlight by its MagicDNS name.
        openFirewall = false;
        package = pkgs.sunshine.override {
          cudaSupport = true;
        };
        settings = {
          output_name = "DP-1";
          high_resolution_scrolling = 1;
          # 0 = advertise HEVC from encoder caps (NVENC on 3080).
          hevc_mode = 0;
        };
        applications =
          let
            hyprctl = lib.getExe' pkgs.hyprland "hyprctl";
            systemctl = "${config.systemd.package}/bin/systemctl";
            # Sunshine execs each prep-cmd entry without a shell and splits it
            # on spaces, so Lua for Hyprland goes into a script.
            hyprEval =
              name: lua:
              "${pkgs.writeShellScript "hypr-${name}" "exec ${hyprctl} eval ${lib.escapeShellArg lua}"}";
            monitor =
              mode: scale:
              ''hl.monitor({ output = "DP-1", mode = "${mode}", position = "auto", scale = ${scale} })'';
            # EDID-safe modes on this panel (no 1280x800). Host stays ≥1080p;
            # Moonlight on Deck still requests 1280x800 and Sunshine downscales.
            monNative = hyprEval "monitor-native" (monitor "3840x2160@144" "1.5");
            mon1080 = hyprEval "monitor-1080p" (monitor "1920x1080@60" "1");
            mon1440 = hyprEval "monitor-1440p" (monitor "2560x1440@120" "1");
            stopIdle = {
              do = "${systemctl} --user stop hypridle.service";
              undo = "${systemctl} --user start hypridle.service";
            };
            dpmsOn = {
              do = hyprEval "dpms-on" ''hl.dispatch(hl.dsp.dpms({ action = "on" }))'';
              undo = "";
            };
            setMon = mode: {
              do = mode;
              undo = monNative;
            };
          in
          {
            apps = [
              {
                name = "Desktop";
                image-path = "desktop.png";
                prep-cmd = [
                  stopIdle
                  dpmsOn
                ];
              }
              {
                name = "Steam Deck (1080p host)";
                image-path = "desktop.png";
                prep-cmd = [
                  stopIdle
                  dpmsOn
                  (setMon mon1080)
                ];
              }
              {
                name = "Steam Deck (1440p host)";
                image-path = "desktop.png";
                prep-cmd = [
                  stopIdle
                  dpmsOn
                  (setMon mon1440)
                ];
              }
              {
                name = "Steam Big Picture";
                image-path = "steam.png";
                detached = [ "setsid steam steam://open/bigpicture" ];
                prep-cmd = [
                  stopIdle
                  dpmsOn
                  (setMon mon1080)
                  {
                    do = "";
                    undo = "setsid steam steam://close/bigpicture";
                  }
                ];
              }
            ];
          };
      };

      systemd.user.services.sunshine = {
        # GDM greeter also reaches graphical-session.target and would steal
        # Sunshine ports (UID >= 1000, so ConditionUser=!@system is useless).
        unitConfig.ConditionUser = user;
        # libseat probes for seatd first (no socket on logind-only systems),
        # silently failing and breaking virtual input device seat attachment.
        environment.LIBSEAT_BACKEND = "logind";
      };
    })
  ];
}
