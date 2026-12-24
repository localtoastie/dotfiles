# Debian family (Debian, Ubuntu, Pop!_OS) configuration
# Layered on top of home/common.nix and home/linux.nix; add it to a host's
# extraModules in flake.nix instead of home/redhat.nix.
{ pkgs, ... }:

{
  # Docker is not installed here. The engine needs a root systemd service, the
  # docker group and system networking, which home-manager can't set up on a
  # non-NixOS machine. Install docker-ce from Docker's apt repository instead
  # (see docs/ubuntu.md); it includes the CLI and compose plugin.
  home.packages = with pkgs; [
    gnome-tweaks
  ];

  # Turn off the GNOME system bell sound. This silences the beep for every
  # app (Ghostty, shells, editors), not just readline programs.
  dconf.settings = {
    "org/gnome/desktop/wm/preferences" = {
      audible-bell = false;
    };

    # Keep GNOME's event sounds (notifications, low battery, ...) but use the
    # theme below, which silences only the screenshot sound
    "org/gnome/desktop/sound" = {
      event-sounds = true;
      theme-name = "quiet-screenshots";
    };

    # Print opens Flameshot. GNOME's own screenshot tool moves to Ctrl+Print;
    # Shift+Print (whole screen) and Alt+Print (window) keep GNOME's defaults.
    # Flameshot can't grab a global key itself under Wayland, so GNOME runs it
    "org/gnome/shell/keybindings" = {
      show-screenshot-ui = [ "<Ctrl>Print" ];
    };
    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/flameshot/"
      ];
    };
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/flameshot" = {
      name = "Flameshot";
      command = "${pkgs.flameshot}/bin/flameshot gui";
      binding = "Print";
    };
  };

  # A sound theme that is the stock "freedesktop" theme minus the
  # camera-shutter sound GNOME plays when Flameshot (or anything else) takes
  # a screenshot. A "<sound>.disabled" file turns that one sound off;
  # everything else falls through to freedesktop via Inherits.
  xdg.dataFile = {
    "sounds/quiet-screenshots/index.theme".text = ''
      [Sound Theme]
      Name=Quiet screenshots
      Inherits=freedesktop
      Directories=stereo

      [stereo]
      OutputProfile=stereo
    '';
    "sounds/quiet-screenshots/stereo/screen-capture.disabled".text = "";
    "sounds/quiet-screenshots/stereo/camera-shutter.disabled".text = "";
  };
}
