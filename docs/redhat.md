# Red Hat setup

For Fedora, RHEL, Rocky and Alma (thundercracker). Do these steps in order on
a fresh machine, then [clone and switch](../README.md#clone-and-switch). The
Nix side of these machines is in [nix/home/redhat.nix](../nix/home/redhat.nix).

## 1. Install git, zsh and just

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

## 2. Install Nix

Use the Determinate Systems installer. It enables flakes by default and
includes an uninstaller (`/nix/nix-installer uninstall`).

```sh
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Open a new shell so `nix` is on your `PATH`, then check it:

```sh
nix --version
```

## 3. Set the hostname

`just` picks the config named `<username>@<short hostname>` from
`nix/flake.nix`, so the hostname must match a host there.

```sh
sudo hostnamectl set-hostname thundercracker
hostname -s    # should print the new name
```

Open a new terminal so the shell picks up the change.

## 4. Make zsh the default shell

Use the system zsh, not the one home-manager installs. The system one is
listed in `/etc/shells` and keeps working even if the Nix profile breaks.

```sh
grep zsh /etc/shells          # confirm it is listed
chsh -s "$(command -v zsh)"
```

Log out and back in, then check with `echo $SHELL`.

## 5. Install 1Password

Install the 1Password app and CLI from 1Password's own repository, not from
Nix. The app only lets the CLI connect if the `op` binary belongs to the
`onepassword-cli` group with the setgid bit set, and files in `/nix/store`
can't have that. The RPM sets it up, and also installs
`/opt/1Password/op-ssh-sign`, which git uses for commit signing.

```sh
sudo rpm --import https://downloads.1password.com/linux/keys/1password.asc
sudo sh -c 'echo -e "[1password]\nname=1Password Stable Channel\nbaseurl=https://downloads.1password.com/linux/rpm/stable/\$basearch\nenabled=1\ngpgcheck=1\nrepo_gpgcheck=1\ngpgkey=\"https://downloads.1password.com/linux/keys/1password.asc\"" > /etc/yum.repos.d/1password.repo'
sudo dnf install 1password 1password-cli
```

Check the install:

```sh
ls -l "$(command -v op)"    # group onepassword-cli, mode -rwxr-sr-x
op --version
```

Sign in to the app and turn on Settings → Developer → "Use the SSH agent" and
"Integrate with 1Password CLI". If the official instructions change, they are
at <https://support.1password.com/install-linux/>.

## Next

[Clone and switch](../README.md#clone-and-switch).
