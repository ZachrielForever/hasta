# vim: set ft=make :

# ==================================================================
# hasta ujust recipes — loaded via: just --justfile <this file>
# Invocation alias lives in /etc/profile.d/hasta-ujust.sh
# ==================================================================

# Identity line + list all recipes
[group("hasta")]
default:
    @echo "hasta — ground-up bootc image for Lorica"
    @echo ""
    @just --justfile {{ justfile() }} --list

# Update everything: OS, flatpaks, firmware, brew (sequential, tolerant)
[group("system")]
update:
    #!/usr/bin/bash
    set -uo pipefail
    FAILED=()

    echo "==> [1/4] bootc upgrade"
    bootc upgrade || FAILED+=("bootc")

    echo "==> [2/4] flatpak update"
    flatpak update --system --noninteractive || FAILED+=("flatpak")

    echo "==> [3/4] firmware (fwupd)"
    fwupdmgr refresh --force 2>/dev/null || true
    fwupdmgr update --no-reboot-check 2>/dev/null || FAILED+=("firmware")

    echo "==> [4/4] brew (upgrade + cleanup)"
    BREW_BIN=""
    for cand in /home/linuxbrew/.linuxbrew/bin/brew /usr/local/bin/brew; do
        [ -x "$cand" ] && BREW_BIN="$cand" && break
    done
    if [ -n "$BREW_BIN" ]; then
        "$BREW_BIN" update || FAILED+=("brew-update")
        "$BREW_BIN" upgrade || FAILED+=("brew-upgrade")
        "$BREW_BIN" cleanup -s || true
    else
        echo "brew not found; skipping"
    fi

    # NOTE: distrobox containers are intentionally not auto-updated;
    # they are disposable by design. Recreate when stale:
    #   distrobox <name> upgrade
    echo ""
    if [ "${#FAILED[@]}" -gt 0 ]; then
        echo "Some update steps failed: ${FAILED[*]}"
        echo "Reboot to boot the new image, if one staged."
        exit 1
    fi
    echo "All update steps completed."
    echo "Reboot to boot the new image, if one staged."

# Image identity readout
[group("hasta")]
info:
    #!/usr/bin/bash
    cat /usr/share/hasta/image-info 2>/dev/null || echo "image-info missing"
    echo ""
    bootc status 2>/dev/null | head -20 || true

# Latest hasta release notes from GitHub
[group("hasta")]
changelog:
    #!/usr/bin/bash
    BODY=$(curl -s https://api.github.com/repos/ZachrielForever/hasta/releases/latest | jq -r '.body // "no releases published yet"')
    echo "$BODY" | glow - 2>/dev/null || echo "$BODY"

# Interactive fprintd enrollment walkthrough (ThinkPad reader)
[group("system")]
enroll-fingerprint:
    #!/usr/bin/bash
    echo "==> fprintd enrollment walkthrough"
    echo "This enrolls your fingerprint for the current user ($USER)."
    echo ""
    fprintd-enroll || { echo "Enrollment failed."; exit 1; }
    echo ""
    echo "Done. Test with: fprintd-verify"
    fprintd-verify

# greenboot health status
[group("system")]
greenboot-status:
    #!/usr/bin/bash
    echo "==> greenboot health status"
    greenboot status 2>/dev/null || systemctl --no-pager | grep greenboot || true
    echo ""
    echo "Healthcheck journal (tail):"
    journalctl -u greenboot-healthcheck --no-pager 2>/dev/null | tail -10

# Roll back to the previous bootc deployment (atomic recovery)
[group("system")]
rollback:
    #!/usr/bin/bash
    echo "==> Rolling back to previous deployment"
    bootc rollback
    echo "Reboot to activate the previous deployment."

# ntsync (low-latency sync-free input path) control
[group("gaming")]
ntsync ACTION="status":
    #!/usr/bin/bash
    OPTION="{{ ACTION }}"
    case "$OPTION" in
        status)
            if systemctl is-enabled ntsync-autoload >/dev/null 2>&1; then
                echo "enabled"
            else
                echo "disabled"
            fi
            modinfo ntsync >/dev/null 2>&1 && echo "module available" || echo "module missing"
            ;;
        enable)
            systemctl enable --now ntsync-autoload
            echo "ntsync enabled"
            ;;
        disable)
            systemctl disable --now ntsync-autoload
            echo "ntsync disabled"
            ;;
        help|*)
            echo "Usage: ujust ntsync [status|enable|disable]"
            ;;
    esac

# gamescope quick reference
[group("gaming")]
gamescope-info:
    #!/usr/bin/bash
    echo "==> gamescope"
    rpm -q terra-gamescope || echo "gamescope not installed"
    echo ""
    echo "Launch per-title via Steam launch options: gamescope -- %command%"
    echo "Examples:"
    echo "  gamescope -W 1920 -H 1080 -r 60 -- %command%"
    echo "  gamescope -f -e -- %command%   (fullscreen, spoof SDL)"
