{
  config,
  direnv-instant,
  pkgs,
  lib,
  llm-agents,
  ...
}:
let
  llm = llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  home = {
    stateVersion = "26.05";

    sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.opencode/bin"
    ];
    sessionVariables = {
      LANG = "en_US.UTF-8";
      LC_CTYPE = "en_US.UTF-8";
      EDITOR = "nvim";
    };

    packages =
      with pkgs;
      [
        _1password-cli
        duf
        lazydocker
        nil
        restic
        tea
      ]
      ++ [
        llm.hunk
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        # Installed by hand on Darwin so they can self-update.
        llm.claude-code
        llm.opencode2
        (import ./lib/agent-usage.nix { inherit pkgs; })
      ];
  };

  imports = [
    direnv-instant.homeModules.direnv-instant
    ./programs/agents.nix
    ./programs/git.nix
    ./programs/jjui.nix
    ./programs/jujutsu.nix
    ./programs/neovim.nix
    ./programs/nushell.nix
    ./programs/rex.nix
    ./programs/ssh.nix
    ./programs/starship.nix
  ];

  programs = {
    btop = {
      enable = true;
      package =
        if pkgs.stdenv.hostPlatform.isLinux then pkgs.btop.override { cudaSupport = true; } else pkgs.btop;
      settings.color_theme = "tokyo-night";
    };
    direnv = {
      enable = true;
      enableNushellIntegration = true;
      nix-direnv.enable = true;
    };
    direnv-instant.enable = true;
    fd.enable = true;
    fzf.enable = true;
    # Also git's HTTPS credential helper, so remote sessions work without 1Password.
    gh = {
      enable = true;
      settings = {
        git_protocol = "https";
        aliases.co = "pr checkout";
      };
    };
    jq.enable = true;
    nh.enable = true;
    ripgrep.enable = true;
  };
}
