# Debian family (Debian, Ubuntu, Pop!_OS) configuration
# Layered on top of home/common.nix and home/linux.nix; add it to a host's
# extraModules in flake.nix instead of home/redhat.nix.
{ pkgs, ... }:

{
  # Docker is not installed here. The engine needs a root systemd service, the
  # docker group and system networking, which home-manager can't set up on a
  # non-NixOS machine. Install docker-ce from Docker's apt repository instead
  # (see the main README); it includes the CLI and compose plugin.
  home.packages = with pkgs; [
    gnome-tweaks
  ];

  # Turn off the GNOME system bell sound. This silences the beep for every
  # app (Ghostty, shells, editors), not just readline programs.
  dconf.settings = {
    "org/gnome/desktop/wm/preferences" = {
      audible-bell = false;
    };
  };
}
