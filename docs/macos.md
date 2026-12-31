# macOS setup

Setup for Apple silicon Macs (soundwave). This page replaces steps 1–4 of the
[main README](../README.md); do these instead, then continue from
[step 5](../README.md#5-clone-and-switch). The Nix side of these machines is
in [nix/home/darwin.nix](../nix/home/darwin.nix).

## 1. Install the command line tools

macOS has no git until Apple's command line tools are installed. This opens a
dialog; click Install and wait for it to finish:

```sh
xcode-select --install
```

zsh is already the default shell on macOS, so step 4 of the main README isn't
needed. just comes from Nix (`home/darwin.nix`), so it doesn't need
installing either.

## 2. Install Nix

Use the same Determinate Systems installer as on Linux. On macOS it creates a
separate APFS volume for `/nix` and includes an uninstaller
(`/nix/nix-installer uninstall`).

```sh
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Open a new terminal so `nix` is on your `PATH`, then check it:

```sh
nix --version
```

## 3. Set the hostname

`just` picks the config named `<username>@<short hostname>`, so the Mac's
names must match `soundwave`. macOS keeps three of them; set all three:

```sh
sudo scutil --set ComputerName soundwave
sudo scutil --set LocalHostName soundwave
sudo scutil --set HostName soundwave
hostname -s    # should print soundwave
```

## 4. 1Password

Install the 1Password app from the Mac App Store or
<https://1password.com/downloads/mac>, then the CLI with 1Password's own
installer from <https://developer.1password.com/docs/cli/get-started/>. Don't
use Nix for either: the app only lets the CLI connect when `op` is installed
where 1Password expects it (`/usr/local/bin`).

In the app, turn on Settings → Developer → "Use the SSH agent" and "Integrate
with 1Password CLI". The SSH agent's socket on macOS is
`~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock`, and
`home/darwin.nix` points ssh at it.

Check the CLI:

```sh
op --version
```

Now go back to [step 5 of the main README](../README.md#5-clone-and-switch).

## Mac App Store apps (Final Cut Pro)

App Store apps can't come from Nix, but the list of them is kept in the
config: `masApps` in [nix/hosts/soundwave/default.nix](../nix/hosts/soundwave/default.nix),
as name = App Store ID. `just mas` installs them with
[mas](https://github.com/mas-cli/mas), the App Store's command line, which
home-manager installs on Macs. soundwave lists Final Cut Pro.

1. Open the App Store and sign in with your Apple Account (bottom left). mas
   can't sign in for you.
2. Buy Final Cut Pro in the App Store once. mas can't buy paid apps; it can
   only install apps your Apple Account already owns. If you haven't decided
   yet, Apple's free trial at <https://www.apple.com/final-cut-pro/trial/>
   installs the same app, and buying it later keeps your libraries.
3. After the first `just switch`, install everything on the list:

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

## VS Code font

VS Code isn't installed by Nix on macOS. If you install it, the font settings
from [step 6 of the main README](../README.md#6-set-the-vs-code-font) go in
`~/Library/Application Support/Code/User/settings.json` instead.
