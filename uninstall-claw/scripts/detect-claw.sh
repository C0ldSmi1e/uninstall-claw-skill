#!/usr/bin/env bash
# Detect installed Claw-family AI assistant tools
# This script is read-only — it never modifies your system

set -euo pipefail

CLAW_TOOLS=("openclaw" "nanoclaw" "zeroclaw" "picoclaw" "ironclaw" "tinyclaw" "nullclaw")
FOUND_ANYTHING=false

echo "========================================"
echo "  Claw Tools Detection Report"
echo "========================================"
echo ""
echo "Scanning your system for Claw-family AI tools..."
echo ""

# --- Detect OS ---
OS="unknown"
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "linux"* ]]; then
    OS="linux"
fi
echo "Platform: $OS"
echo ""

# --- 1. Check for binaries in PATH ---
echo "--- Binaries in PATH ---"
found_bin=false
for tool in "${CLAW_TOOLS[@]}"; do
    bin_path=$(which "$tool" 2>/dev/null || true)
    if [[ -n "$bin_path" ]]; then
        echo "  FOUND: $tool -> $bin_path"
        found_bin=true
        FOUND_ANYTHING=true
    fi
done
if [[ "$found_bin" == false ]]; then
    echo "  (none found)"
fi
echo ""

# --- 2. Check config/state directories ---
echo "--- Config/State Directories ---"
found_dir=false
CONFIG_DIRS=(
    "$HOME/.openclaw"
    "$HOME/.nanoclaw"
    "$HOME/.zeroclaw"
    "$HOME/.config/zeroclaw"
    "$HOME/.picoclaw"
    "$HOME/.ironclaw"
    "$HOME/.tinyclaw"
    "$HOME/.nullclaw"
)
for dir in "${CONFIG_DIRS[@]}"; do
    if [[ -d "$dir" ]]; then
        size=$(du -sh "$dir" 2>/dev/null | cut -f1 || echo "unknown")
        echo "  FOUND: $dir ($size)"
        found_dir=true
        FOUND_ANYTHING=true
    fi
done
if [[ "$found_dir" == false ]]; then
    echo "  (none found)"
fi
echo ""

# --- 3. Check for macOS LaunchAgents ---
if [[ "$OS" == "macos" ]]; then
    echo "--- macOS LaunchAgents ---"
    found_agent=false
    for plist in "$HOME"/Library/LaunchAgents/*claw* 2>/dev/null; do
        if [[ -f "$plist" ]]; then
            echo "  FOUND: $plist"
            # Check if loaded
            label=$(basename "$plist" .plist)
            if launchctl list "$label" &>/dev/null; then
                echo "         (currently LOADED)"
            else
                echo "         (not loaded)"
            fi
            found_agent=true
            FOUND_ANYTHING=true
        fi
    done
    if [[ "$found_agent" == false ]]; then
        echo "  (none found)"
    fi
    echo ""
fi

# --- 4. Check for Linux systemd services ---
if [[ "$OS" == "linux" ]]; then
    echo "--- Systemd Services ---"
    found_svc=false
    for svc in $(systemctl list-unit-files 2>/dev/null | grep -i claw | awk '{print $1}'); do
        status=$(systemctl is-active "$svc" 2>/dev/null || echo "inactive")
        echo "  FOUND: $svc ($status)"
        found_svc=true
        FOUND_ANYTHING=true
    done
    if [[ "$found_svc" == false ]]; then
        echo "  (none found)"
    fi
    echo ""
fi

# --- 5. Check for Docker containers/images ---
if command -v docker &>/dev/null; then
    echo "--- Docker Artifacts ---"
    found_docker=false

    # Containers (running and stopped)
    while IFS= read -r line; do
        if [[ -n "$line" ]]; then
            echo "  CONTAINER: $line"
            found_docker=true
            FOUND_ANYTHING=true
        fi
    done < <(docker ps -a --format '{{.Names}} ({{.Status}})' 2>/dev/null | grep -i claw || true)

    # Images
    while IFS= read -r line; do
        if [[ -n "$line" ]]; then
            echo "  IMAGE: $line"
            found_docker=true
            FOUND_ANYTHING=true
        fi
    done < <(docker images --format '{{.Repository}}:{{.Tag}} ({{.Size}})' 2>/dev/null | grep -i claw || true)

    if [[ "$found_docker" == false ]]; then
        echo "  (none found)"
    fi
    echo ""
else
    echo "--- Docker Artifacts ---"
    echo "  (docker not installed, skipping)"
    echo ""
fi

# --- 6. Check npm/pnpm/bun globals ---
echo "--- Package Manager Globals ---"
found_pkg=false
for tool in "${CLAW_TOOLS[@]}"; do
    if command -v npm &>/dev/null && npm ls -g "$tool" &>/dev/null 2>&1; then
        echo "  FOUND (npm): $tool"
        found_pkg=true
        FOUND_ANYTHING=true
    fi
    if command -v pnpm &>/dev/null && pnpm ls -g "$tool" &>/dev/null 2>&1; then
        echo "  FOUND (pnpm): $tool"
        found_pkg=true
        FOUND_ANYTHING=true
    fi
    if command -v bun &>/dev/null && bun pm ls -g 2>/dev/null | grep -q "$tool"; then
        echo "  FOUND (bun): $tool"
        found_pkg=true
        FOUND_ANYTHING=true
    fi
done
if [[ "$found_pkg" == false ]]; then
    echo "  (none found)"
fi
echo ""

# --- 7. Check cargo installs ---
if command -v cargo &>/dev/null; then
    echo "--- Cargo Installs ---"
    found_cargo=false
    for tool in "${CLAW_TOOLS[@]}"; do
        if cargo install --list 2>/dev/null | grep -q "^$tool "; then
            echo "  FOUND (cargo): $tool"
            found_cargo=true
            FOUND_ANYTHING=true
        fi
    done
    if [[ "$found_cargo" == false ]]; then
        echo "  (none found)"
    fi
    echo ""
fi

# --- 8. Check running processes ---
echo "--- Running Processes ---"
found_proc=false
while IFS= read -r line; do
    if [[ -n "$line" ]]; then
        echo "  RUNNING: $line"
        found_proc=true
        FOUND_ANYTHING=true
    fi
done < <(ps aux 2>/dev/null | grep -i claw | grep -v grep | grep -v "detect-claw" || true)
if [[ "$found_proc" == false ]]; then
    echo "  (none found)"
fi
echo ""

# --- 9. Check shell profiles for claw references ---
echo "--- Shell Profile References ---"
found_profile=false
PROFILE_FILES=("$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.zshrc" "$HOME/.profile" "$HOME/.zprofile")
for profile in "${PROFILE_FILES[@]}"; do
    if [[ -f "$profile" ]]; then
        matches=$(grep -in "claw" "$profile" 2>/dev/null || true)
        if [[ -n "$matches" ]]; then
            echo "  FOUND in $profile:"
            echo "$matches" | while IFS= read -r line; do
                echo "    $line"
            done
            found_profile=true
            FOUND_ANYTHING=true
        fi
    fi
done
if [[ "$found_profile" == false ]]; then
    echo "  (none found)"
fi
echo ""

# --- Summary ---
echo "========================================"
if [[ "$FOUND_ANYTHING" == true ]]; then
    echo "  Claw tools detected on this system."
    echo "  Review the findings above."
else
    echo "  Your system looks clean!"
    echo "  No Claw tools were detected."
fi
echo "========================================"
