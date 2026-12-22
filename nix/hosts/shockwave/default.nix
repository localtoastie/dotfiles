# Host-specific configuration for shockwave (work machine).
# Layered on top of home/common.nix, home/linux.nix and home/debian.nix (Ubuntu).
{ config, pkgs, lib, ... }:

let
  # Public half of this host's key in 1Password (the private key stays there)
  sshKey = lib.trim (builtins.readFile ./ssh-key.pub);
in
{
  home.packages = with pkgs; [
    # Work-only packages go here
    libreoffice
  ];

  # Use the work email only inside work repos; everything else keeps the
  # personal email from ~/.config/git/identity. Both files are rendered from
  # 1Password by `just git-identity` (git-identity-work.tpl holds this one)
  # programs.git.includes = map (dir: {
  #  condition = "gitdir:${dir}";
  #  path = "~/.config/git/identity-work";
  #}) [
  #  "~/git/abc/"
  #  "~/git/xyz/"
  #];

  # Merged with the aliases from home/common.nix
  programs.zsh.shellAliases = {
    c = "aws_ssm_connect";
  };

  # Keys the 1Password SSH agent offers on this machine
  xdg.configFile."1Password/ssh/agent.toml".text = ''
    [[ssh-keys]]
    vault = "Employee"
  '';

  # ssh uses the .pub file to pick the matching key from the agent
  home.file.".ssh/shockwave.pub".source = ./ssh-key.pub;

  programs.ssh.settings."github.com" = {
    IdentityFile = "~/.ssh/shockwave.pub";
    IdentitiesOnly = true;
  };

  # Sign commits and tags with the same key via 1Password. "*" trusts this
  # key for any committer email, so the work and personal emails don't
  # have to be listed here
  programs.git.signing = {
    format = "ssh";
    key = sshKey;
    signByDefault = true;
    signer = "/opt/1Password/op-ssh-sign";  # from the 1Password deb
    allowedSigners = "* namespaces=\"git\" ${sshKey}";
  };

  # Work-only zsh functions, linked to ~/.config/zsh/functions-shockwave
  xdg.configFile."zsh/functions-shockwave" = {
    source = ./zsh-functions;
    recursive = true;
  };

  # Prepend to fpath before common.nix's autoload loop (mkOrder 500) runs
  programs.zsh.initContent = lib.mkOrder 490 ''
    fpath=(
      ${config.xdg.configHome}/zsh/functions-shockwave
      "''${fpath[@]}"
    )
  '';
}
