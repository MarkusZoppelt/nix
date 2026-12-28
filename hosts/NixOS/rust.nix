# Share compiled dependencies between parallel jj workspaces.
#
# Not a shared CARGO_TARGET_DIR: cargo gives the same crate in two workspaces
# the same hash, so one workspace can silently run the other's build.
{ user, ... }:
{
  home-manager.users.${user} =
    {
      lib,
      pkgs,
      ...
    }:
    {
      home.packages = [ pkgs.sccache ];

      programs.cargo = {
        enable = true;
        package = null; # cargo comes from each project's devShell
        settings.build.rustc-wrapper = lib.getExe pkgs.sccache;
      };

      xdg.configFile."sccache/config".text = ''
        [cache.disk]
        size = "50G"
      '';
    };
}
