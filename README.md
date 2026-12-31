# dotfiles

My machine setup. The configuration itself is a Nix home-manager flake; see
[nix/README.md](nix/README.md) for how it is organised, the everyday commands
and how secrets are handled.

## Setting up a new machine

Setup has three stages:

1. **Prepare the machine.** Follow the page for its OS, which installs Nix,
   1Password and the few tools that have to come from the OS rather than Nix.
2. **[Clone and switch](#clone-and-switch).** The same on every OS.
3. **[Finish setup](#finish-setup).** Secrets and the editor font, also the
   same everywhere.

| OS | Page | Hosts |
| --- | --- | --- |
| Ubuntu, Debian, Pop!_OS | [docs/ubuntu.md](docs/ubuntu.md) | shockwave, skywarp |
| Fedora, RHEL, Rocky, Alma | [docs/redhat.md](docs/redhat.md) | thundercracker |
| macOS (Apple silicon) | [docs/macos.md](docs/macos.md) | soundwave, laserbeak |

Each OS page covers the same things in the same order:

1. System packages (git, zsh, just, or their macOS equivalents)
2. Nix
3. Hostname
4. Default shell
5. 1Password
6. Anything else needed before the first switch

The Ubuntu and macOS pages also have optional extras, such as Docker or App
Store apps, after the main steps.

## Clone and switch

The hostname must already match a host in [nix/flake.nix](nix/flake.nix);
your OS page covers that. New hosts are added as described in
[nix/README.md](nix/README.md#adding-a-host).

```sh
git clone <this repo> ~/git/localtoastie/dotfiles
cd ~/git/localtoastie/dotfiles/nix
nix run home-manager/master -- switch --flake .#$(whoami)@$(hostname -s)
```

From then on, use `just switch`. Files that home-manager takes over, such as
`~/.ssh/config`, are renamed with a `.hm-backup` suffix rather than deleted.

## Finish setup

### Secrets

Sign in to the 1Password CLI, then write out the git identity and AWS config:

```sh
eval $(op signin)
just git-identity
just aws-config
```

Git refuses to commit until `just git-identity` has run. How these work is in
[nix/README.md](nix/README.md#secrets).

### VS Code font

VS Code's settings aren't managed by home-manager (so they stay editable in
VS Code), which means the Nerd Font has to be set by hand on each machine. The
font itself is installed by home-manager, so do this after the first switch.

Add these to VS Code's `settings.json`:

```json
"editor.fontFamily": "'JetBrainsMono Nerd Font', monospace",
"editor.fontLigatures": true,
"terminal.integrated.fontFamily": "'JetBrainsMono Nerd Font'"
```

| OS | settings.json |
| --- | --- |
| Linux | `~/.config/Code/User/settings.json` |
| macOS | `~/Library/Application Support/Code/User/settings.json` |

Reopen any terminal tabs in VS Code to pick up the new font. On macOS,
home-manager puts VS Code in `~/Applications/Home Manager Apps`; if you
already installed it yourself in `/Applications`, remove that copy so you
don't end up with two.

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
