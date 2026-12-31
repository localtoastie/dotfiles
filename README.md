# dotfiles

My machine setup. The configuration itself is a Nix home-manager flake; see
[nix/README.md](nix/README.md) for how it is organised, the everyday commands
and how secrets are handled.

This page covers preparing a fresh machine before the first home-manager
switch. Steps that only apply to one distro family are in
[docs/ubuntu.md](docs/ubuntu.md) and [docs/redhat.md](docs/redhat.md).

On a Mac, follow [docs/macos.md](docs/macos.md) instead of steps 1–4, then
continue from step 5.

## 1. Install Nix

Use the Determinate Systems installer. It enables flakes by default and
includes an uninstaller (`/nix/nix-installer uninstall`).

The installer is fetched with `curl`, which a fresh Ubuntu install doesn't
include. Install it first on Ubuntu or another Debian-based system:

```sh
sudo apt install curl
```

Then run the installer:

```sh
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Open a new shell afterwards so `nix` is on your `PATH`, then check it:

```sh
nix --version
```

## 2. Install just, git and zsh (Linux)

These come from the system package manager rather than Nix: git is needed to
clone this repo, zsh has to be a system shell to be a login shell, and just
runs the commands in `nix/justfile`.

Fedora:

```sh
sudo dnf install just git zsh
```

RHEL, Rocky or Alma (just comes from EPEL):

```sh
sudo dnf install epel-release
sudo dnf install just git zsh
```

Debian, Ubuntu or Pop!_OS:

```sh
sudo apt install just git zsh
```

### 1Password (Linux)

Install the 1Password app and CLI from 1Password's own repository, not from
Nix. The app only lets the CLI connect if the `op` binary belongs to the
`onepassword-cli` group with the setgid bit set. The distro packages set that
up; files in `/nix/store` can't have it. They also install
`/opt/1Password/op-ssh-sign`, which git uses for commit signing.

The install commands are on each distro's page:

- Fedora, RHEL, Rocky or Alma: [docs/redhat.md](docs/redhat.md#1password)
- Ubuntu, Debian or Pop!_OS: [docs/ubuntu.md](docs/ubuntu.md#1password)

Check the install with:

```sh
ls -l "$(command -v op)"    # group onepassword-cli, mode -rwxr-sr-x
op --version
```

If the official instructions change, they are at
<https://support.1password.com/install-linux/>.

### Distro-specific setup

Finish the rest of your distro's page before moving on:

- [docs/ubuntu.md](docs/ubuntu.md): Docker, Mozilla's Firefox deb (so the
  1Password extension works), the AWS VPN Client and the AppArmor profiles
  that Nix GUI apps such as VS Code need to start
- [docs/redhat.md](docs/redhat.md): nothing beyond 1Password yet

## 3. Set the hostname

`just` picks the config named `<username>@<short hostname>` from
`nix/flake.nix`, so the hostname must match a host there (for example
`shockwave` or `thundercracker`).

```sh
sudo hostnamectl set-hostname shockwave
hostname -s    # should print the new name
```

Open a new terminal so the shell picks up the change.

## 4. Make zsh the default shell

Use the system zsh, not the one home-manager installs. The system one is listed
in `/etc/shells` and keeps working even if the Nix profile breaks.

```sh
grep zsh /etc/shells          # confirm it is listed
chsh -s "$(command -v zsh)"
```

Log out and back in for it to take effect, then check:

```sh
echo $SHELL
```

## 5. Clone and switch

```sh
git clone <this repo> ~/git/localtoastie/dotfiles
cd ~/git/localtoastie/dotfiles/nix
nix run home-manager/master -- switch --flake .#$(whoami)@$(hostname -s)
```

After the first switch, use `just switch`. Then follow the 1Password and AWS
steps in [nix/README.md](nix/README.md#setting-up-a-new-machine).

## 6. Set the VS Code font

VS Code's settings aren't managed by home-manager (so they stay editable in
VS Code), which means the Nerd Font has to be set by hand on each machine. Add
these to `~/.config/Code/User/settings.json`:

```json
"editor.fontFamily": "'JetBrainsMono Nerd Font', monospace",
"editor.fontLigatures": true,
"terminal.integrated.fontFamily": "'JetBrainsMono Nerd Font'"
```

The font itself is installed by home-manager, so run this after the first
switch. Reopen any terminal tabs in VS Code to pick up the new font.

## Known issues

### COSMIC greeter

None recorded yet.

<!--
Copy this for each issue:

#### Short description of the problem

- Ticket: https://github.com/pop-os/cosmic-greeter/issues/NNN
- Affects: hosts / versions where it happens
- Symptoms: what you see
- Workaround: steps that get around it
- Status: open / fixed in <version>
-->
