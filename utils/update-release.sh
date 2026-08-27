#!/usr/bin/env bash

source utils/update-helpers.sh

# Helper to update current plugin version to latest release

update_version() {
    local -r pkg="$1"
    sleep 0.6

    # 1. user doesn't have an existing version ✅
    # 2. user has an existing version but version is old ✅
    # 3. user has an existing version but version is already the latest ✅


    # [1] Check if user has existing version (avoids ~/.tool_versions as condition as it gives a false positive)
    current_version="$(get_current_version "$@" 2>/dev/null)"
    get_current_version "$@" >/dev/null

    
    # [2] Get latest version
    latest="$(get_latest_version "$@" 2>/dev/null)"
    if get_latest_version "$@" >/dev/null; then
        sleep 0.6
        printf "📝 Latest stable version: %s %s\n" "$pkg" "$latest"
    else
        printf "[ERROR] Unable to find latest version! ❌\n        Please check regex or asdf list-all.\n"
        FEEDBACK+=("[ERROR] Failed to find latest version! ❌")
        FEEDBACK+=("        Please check regex or asdf list-all.")
        return 1
    fi

    # [3] Get latest
    if [[ "$current_version" == "$latest" ]]; then
        sleep 0.8
        echo "[INFO] \"$pkg\" already up to date... ❎"
        sleep 0.8
        echo "⚙️ cancelling update for $pkg $latest..."
        FEEDBACK+=( "[SUCCESS] \"${pkg^}\" already up to date (v$latest). ❎" )
        return 0
    fi


    # [4] Uninstall current release...
    if [[ -n "$current_version" ]]; then
        sleep 0.8
        uninstall_current_version "$1" "$current_version"
    fi


    # [5] Install latest release
    echo && sleep 0.8
    install_latest_release "$pkg" "$current_version" "$latest"
}
