# Linux-only configuration (non-NixOS hosts, so GUI apps go through nixGL)
{ config, pkgs, lib, inputs, ... }:

{
  home.packages = with pkgs; [
    strace
    brave
    google-chrome
    obsidian
    slack
  ];

  targets.genericLinux = {
    # Adds the Nix profile to XDG_DATA_DIRS, both for shells and (through
    # ~/.config/environment.d) for the desktop session, so GNOME's launcher
    # finds the .desktop files of apps installed here
    enable = true;

    nixGL = {
      packages = inputs.nixGL.packages;
      defaultWrapper = "mesa";
    };
  };

  # Ghostty and VS Code run through nixGL, which points them at Nix's Mesa
  # drivers through these variables. Their shells inherit them, so anything
  # started from a terminal (Firefox from `assume`, say) would load Nix's
  # drivers instead of the system's, and starts slowly. Clear them in each
  # shell; GUI apps installed by Nix get them back from their own wrapper
  programs.zsh.initContent = lib.mkOrder 400 ''
    unset __EGL_VENDOR_LIBRARY_FILENAMES GBM_BACKENDS_PATH LD_LIBRARY_PATH \
      LIBGL_DRIVERS_PATH LIBVA_DRIVERS_PATH
  '';

  # Settings, history and plugins stay unmanaged in configDir: the module
  # writes nothing there unless settings/agents/etc. are set below. A
  # non-default configDir also exports CLAUDE_CONFIG_DIR for the CLI.
  programs.claude-code = {
    enable = true;
    configDir = "${config.xdg.configHome}/claude";
  };

  # VS Code and its extensions are set up in home/common.nix. On Linux it is
  # wrapped with nixGL, which supplies the host's GPU drivers (without it Mesa
  # can't find dri_gbm.so). On Ubuntu, VS Code also needs the AppArmor
  # profile from docs/ubuntu.md or its sandbox aborts at startup.
  programs.vscode.package = config.lib.nixGL.wrap pkgs.vscode;

  # Google's agent-first editor (a VS Code fork). Same idea as VS Code above:
  # settings and marketplace extensions stay unmanaged in ~/.antigravity
  programs.antigravity = {
    enable = true;
    # nixpkgs renamed the package; the module still defaults to the old name,
    # which triggers an evaluation warning. Wrapped with nixGL like VS Code.
    package = config.lib.nixGL.wrap pkgs.antigravity-ide;
    mutableExtensionsDir = true;
  };

  # Antigravity's terminal agent (the `agy` command)
  programs.antigravity-cli = {
    enable = true;
  };

  programs.ghostty = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    package = config.lib.nixGL.wrap pkgs.ghostty;
    settings = {
      theme = "Catppuccin Mocha";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
      copy-on-select = "clipboard";
      mouse-hide-while-typing = "true";
      keybind = [
        "ctrl+s>r=reload_config"
        "ctrl+s>x=close_surface"
        "ctrl+s>n=new_window"
        # tabs
        "ctrl+s>c=new_tab"
        "ctrl+s>shift+l=next_tab"
        "ctrl+s>shift+h=previous_tab"
        "ctrl+s>comma=move_tab:-1"
        "ctrl+s>period=move_tab:1"
        # quick tab switch
        "ctrl+s>1=goto_tab:1"
        "ctrl+s>2=goto_tab:2"
        "ctrl+s>3=goto_tab:3"
        "ctrl+s>4=goto_tab:4"
        "ctrl+s>5=goto_tab:5"
        "ctrl+s>6=goto_tab:6"
        "ctrl+s>7=goto_tab:7"
        "ctrl+s>8=goto_tab:8"
        "ctrl+s>9=goto_tab:9"
        # split
        "ctrl+s>\\=new_split:right"
        "ctrl+s>-=new_split:down"
        "ctrl+s>j=goto_split:bottom"
        "ctrl+s>k=goto_split:top"
        "ctrl+s>h=goto_split:left"
        "ctrl+s>l=goto_split:right"
        "ctrl+s>z=toggle_split_zoom"
        "ctrl+s>e=equalize_splits"
      ];
    };
  };

  # Use the 1Password desktop app's SSH agent so private keys stay in the
  # vault. Which keys it offers is set per host in 1Password/ssh/agent.toml.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    # Unmanaged, per-machine hosts (or anything too sensitive for the repo)
    includes = [ "~/.ssh/config.local" ];
    settings."*" = {
      IdentityAgent = "~/.1password/agent.sock";
    };
  };

}
