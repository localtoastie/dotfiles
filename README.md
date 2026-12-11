# dotfiles

My machine setup. The configuration itself is a Nix home-manager flake; see
[nix/README.md](nix/README.md) for how it is organised, the everyday commands
and how secrets are handled.

This page covers preparing a fresh machine before the first home-manager
switch.

## 1. Install Nix

Use the Determinate Systems installer. It enables flakes by default and
includes an uninstaller (`/nix/nix-installer uninstall`).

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
`onepassword-cli` group with the setgid bit set. The RPM sets that up; files in
`/nix/store` can't have it. The RPM also installs `/opt/1Password/op-ssh-sign`,
which git uses for commit signing.

Fedora, RHEL, Rocky or Alma:

```sh
sudo rpm --import https://downloads.1password.com/linux/keys/1password.asc
sudo sh -c 'echo -e "[1password]\nname=1Password Stable Channel\nbaseurl=https://downloads.1password.com/linux/rpm/stable/\$basearch\nenabled=1\ngpgcheck=1\nrepo_gpgcheck=1\ngpgkey=\"https://downloads.1password.com/linux/keys/1password.asc\"" > /etc/yum.repos.d/1password.repo'
sudo dnf install 1password 1password-cli
```

Ubuntu 26.04 (and other Debian-based systems):

```sh
sudo apt install curl gpg

# Repository signing key and apt source
curl -sS https://downloads.1password.com/linux/keys/1password.asc \
  | sudo gpg --dearmor --output /usr/share/keyrings/1password-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] https://downloads.1password.com/linux/debian/$(dpkg --print-architecture) stable main" \
  | sudo tee /etc/apt/sources.list.d/1password.list

# debsig-verify policy, so the packages' own signatures are checked too
sudo mkdir -p /etc/debsig/policies/AC2D62742012EA22/
curl -sS https://downloads.1password.com/linux/debian/debsig/1password.pol \
  | sudo tee /etc/debsig/policies/AC2D62742012EA22/1password.pol
sudo mkdir -p /usr/share/debsig/keyrings/AC2D62742012EA22
curl -sS https://downloads.1password.com/linux/keys/1password.asc \
  | sudo gpg --dearmor --output /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg

sudo apt update
sudo apt install 1password 1password-cli
```

Like the RPM, the deb creates the `onepassword-cli` group, sets the setgid bit
on `op` and installs `/opt/1Password/op-ssh-sign`. Check it with:

```sh
ls -l "$(command -v op)"    # group onepassword-cli, mode -rwxr-sr-x
op --version
```

Ubuntu ships Firefox as a snap, and the 1Password app can't talk to snap
browsers, so the browser extension won't unlock with the app. Install Firefox
from Mozilla's apt repository if you want that integration.

If the official instructions change, they are at
<https://support.1password.com/install-linux/>.

### Docker (Ubuntu)

Install Docker Engine from Docker's apt repository, not from Nix. The engine
runs as a root systemd service and needs the `docker` group, which
home-manager can't set up on a machine that isn't NixOS. The packages below
include the `docker` CLI and the compose and buildx plugins.

Remove any Docker packages Ubuntu installed itself, so they don't conflict:

```sh
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc 2>/dev/null | cut -f1)
```

Add Docker's repository and install:

```sh
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

`Suites` uses the Ubuntu codename, so this also works on Pop!_OS. If
`apt update` reports a 404 for `download.docker.com`, Docker hasn't published
packages for this Ubuntu release yet; check
<https://docs.docker.com/engine/install/ubuntu/>.

Let your user run `docker` without `sudo`, then log out and back in:

```sh
sudo usermod -aG docker "$USER"
```

Membership of the `docker` group is equivalent to root on the machine, so only
add users you would give `sudo` to. Check the install with:

```sh
docker run --rm hello-world
docker compose version
```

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
