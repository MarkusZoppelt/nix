# Nix configuration

## Rebuilding

- Use `nh` to build and switch, not `nixos-rebuild` or `darwin-rebuild`.
  - NixOS: `nh os switch .`
  - macOS: `nh darwin switch .`
- To build without activating, use `nh os build .` or `nh darwin build .`.
- To switch to one specific commit, replace `.` with
  `"git+file://$PWD?rev=<commit>"`.
- Switch only when asked. Do not put `sudo` in front: `nh` asks for the
  password itself, so run it in a terminal where the user can type it.
