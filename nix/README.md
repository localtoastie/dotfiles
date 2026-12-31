# Nix home-manager config

Home-manager configuration for my machines, built as a Nix flake. One shared
base, plus layers for the OS and for each host.

| Host             | System         | Layers                                     |
| ---------------- | -------------- | ------------------------------------------ |
| `thundercracker` | x86_64-linux   | common, linux, redhat, host                |
| `shockwave`      | x86_64-linux   | common, linux, debian, host (Ubuntu, work) |
| `skywarp`        | x86_64-linux   | common, linux, debian, host (Ubuntu)       |

## Layout

```
nix/
├── flake.nix            # inputs and one homeConfigurations entry per host
├── justfile             # everyday commands (see below)
├── home/
│   ├── common.nix       # every machine: CLI tools, shell, git, prompt
│   ├── linux.nix        # Linux only: GUI apps via nixGL, ssh agent config
│   ├── redhat.nix       # Red Hat family only: podman
│   ├── debian.nix       # Debian family only (Debian, Ubuntu, Pop!_OS)
│   └── darwin.nix       # macOS only: just, mas, ssh agent config, masApps option
├── hosts/
│   └── <hostname>/
│       ├── default.nix      # host module, loaded automatically for the directory
│       ├── aws-config.tpl   # ~/.aws/config template with 1Password references
│       ├── git-identity.tpl # git email template with 1Password references
│       ├── ssh-key.pub      # public half of the host's 1Password ssh key
│       └── zsh-functions/   # optional host-only zsh functions
├── zsh-functions/       # zsh functions for every machine
├── git/                 # commit template and git helper scripts
└── starship/            # prompt config
```

Each host entry in `flake.nix` lists its layers:

```nix
"victor@shockwave" = mkHome {
  system = "x86_64-linux";
  username = "victor";
  extraModules = [ ./home/linux.nix ./home/debian.nix ./hosts/shockwave ];
};
```

## How the layers combine

Every module sets options and the module system combines them:

- Lists and attribute sets merge. `home.packages`, `programs.zsh.shellAliases`
  and `programs.ssh.settings` from a host are added to the shared ones.
- Single values conflict. If two modules set the same string option (or the
  same key inside an attribute set) to different values, evaluation fails
  with "conflicting definitions". Wrap the value that should win in
  `lib.mkForce`.

## Everyday commands

Run these from `nix/`. They pick the config from `whoami` and `hostname -s`.

| Command            | What it does                                            |
| ------------------ | ------------------------------------------------------- |
| `just switch`      | Build and activate this host's config                   |
| `just build`       | Build without activating, to check it                   |
| `just update`      | Update `flake.lock` to newer packages, then build       |
| `just mas`         | macOS: install the host's Mac App Store apps (`masApps`) |
| `just aws-config`  | Render `~/.aws/config` from 1Password (see below)        |
| `just git-identity`| Render the git email from 1Password (see below)         |
| `just news`        | Show unread home-manager news                           |
| `just generations` | List home-manager generations                           |
| `just clean`       | Garbage-collect old generations and store paths         |

To check a host's config evaluates without building or downloading anything
(useful when you are not on that host):

```sh
nix eval --raw '.#homeConfigurations."victor@shockwave".activationPackage.drvPath'
```

The flake only sees files git knows about. After adding a file, `git add` it
or Nix reports it as missing.

## Updating packages

Package versions don't change on their own. `flake.lock` pins every input
(nixpkgs, home-manager, nixGL) to an exact commit, so every build and every
machine gets the same versions until the lock file changes.

To move to newer versions:

```sh
just update           # move every input in flake.lock to its newest commit, then build
just news             # read any home-manager changes before switching
just switch           # activate it
```

- `just update nixpkgs` updates only the packages and leaves home-manager and
  nixGL alone.
- `just update` runs `nix flake update` and then `just build`, so a package
  that was renamed or removed upstream shows up as a build error before you
  switch. Fix it (or `git checkout flake.lock`) before running `just switch`.
- Commit `flake.lock`, then run `just switch` on the other machines so they
  match.
- To undo, run `git checkout flake.lock` and `just switch`. Older generations
  also stay until `just clean`, and `just generations` lists them.

Claude Code from nixpkgs doesn't update itself and usually runs a few days
behind the newest release. Check what you got with `claude --version` after
updating.

## Setting up a new machine

1. Install Nix with flakes enabled.
2. Clone this repo and `cd nix`.
3. Make sure the host has an entry in `flake.nix` and a `hosts/<hostname>/`
   directory (see the next section).
4. First switch, before home-manager or just are installed:
   ```sh
   nix run home-manager/master -- switch --flake .#$(whoami)@$(hostname -s)
   ```
   Existing files that home-manager takes over, such as `~/.ssh/config`, are
   renamed with a `.hm-backup` suffix rather than deleted.
5. Sign in to the 1Password desktop app and turn on Settings → Developer →
   "Use the SSH agent".
6. Sign in the CLI (`eval $(op signin)`), then run `just git-identity` and
   `just aws-config`. Git refuses to commit until `just git-identity` has run.

## Adding a host

1. Create `hosts/<hostname>/default.nix`. The smallest useful version:
   ```nix
   { ... }:

   {
     xdg.configFile."1Password/ssh/agent.toml".text = ''
       [[ssh-keys]]
       vault = "Personal"
     '';
   }
   ```
2. Add an entry to `homeConfigurations` in `flake.nix` with the layers it
   needs: `home/linux.nix` for any Linux machine, plus `home/redhat.nix` or
   `home/debian.nix` for the distro family. A Mac uses `home/darwin.nix`
   instead, with `system = "aarch64-darwin"` (see soundwave). The key must be
   `<username>@<short hostname>` for `just` to find it.
3. Add `git-identity.tpl` (copy another host's and point it at this host's
   vault). Add `aws-config.tpl` and `ssh-key.pub` if the host uses AWS or
   GitHub. Copy an existing host's `default.nix` for the ssh and git signing
   blocks.

## Per-host customization

All of these go in `hosts/<hostname>/default.nix`.

- **Packages:** add to `home.packages`.
- **Mac App Store apps (macOS):** add to `masApps` as name = App Store ID
  (`mas search <name>` finds the ID), then run `just mas`. Paid apps must be
  bought in the App Store first.
- **Aliases:** add to `programs.zsh.shellAliases`. They are zsh only; set
  `programs.bash.shellAliases` too for bash.
- **Zsh functions:** put one function per file in `hosts/<hostname>/zsh-functions/`
  and mark it executable. The host module links the directory to
  `~/.config/zsh/functions-<hostname>` and adds it to `fpath` with
  `lib.mkOrder 490`, which must stay below the `mkOrder 500` autoload loop
  in `common.nix` or the functions will not load.
- **Git email:** shockwave uses `programs.git.includes` with `gitdir:`
  conditions so only repos under the listed directories include
  `~/.config/git/identity-work` and commit with the work email. Everything
  else keeps the email from `~/.config/git/identity`. See
  [Git identity](#git-identity).

## Secrets

Anything Nix evaluates ends up in `/nix/store`, which every user on the machine
can read. Secret values therefore never go through Nix; they stay in 1Password
and are filled in on the machine.

### AWS config

`~/.aws/config` is not managed by home-manager. Each host has an
`aws-config.tpl` with the real values replaced by 1Password references:

```ini
sso_account_id = {{ op://Work/aws-sso/dev-account-id }}
```

A reference is `op://<vault>/<item>/<field>`. Only secret values need one;
regions and output formats can stay as plain text. The template is committed,
so it must never hold a real value.

**Storing the values.** For the example above, create an item `aws-sso` in the
`Work` vault with fields named `start-url`, `dev-account-id` and `dev-role`.
Names must match the references exactly; lowercase with dashes avoids quoting
problems. To get a field's exact reference, right-click it in the 1Password
app and choose Copy Secret Reference. To check one resolves:

```sh
op read op://Work/aws-sso/dev-account-id
```

**Adding a profile.** Copy a `[profile ...]` block in the template, rename it,
and point its references at new fields on the 1Password item.

**Rendering.**

```sh
eval $(op signin)
just aws-config
```

`just aws-config` runs `op inject` to write the rendered file with `0600`
permissions. It refuses to run if `op` is not signed in, or if `~/.aws/config`
is still a home-manager symlink (run `just switch` first). Run it again after
changing a template or a value in 1Password; `just switch` does not touch the
AWS config.

**New hosts.** Add `hosts/<hostname>/aws-config.tpl`; the recipe picks the
template by `hostname -s`. If a host needs static keys in
`~/.aws/credentials`, add a second template and another `op inject` line to
the `aws-config` recipe in the `justfile`.

### Git identity

This repo is public, so no email address is committed. `common.nix` sets only
the git name, and includes `~/.config/git/identity` for the email. That file
is rendered on each machine from the host's `git-identity.tpl`:

```ini
[user]
	email = {{ op://Dev/git-identity/email }}
```

**Storing the values.** Create an item `git-identity` in the host's vault (Dev
on thundercracker and skywarp, Employee on shockwave) with a field `email`.
On shockwave add a second field, `work-email`, used by
`git-identity-work.tpl` for repos under the `gitdir:` paths in its
`default.nix`.

**Rendering.**

```sh
eval $(op signin)
just git-identity
```

The recipe renders every `hosts/<hostname>/git-identity*.tpl` into
`~/.config/git/`, so `git-identity.tpl` becomes `identity` and
`git-identity-work.tpl` becomes `identity-work`. Until it has run, git refuses
to commit (`user.useConfigOnly`) rather than invent an email from the
username and hostname. Check which email a repo will use with:

```sh
git config user.email
```

Commits still carry the email in their author field, and GitHub shows it.
This only keeps it out of the files in the repo.

### SSH keys

Private keys live in 1Password and are served by its SSH agent. They are never
written to disk.

- `home/linux.nix` writes `~/.ssh/config` with `IdentityAgent
  ~/.1password/agent.sock` for all hosts, and an `Include ~/.ssh/config.local`
  at the top for per-machine hosts that should not be committed.
  `home/darwin.nix` does the same on macOS, where the socket is
  `~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock`.
- Each host's `agent.toml` limits the agent to one vault, so work and personal
  keys stay on their own machines.
- `ssh-key.pub` is the public key. It is linked into `~/.ssh/` and used with
  `IdentitiesOnly yes` for `github.com`, so ssh offers only that key.
- Git signs every commit and tag with the same key through 1Password's
  `/opt/1Password/op-ssh-sign`, which comes from the 1Password RPM or deb.
  On macOS it is `/Applications/1Password.app/Contents/MacOS/op-ssh-sign`. For GitHub to show commits as Verified, add the public key to
  GitHub a second time with key type "Signing Key".
- The allowed signers file, used by `git log --show-signature`, lists the
  key with `*` instead of an email, so it is trusted whichever email a
  commit uses.

To list the keys the agent offers:

```sh
SSH_AUTH_SOCK=~/.1password/agent.sock ssh-add -L
```

The 1Password app must be running and unlocked for ssh, git over ssh and
commit signing to work. Over a remote ssh session into the machine, use agent
forwarding from the machine you are on.

## Linux notes

The 1Password app and CLI are not installed by Nix. The app refuses CLI
connections unless `op` is owned by the `onepassword-cli` group with the setgid
bit, which files in `/nix/store` can't have. Install both from 1Password's
package repository instead (see the [main README](../README.md)).

These machines are not NixOS, so GUI apps installed by Nix need OpenGL
wrappers. `home/linux.nix` sets up nixGL and wraps Ghostty with
`config.lib.nixGL.wrap`; do the same for other GPU-using apps.
