#!/bin/bash -eu

# Show or set battery charge limit (battery conservation) using the generic
# kernel charge_control thresholds, e.g. on ThinkPads. For IdeaPads, see
# conservation_mode.sh.
#
# Usage: charge_limit.sh [on|off]

BAT_DIR="${BAT_DIR:-/sys/class/power_supply/BAT0}"
START_FILE="${BAT_DIR}/charge_control_start_threshold"
END_FILE="${BAT_DIR}/charge_control_end_threshold"

# Thresholds (percent) when the limit is enabled/disabled. The start threshold
# must be raised when disabling, otherwise charging won't begin until the
# battery has drained below the old start value.
LIMIT_START=75
LIMIT_END=80
FULL_START=95
FULL_END=100

usage() {
    echo "Usage: $(basename "${0}") [on|off]" >&2
    echo "Without arguments, show the current charge limit." >&2
}

set_threshold() {
    echo "${2}" | sudo tee "${1}" > /dev/null
}

limit_enabled() {
    [[ "$(cat "${END_FILE}")" -lt 100 ]]
}

show_status() {
    local thresholds
    thresholds="$(cat "${END_FILE}")%"
    if [ -f "${START_FILE}" ]; then
        thresholds="$(cat "${START_FILE}")-${thresholds}"
    fi

    if limit_enabled; then
        echo "Charge limit: on (${thresholds})"
    else
        echo "Charge limit: off (${thresholds})"
    fi
    echo "Battery: $(cat "${BAT_DIR}/capacity")%, $(cat "${BAT_DIR}/status")"
}

# The start threshold must stay below the end threshold, so the order of the
# writes depends on which direction the thresholds move.
enable_limit() {
    if limit_enabled; then
        echo "Charge limit is already on."
        return 0
    fi
    echo "Enabling charge limit (${LIMIT_START}-${LIMIT_END}%)."
    if [ -f "${START_FILE}" ]; then
        set_threshold "${START_FILE}" "${LIMIT_START}"
    fi
    set_threshold "${END_FILE}" "${LIMIT_END}"
}

disable_limit() {
    if ! limit_enabled; then
        echo "Charge limit is already off."
        return 0
    fi
    echo "Disabling charge limit."
    set_threshold "${END_FILE}" "${FULL_END}"
    if [ -f "${START_FILE}" ]; then
        set_threshold "${START_FILE}" "${FULL_START}"
    fi
}

main() {
    if [ ! -f "${END_FILE}" ]; then
        echo "error: unable to find charge threshold file ${END_FILE}, abort" >&2
        return 1
    fi

    case "${1:-}" in
        "")
            show_status
            ;;
        on)
            enable_limit
            ;;
        off)
            disable_limit
            ;;
        *)
            usage
            return 1
            ;;
    esac
}

main "$@"
