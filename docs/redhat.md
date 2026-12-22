# Red Hat setup

Extra steps for Fedora, RHEL, Rocky and Alma. Do these during step 2 of the
[main README](../README.md), before the first home-manager switch. The Nix
side of these machines is in [nix/home/redhat.nix](../nix/home/redhat.nix).

## 1Password

Why 1Password comes from its own repository rather than Nix is explained in
the [main README](../README.md#1password-linux).

```sh
sudo rpm --import https://downloads.1password.com/linux/keys/1password.asc
sudo sh -c 'echo -e "[1password]\nname=1Password Stable Channel\nbaseurl=https://downloads.1password.com/linux/rpm/stable/\$basearch\nenabled=1\ngpgcheck=1\nrepo_gpgcheck=1\ngpgkey=\"https://downloads.1password.com/linux/keys/1password.asc\"" > /etc/yum.repos.d/1password.repo'
sudo dnf install 1password 1password-cli
```

The RPM creates the `onepassword-cli` group, sets the setgid bit on `op` and
installs `/opt/1Password/op-ssh-sign`. Check it as the main README describes.
