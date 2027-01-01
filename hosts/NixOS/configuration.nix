{
  config,
  pkgs,
  user,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./rust.nix
    ../../nixos/secure-boot.nix
    ../../nixos/tpm-luks.nix
    ../../nixos/gui.nix
    ../../nixos/gaming.nix
  ];

  secureboot.enable = true;

  tpmLuks = {
    enable = true;
    devices = [
      "nixos-crypt-root"
      "nixos-crypt-swap"
      "crypt-data1"
      "crypt-data2"
    ];
  };

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader = {
      efi.canTouchEfiVariables = true;
    };

    # Enable "Silent boot"
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
      "nvidia_drm.fbdev=1"
      "pcie_aspm=off"
      # The world regdomain disables 6 GHz, which the Steam Frame dongle needs.
      "cfg80211.ieee80211_regdom=DE"
    ];

    kernel.sysctl."kernel.sysrq" = 176;
  };

  networking.hostName = "Gordon";

  ### GAMING ###
  gaming.enable = true;
  gaming.sunshine.enable = true;

  services.flatpak.enable = true;
  services.fstrim.enable = true;
  services.smartd.enable = true;
  environment.systemPackages = with pkgs; [ smartmontools ];

  hardware.cpu.amd.updateMicrocode = true;

  ### NVIDIA / GRAPHICS ###
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    nvidiaPersistenced = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    moduleParams.nvidia.NVreg_EnableResizableBar = 1;
  };

  # After a driver update, the new NVIDIA tools cannot talk to the old kernel
  # module until the next reboot. Skip instead of failing the whole switch.
  systemd.services.nvidia-persistenced.serviceConfig.ExecCondition =
    "${pkgs.gnugrep}/bin/grep -qxF ${config.hardware.nvidia.package.version} /sys/module/nvidia/version";

  systemd.services.nvidia-power-limit = {
    description = "NVIDIA power limit to VBIOS maximum";
    wantedBy = [ "multi-user.target" ];
    after = [ "nvidia-persistenced.service" ];
    wants = [ "nvidia-persistenced.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecCondition = config.systemd.services.nvidia-persistenced.serviceConfig.ExecCondition;
      ExecStart = "${config.hardware.nvidia.package.bin}/bin/nvidia-smi -pl 350";
    };
  };

  system.stateVersion = "26.05";
}
