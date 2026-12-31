# Host-specific configuration for soundwave (Apple silicon Mac).
# Layered on top of home/common.nix and home/darwin.nix.
{ ... }:

{
  # Keys the 1Password SSH agent offers on this machine
  xdg.configFile."1Password/ssh/agent.toml".text = ''
    [[ssh-keys]]
    vault = "Personal"
  '';

  # Mac App Store apps, installed by `just mas`. Paid apps must be bought
  # once in the App Store first; mas can only install apps the signed-in
  # Apple Account already owns
  masApps = {
    "Final Cut Pro" = 424389933;
  };

  # To use an SSH key for GitHub and commit signing, put its public half in
  # ssh-key.pub (git add it), then copy the ssh and programs.git.signing
  # blocks from another host's default.nix. On macOS the signer is
  # "/Applications/1Password.app/Contents/MacOS/op-ssh-sign".
}
