{
  pkgs,
  lib,
  config,
  ...
}:
let
  sock =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    else
      "${config.home.homeDirectory}/.1password/agent.sock";
in
{
  # 1Password agent, but sshAuthSock keeps a forwarded agent over SSH.
  sshAuthSock.initialization = {
    bash = ''export SSH_AUTH_SOCK="${sock}"'';
    nushell = ''$env.SSH_AUTH_SOCK = "${sock}"'';
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      "~/.orbstack/ssh/config"
    ];
  };
}
