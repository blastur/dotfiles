# Dotfiles

This repo contains my Linux dotfiles, managed with
[Yet-Another-Dotfiles-Manager (YADM)](https://yadm.io). It assumes bash as
the main shell.

On Arch Linux, packages are normally installed by my Ansible scripts (roles
`headless`, `sway-desktop`, `i3-desktop` and `desktop-apps`). This README is
the manual fallback, and its package lists mirror those roles.

## Choosing a setup

There are two distros, Arch Linux and Ubuntu, and for each a choice of
window manager:

* **Sway** (Wayland): the default. Uses Alacritty as terminal.
* **i3** (X.org): for older machines or when X11 is needed. Uses
  rxvt-unicode as terminal.

The configs are kept as similar as possible (same font, colors and key
bindings). There is no tray applet for networking; `$mod+n` opens `nmtui` in
a floating terminal instead.

NOTE: Sway warns when the proprietary Nvidia driver is in use, which used to
be a reason to pick i3 on Nvidia machines. Recent Nvidia drivers work with
Sway; start it with `--unsupported-gpu` (or set `SWAY_UNSUPPORTED_GPU=true`)
to silence the warning.

Make sure the correct display drivers are installed for your GPU.

The setup is done in this order:

1. [Install packages](#1-install-packages) for your distro and window manager.
2. [Install the dotfiles](#2-install-the-dotfiles) using YADM.
3. [Install user tools](#3-install-user-tools-mise) using mise.

## 1. Install packages

### Arch Linux

Base packages:

    $ pacman -Sy htop unzip man-db bash openssh git udisks2 encfs python nano \
        sshfs which yadm wireguard-tools rclone

Sway:

    $ pacman -Sy sway swaybg xorg-xwayland swayidle swaylock fzf i3status \
        alacritty wl-clipboard polkit grim pulsemixer kanshi

i3:

    $ pacman -Sy i3-wm xorg-server xorg-xinit xorg-xrandr xorg-xrdb \
        xorg-xsetroot rxvt-unicode feh i3status i3lock fzf notify-osd \
        libnotify xclip scrot gxkb autorandr brightnessctl

Desktop apps:

    $ pacman -Sy syncthing keepassxc firefox networkmanager blueman

[Sublime Text](https://www.sublimetext.com/docs/linux_repositories.html#pacman)
is installed from its own package repository.

### Ubuntu

Last used on Ubuntu 24.04 and 26.04. Debian should mostly work with the same
packages (e.g. `firefox-esr` instead of `firefox`), but hasn't been used in a
while.

Base packages:

    $ apt install htop unzip man-db openssh-client git udisks2 encfs python3 \
        nano sshfs yadm wireguard-tools rclone

Sway:

    $ apt install sway swaybg xwayland swayidle swaylock fzf i3status \
        alacritty wl-clipboard grim pulsemixer kanshi

i3:

    $ apt install i3 xinit x11-xserver-utils rxvt-unicode feh i3status i3lock \
        fzf libnotify-bin xclip scrot gxkb autorandr brightnessctl

On i3, run `autorandr -c` to switch to the first detected display
configuration. It also runs automatically on suspend/resume and monitor
hotplug.

Desktop apps:

    $ apt install syncthing keepassxc firefox network-manager blueman

On Ubuntu, `firefox` is a snap. For
[Sublime Text](https://www.sublimetext.com/docs/linux_repositories.html#apt),
add its apt repository first.

## 2. Install the dotfiles

If YADM isn't installed yet, it can be run remotely via a curled pipe to
perform the initial clone (this repo includes a copy of YADM, so the remote
one is only used for the initial session):

    $ source <(curl -L bootstrap.yadm.io)

Clone the dotfiles into the homedir:

    $ yadm clone https://github.com/blastur/dotfiles.git

Set the preferred class, e.g "work". YADM automatically selects the
appropriate configs based on hostname and class.

    $ yadm config local.class work

Bootstrap the environment:

    $ yadm bootstrap

The bootstrap script (~/.config/yadm/bootstrap) asks before joining groups,
enabling services and installing tools. It:

* switches the YADM origin to the SSH URL
* updates the font cache (Iosevka is included in ~/.local/share/fonts)
* adds the user to the admin group (`wheel` on Arch, `sudo` on Ubuntu) and,
  on Ubuntu, the `i2c` group needed by ddcutil
* enables the user services syncthing, ssh-agent and wireplumber
* enables the SSH agent in KeePassXC (using ~/.local/bin/ini-edit, which
  needs python3)
* installs Claude Code and the mise tools (see below)

Finally, decrypt the sensitive files:

    $ yadm decrypt

## 3. Install user tools (mise)

Tools that aren't (yet) packaged by the distro are installed into the homedir
using [mise](https://mise.jdx.dev). The tools are listed in
~/.config/mise/config.toml and are downloaded as release binaries, so only
curl is needed.

Install mise first (to ~/.local/bin):

    $ curl https://mise.run | sh

`yadm bootstrap` asks whether to install/upgrade the tools, then runs
`mise install` and `mise upgrade` (it only warns if mise is missing). It also
installs Claude Code if missing (it updates itself). To upgrade manually:

    $ mise upgrade

The tools are put on PATH via ~/.local/share/mise/shims (see ~/.profile).
Upgrade tools using mise, not their own self-update commands.

## Optional tools

These get used automatically if installed, but nothing breaks if they are
missing. Package names are the same on Arch and Ubuntu.

| Package | WM | Purpose |
|---|---|---|
| ddcutil | both | Switch monitor input source (KVM), used by `dell_kvm_toggle.sh` (Pause key) |
| pulsemixer | i3 | Adjust volume in the terminal (already in the Sway list) |
| brightnessctl | Sway | Screen brightness function keys (already in the i3 list) |
| redshift | i3 | Adjust color tint based on location and time of day |

NOTE: On Ubuntu, redshift pulls in a lot of large dependencies
(wpa-supplicant, avahi, ...).

Without ddcutil's i2c access (`i2c-dev` module), `dell_kvm_toggle.sh` fails
with "No /dev/i2c devices exist". On Arch, the module is loaded at boot by the
ddcutil package; if it fails right after a kernel upgrade, reboot.

## Other setup

### Monitor layout

On Sway, kanshi applies the profile in ~/.config/kanshi/config that matches
the connected monitors, also on hotplug (e.g. when docking a laptop). All
machines share the same file. Profiles are written by hand: list the monitors
with `swaymsg -t get_outputs`, add a profile and run `kanshictl reload`.

On i3, autorandr does the same job. Save the current layout with
`autorandr --save <name>`.

### Laptop battery

`charge_limit.sh` shows the battery charge limit, and `charge_limit.sh on`
or `off` limits charging to 75-80% or allows charging to 100% (generic kernel
thresholds, e.g. ThinkPads). For IdeaPads, use `conservation_mode.sh`.

### Disable pc-speaker

    $ echo "blacklist pcspkr" | sudo tee -a /etc/modprobe.d/blacklist.conf

### Firefox profile

Install firefox and start it once to create a profile. Find its
location (for example via about:support) and close Firefox again.

* Delete all files in profile directory.

* Unzip ~/.local/data/firefox/profile.zip.

* Start firefox (should be running sane profile now).

profile.zip is generated from https://ffprofile.com.
