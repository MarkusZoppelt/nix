{ pkgs, user, ... }:
{
  nix.enable = false;

  system.stateVersion = 5;
  networking.hostName = "Alyx";

  users.users.${user} = {
    name = user;
    home = "/Users/${user}";
    shell = pkgs.nushell;
  };
  system.primaryUser = user;

  environment.shells = [ pkgs.nushell ];

  system.defaults = {
    CustomUserPreferences = {
      "com.apple.Siri" = {
        "UAProfileCheckingStatus" = 0;
        "siriEnabled" = 0;
      };
      "com.apple.AdLib" = {
        allowApplePersonalizedAdvertising = false;
      };
      "com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
    };

    NSGlobalDomain.InitialKeyRepeat = 15;
    NSGlobalDomain.KeyRepeat = 1;
    NSGlobalDomain."com.apple.swipescrolldirection" = true;
    NSGlobalDomain."com.apple.mouse.tapBehavior" = 1;

    dock.autohide = true;
    dock.autohide-delay = 0.0;
    dock.autohide-time-modifier = 0.0;
    dock.show-recents = false;

    finder.AppleShowAllExtensions = true;
    finder.NewWindowTarget = "Home";
    finder.ShowPathbar = true;
    finder.ShowStatusBar = true;

    screensaver.askForPasswordDelay = 0;
  };

  services.openssh.extraConfig = ''
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    PermitRootLogin no
  '';

  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
    blockAllIncoming = false;
    allowSigned = true;
    allowSignedApp = true;
  };

  security.pam.services.sudo_local.touchIdAuth = true;
}
