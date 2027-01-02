# This file gets sourced by bash when a new shell is started, but also by the
# display manager (if available).

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/.local/bin" ] ; then
    PATH="$HOME/.local/bin:$PATH"
fi

# set PATH so it includes tools installed by mise (see ~/.config/mise/config.toml)
if [ -d "$HOME/.local/share/mise/shims" ] ; then
    PATH="$HOME/.local/share/mise/shims:$PATH"
fi

export EDITOR="nano"
# non-standard env used by i3-sensible-terminal
export TERMINAL="urxvt"

if [ -n "$BASH_VERSION" ]; then
	# Bash-only stuff

	if [ -f "$HOME/.bashrc" ]; then
		. "$HOME/.bashrc"
	fi

	# Start desktop on tty1. DESKTOP_DEFAULT (sway | x11 | none) is set per host
	# in ~/.bash_local, which has been sourced via ~/.bashrc above.
	if [[ -z $DISPLAY && -z $WAYLAND_DISPLAY && $(tty) == "/dev/tty1" ]]; then
		case "${DESKTOP_DEFAULT:=x11}" in
			sway)
				if command -v sway >/dev/null; then
					export XKB_DEFAULT_LAYOUT=se
					exec sway --unsupported-gpu
				fi
				;;
			x11)
				if command -v startx >/dev/null; then
					exec startx
				fi
				;;
		esac
		if [[ $DESKTOP_DEFAULT != none ]]; then
			echo "Could not start desktop '$DESKTOP_DEFAULT' (unknown or not installed)" >&2
		fi
	fi
fi
