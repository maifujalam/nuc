#!/usr/bin/env bash

set -euo pipefail

# ==========================================
# Minimal Ubuntu Kubernetes Node Optimization
# Ubuntu 24.04 / KVM / QCOW2
# ==========================================

DRY_RUN="${DRY_RUN:-true}"
REMOVE_PACKAGES="${REMOVE_PACKAGES:-false}"

echo "=================================="
echo " Kubernetes Node Memory Optimizer "
echo "=================================="

echo
echo "Memory BEFORE optimization:"
free -h

# ------------------------------------------
# 1. Services safe to disable if unused
# ------------------------------------------

SERVICES=(
    bluetooth.service
    cups.service
    cups-browsed.service
    avahi-daemon.service
    ModemManager.service
    whoopsie.service
    apport.service
    speech-dispatcher.service
    kerneloops.service
    colord.service
    geoclue.service
    packagekit.service
)

# ------------------------------------------
# 2. Optional systemd timers
# ------------------------------------------

TIMERS=(
    man-db.timer
    motd-news.timer
    update-notifier-download.timer
    update-notifier-motd.timer
)

# ------------------------------------------
# 3. Packages to remove if unused
# ------------------------------------------

PACKAGES=(
    snapd
    cups
    cups-browsed
    avahi-daemon
    modemmanager
    apport
    whoopsie
    popularity-contest
    speech-dispatcher
    kerneloops
    colord
    geoclue-2.0
    packagekit
)

run() {
    echo "+ $*"

    if [[ "$DRY_RUN" == "false" ]]; then
        "$@"
    fi
}

# ------------------------------------------
# 4. Disable unnecessary services
# ------------------------------------------

echo
echo "Checking unnecessary services..."

for service in "${SERVICES[@]}"; do

    if systemctl list-unit-files \
        "$service" --no-legend 2>/dev/null |
        grep -Fq "$service "; then

        echo "Found: $service"

        run systemctl disable --now "$service"

    else
        echo "Skipping: $service"
    fi

done

# ------------------------------------------
# 5. Disable unnecessary timers
# ------------------------------------------

echo
echo "Checking unnecessary timers..."

for timer in "${TIMERS[@]}"; do

    if systemctl list-unit-files \
        "$timer" --no-legend 2>/dev/null |
        grep -Fq "$timer "; then

        run systemctl disable --now "$timer"

    fi

done

# ------------------------------------------
# 6. Optional package removal
# ------------------------------------------

if [[ "$REMOVE_PACKAGES" == "true" ]]; then

    echo
    echo "Checking removable packages..."

    INSTALLED=()

    for package in "${PACKAGES[@]}"; do

        if dpkg-query -W \
            -f='${Status}' "$package" 2>/dev/null |
            grep -qx "install ok installed"; then

            INSTALLED+=("$package")

        fi

    done

    if (( ${#INSTALLED[@]} > 0 )); then

        run apt-get purge -y "${INSTALLED[@]}"

        # Review autoremove candidates separately.
        echo "Review additional unused packages with:"
        echo "apt-get -s autoremove"

    fi

fi

# ------------------------------------------
# 7. Memory report
# ------------------------------------------

echo
echo "Memory AFTER optimization:"
free -h

echo
echo "Top memory consuming processes:"
ps -eo pid,comm,rss --sort=-rss | head -15

echo
echo "Optimization completed."

if [[ "$DRY_RUN" == "true" ]]; then
    echo "DRY RUN: No changes were made."
fi

echo "Reboot recommended after applying changes."