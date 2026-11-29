{ lib, pkgs, ... }:
let
  hokum = lib.getExe pkgs.hokum;
in
{
  # Hokum's settings window and `hokum dnd` write config.kdl, so it stays a
  # plain file. Turn off the hourly release check once; a Nix store install
  # can't update itself. A user's own `check-for-updates` line wins.
  home.activation.hokumNoUpdateCheck = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg="''${XDG_CONFIG_HOME:-$HOME/.config}/hokum/config.kdl"
    if ! [ -e "$cfg" ] || ! grep -q 'check-for-updates' "$cfg"; then
      tmp=$(mktemp -d)
      if ! [ -e "$cfg" ]; then
        printf 'theme "capsule"\n' > "$tmp/config.kdl"
      else
        cat "$cfg" > "$tmp/config.kdl"
      fi
      if grep -q '^behaviour {' "$tmp/config.kdl"; then
        sed -i '/^behaviour {/a\    check-for-updates #false' "$tmp/config.kdl"
      else
        printf '\nbehaviour {\n    check-for-updates #false\n}\n' >> "$tmp/config.kdl"
      fi
      if ${hokum} check "$tmp/config.kdl" >/dev/null 2>&1; then
        run mkdir -p "$(dirname "$cfg")"
        run cp "$tmp/config.kdl" "$cfg"
      else
        echo "hokum: $cfg has problems; not turning off update checks. Run: hokum check" >&2
      fi
      rm -rf "$tmp"
    fi
  '';
}
