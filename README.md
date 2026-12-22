# dotfiles

My machine setup. The configuration itself is a Nix home-manager flake; see
[nix/README.md](nix/README.md) for how it is organised, the everyday commands
and how secrets are handled.

This page covers preparing a fresh machine before the first home-manager
switch.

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
from Mozilla's apt repository if you want that integration (see
[Firefox (Ubuntu)](#firefox-ubuntu) below).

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

### Firefox (Ubuntu)

Replace Ubuntu's Firefox snap with Mozilla's own deb, so the 1Password browser
extension can unlock with the app. Nix doesn't install Firefox, so the two
don't conflict.

On a machine that already used the snap, close Firefox and copy its profile
first (skip this on a fresh install):

```sh
mkdir -p ~/.mozilla
cp -a ~/snap/firefox/common/.mozilla/firefox ~/.mozilla/
```

Remove the snap. Snap keeps an automatic snapshot of it for 31 days, so this
can be undone.

```sh
sudo snap remove firefox
```

Add Mozilla's signing key and check its fingerprint:

```sh
sudo install -d -m 0755 /etc/apt/keyrings
wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- \
  | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null

gpg -n -q --import --import-options import-show /etc/apt/keyrings/packages.mozilla.org.asc
```

The second line of the output must be
`35BAA0B33E9EB396F59CA838C0BA5CE6DC6315A3`. If it isn't, stop.

Add the repository, then pin it. Ubuntu's own `firefox` package is only a
placeholder that installs the snap again, and without the pin a later
`apt upgrade` can bring the snap back.

```sh
sudo tee /etc/apt/sources.list.d/mozilla.sources > /dev/null <<'EOF'
Types: deb
URIs: https://packages.mozilla.org/apt
Suites: mozilla
Components: main
Signed-By: /etc/apt/keyrings/packages.mozilla.org.asc
EOF

sudo tee /etc/apt/preferences.d/mozilla > /dev/null <<'EOF'
Package: *
Pin: origin packages.mozilla.org
Pin-Priority: 1000

Package: firefox*
Pin: release o=Ubuntu
Pin-Priority: -1
EOF

sudo apt update
sudo apt install firefox
```

For another language, also install its language pack, for example
`firefox-l10n-fr`.

By default unattended-upgrades only installs Ubuntu's own updates. To have it
update Firefox too:

```sh
echo 'Unattended-Upgrade::Origins-Pattern { "site=packages.mozilla.org"; };' \
  | sudo tee /etc/apt/apt.conf.d/51unattended-upgrades-firefox
```

Check the install:

```sh
apt policy firefox          # the *** line points at packages.mozilla.org
command -v firefox          # /usr/bin/firefox, not /snap/bin/firefox
snap list firefox           # error: no matching snaps installed
```

If Firefox opens with an empty profile, open `about:profiles` and make the
copied profile the default. If the official instructions change, they are at
<https://support.mozilla.org/kb/install-firefox-linux>.

### AppArmor profiles for Nix GUI apps (Ubuntu)

VS Code, Antigravity, Brave, Chrome, Slack and Obsidian from Nix are built on
Chromium, whose sandbox needs unprivileged user namespaces. Ubuntu blocks
those through AppArmor for any program without a profile. Chromium then falls
back to its setuid `chrome-sandbox` helper, which can't work from
`/nix/store`, and the app aborts at startup with:

```
The SUID sandbox helper binary was found, but is not configured correctly.
```

Add profiles that allow user namespaces for those apps only, in the same form
Ubuntu ships for its own packaged browsers and editors:

```sh
sudo tee /etc/apparmor.d/nix-gui-apps > /dev/null <<'EOF'
# Lets Nix-installed Chromium/Electron apps use unprivileged user namespaces
# for their sandbox. Ubuntu blocks those for apps without a profile, and the
# fallback setuid chrome-sandbox can't work from /nix/store.

abi <abi/4.0>,
include <tunables/global>

profile nix-vscode /nix/store/*-vscode-*/lib/vscode/code flags=(unconfined) {
  userns,
  include if exists <local/nix-vscode>
}

profile nix-antigravity /nix/store/*-antigravity-ide-*/lib/antigravity-ide/antigravity-ide flags=(unconfined) {
  userns,
  include if exists <local/nix-antigravity>
}

profile nix-brave /nix/store/*-brave-*/opt/brave.com/brave/brave flags=(unconfined) {
  userns,
  include if exists <local/nix-brave>
}

profile nix-chrome /nix/store/*-google-chrome-*/share/google/chrome/chrome flags=(unconfined) {
  userns,
  include if exists <local/nix-chrome>
}

profile nix-slack /nix/store/*-slack-*/lib/slack/slack flags=(unconfined) {
  userns,
  include if exists <local/nix-slack>
}

# Obsidian (and any other app built on nixpkgs' shared electron)
profile nix-electron /nix/store/*-electron-*/libexec/electron/electron flags=(unconfined) {
  userns,
  include if exists <local/nix-electron>
}
EOF

sudo apparmor_parser -r /etc/apparmor.d/nix-gui-apps
```

The paths use wildcards for the store hash and version, so the profiles keep
working after package updates. Check they are loaded:

```sh
sudo aa-status | grep nix-
```

If a new Nix GUI app aborts with the same message, find the real binary
behind its `~/.nix-profile/bin` wrapper and add a profile for it the same way.
Turning the restriction off for everything
(`kernel.apparmor_restrict_unprivileged_userns=0`) also works, but gives up
the protection for every program on the machine.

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
