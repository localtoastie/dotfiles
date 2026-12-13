# Host-specific configuration for skywarp (Ubuntu 26.04).
# Layered on top of home/common.nix, home/linux.nix and home/debian.nix.
{ lib, ... }:

let
  # Public half of this host's key in 1Password (the private key stays there).
  # For now this is thundercracker's key with the comment changed; replace
  # ssh-key.pub once skywarp has its own key.
  sshKey = lib.trim (builtins.readFile ./ssh-key.pub);
in
{
  # Keys the 1Password SSH agent offers on this machine
  xdg.configFile."1Password/ssh/agent.toml".text = ''
    [[ssh-keys]]
    vault = "Dev"
  '';

  # ssh uses the .pub file to pick the matching key from the agent
  home.file.".ssh/skywarp.pub".source = ./ssh-key.pub;

  programs.ssh.settings."github.com" = {
    IdentityFile = "~/.ssh/skywarp.pub";
    IdentitiesOnly = true;
  };

  # Sign commits and tags with the same key via 1Password
  programs.git.signing = {
    format = "ssh";
    key = sshKey;
    signByDefault = true;
    signer = "/opt/1Password/op-ssh-sign";  # from the 1Password deb
    # "*" trusts this key for any committer email, so no email is needed here
    allowedSigners = "* namespaces=\"git\" ${sshKey}";
  };
}
