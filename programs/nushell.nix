{ config, lib, ... }:
{
  # Completer is wired up below; the generated integration rewrites PATH.
  programs.carapace = {
    enable = true;
    enableNushellIntegration = false;
  };

  programs.nushell = {
    enable = true;
    environmentVariables = config.home.sessionVariables;
    loadSessionVariables = false;
    # nu skips /etc/profile. /run/wrappers/bin first: sudo in sw/bin is not setuid.
    # home.sessionPath is not applied with loadSessionVariables off, so add it here.
    extraEnv = ''
      $env.PATH = (
        [
          "/run/wrappers/bin"
        ]
        ++ (${builtins.toJSON config.home.sessionPath} | each { str replace '$HOME' $env.HOME })
        ++ [
          $"($env.HOME)/.nix-profile/bin"
          $"/etc/profiles/per-user/($env.USER? | default "")/bin"
          "/run/current-system/sw/bin"
          "/nix/var/nix/profiles/default/bin"
          "/usr/local/bin"
          "/usr/local/sbin"
        ]
        ++ $env.PATH
        | uniq
      )
    '';
    settings = {
      show_banner = false;
      highlight_resolved_externals = true;
      history.max_size = 9999999;
    };
    # nu 0.112 passes a span list, newer nu a record (nushell #18791).
    extraConfig = ''
      let carapace_completer = {|place|
        let spans = if ($place | describe) =~ "record" { $place.command } else { $place }
        if ($spans | is-empty) or ($spans.0 | is-empty) {
          null
        } else {
          let expanded = scope aliases | where name == $spans.0 | get --optional 0.expansion
          let spans = if $expanded != null {
            $spans | skip 1 | prepend ($expanded | split row " ")
          } else {
            $spans
          }
          try {
            with-env { CARAPACE_LENIENT: "1" } {
              ^${lib.getExe config.programs.carapace.package} $spans.0 nushell ...$spans | from json
            }
          } catch {
            null
          }
        }
      }
      $env.config.completions.external.completer = $carapace_completer
    '';
    shellAliases = {
      ll = "ls -l";
    };
  };
}
