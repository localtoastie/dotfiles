# macOS setup

For Apple silicon Macs (soundwave, laserbeak). Do steps 1–5 in order on a
fresh machine, then [clone and switch](../README.md#clone-and-switch). The
Nix side of these machines is in [nix/home/darwin.nix](../nix/home/darwin.nix).

## 1. Install the command line tools

macOS has no git until Apple's command line tools are installed. This opens a
dialog; click Install and wait for it to finish:

```sh
xcode-select --install
```

just comes from Nix on macOS (`home/darwin.nix`), so it doesn't need
installing here.

## 2. Install Nix

Use the Determinate Systems installer. On macOS it creates a separate APFS
volume for `/nix`, enables flakes by default and includes an uninstaller
(`/nix/nix-installer uninstall`).

```sh
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Open a new terminal so `nix` is on your `PATH`, then check it:

```sh
nix --version
```

## 3. Set the hostname

`just` picks the config named `<username>@<short hostname>` from
`nix/flake.nix`, so the Mac's name must match a host there. macOS keeps three
names; set all three:

```sh
sudo scutil --set ComputerName soundwave
sudo scutil --set LocalHostName soundwave
sudo scutil --set HostName soundwave
hostname -s    # should print soundwave
```

## 4. Default shell

Nothing to do: zsh is already the default shell on macOS.

## 5. Install 1Password

Install the 1Password app from the Mac App Store or
<https://1password.com/downloads/mac>, then the CLI with 1Password's own
installer from <https://developer.1password.com/docs/cli/get-started/>. Don't
use Nix for either: the app only lets the CLI connect when `op` is installed
where 1Password expects it (`/usr/local/bin`).

Sign in to the app and turn on Settings → Developer → "Use the SSH agent" and
"Integrate with 1Password CLI". The SSH agent's socket on macOS is
`~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock`, and
`home/darwin.nix` points ssh at it.

Check the CLI:

```sh
op --version
```

## Next

[Clone and switch](../README.md#clone-and-switch), then come back for the
extras below.

## Optional extras

### Mac App Store apps (Final Cut Pro)

App Store apps can't come from Nix, but the list of them is kept in the
config: `masApps` in each host's file (for example
[nix/hosts/soundwave/default.nix](../nix/hosts/soundwave/default.nix)), as
name = App Store ID. `just mas` installs them with
[mas](https://github.com/mas-cli/mas), the App Store's command line, which
home-manager installs on Macs. soundwave lists Final Cut Pro.

1. Open the App Store and sign in with your Apple Account (bottom left). mas
   can't sign in for you.
2. Buy Final Cut Pro in the App Store once. mas can't buy paid apps; it can
   only install apps your Apple Account already owns. If you haven't decided
   yet, Apple's free trial at <https://www.apple.com/final-cut-pro/trial/>
   installs the same app, and buying it later keeps your libraries.
3. After the first switch, install everything on the list:

   ```sh
   cd ~/git/localtoastie/dotfiles/nix
   just mas
   ```

   mas asks for your password, because installing needs root.

To add another app, find its ID and add it to `masApps`:

```sh
mas search "Logic Pro"
```

Then commit, and run `just mas` on the Mac. Updates come through the App
Store as usual (or `mas update`).
