# Nix configuration

## Agent setup

- The rules and skills for Claude Code and OpenCode live in `~/.agents`, a
  private repo. `programs/agents.nix` only links them. This repo is public, so
  do not copy them here.

## Rebuilding

- Use `nh` to build and switch, not `nixos-rebuild` or `darwin-rebuild`.
  - NixOS: `nh os switch .`
  - macOS: `nh darwin switch .`
- To build without activating, use `nh os build .` or `nh darwin build .`.
- To switch to one specific commit, replace `.` with
  `"git+file://$PWD?rev=<commit>"`.
- Switch only when asked. Do not put `sudo` in front: `nh` asks for the
  password itself, so run it in a terminal where the user can type it.
