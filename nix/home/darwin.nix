# macOS configuration (Apple silicon). Layered on top of home/common.nix in
# place of home/linux.nix; add it to a host's extraModules in flake.nix.
{ lib, pkgs, ... }:

{
  # Mac App Store apps for `just mas` to install, as name = App Store ID.
  # Set per host. home-manager can't install App Store apps itself, so this
  # is only a list: `just mas` reads it and runs `mas install`. Find an ID
  # with `mas search <name>`
  options.masApps = lib.mkOption {
    type = lib.types.attrsOf lib.types.ints.positive;
    default = { };
    example = { "Final Cut Pro" = 424389933; };
    description = "Mac App Store apps that `just mas` installs.";
  };

  config = {
    home.packages = with pkgs; [
      # On Linux just comes from the system package manager; macOS has none,
      # so it comes from Nix (the first switch uses `nix run home-manager`)
      just
      # Mac App Store command line, used by `just mas`
      mas
    ];

    # Docker Desktop (installed by hand, see docs/macos.md) puts its CLI tools
    # here. It would add this to PATH by editing the shell startup files,
    # which home-manager owns, so it is added here instead
    home.sessionPath = [ "$HOME/.docker/bin" ];

    # Use the 1Password app's SSH agent so private keys stay in the vault.
    # On macOS the agent's socket is inside 1Password's group container; the
    # path has a space, so it is quoted. Which keys it offers is set per host
    # in ~/.config/1Password/ssh/agent.toml.
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      # Unmanaged, per-machine hosts (or anything too sensitive for the repo)
      includes = [ "~/.ssh/config.local" ];
      settings."*" = {
        IdentityAgent = "\"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock\"";
      };
    };
  };
}
