#!/usr/bin/env bash

declare -r tool_versions="$HOME/.tool-versions"
IFS=".-" read -r _ asdf_version _ _ <<< "$(asdf version)"

get_location() {
    case "$1" in
        erlang) command -v "erl"   ;;
        rust)   command -v "rustc" ;;
        golang) command -v "go"    ;;
        *)      command -v "$pkg"  ;;
    esac
}

get_current_version() {
    local -r pkg="$1"
    location="$(get_location "$pkg")"

    if [[ -n "$location" ]]; then
        if [[ "$pkg" == "java" ]]; then
            read -r _ current_version <<< "$(javac -version  2>/dev/null)"
            [[ -n $current_version ]] && current_version="openjdk-$current_version"
        else
            read -r _ current_version <<< "$(grep "$pkg" "$tool_versions")"
        fi
    else
        current_version="" # get rid of version of previous plugin
        echo "[INFO] No current version for \"$pkg\" found. 🔔" >&2
        FEEDBACK+=( "[INFO] No current version for \"$pkg\" found. 🔔" )
    fi

    sleep 0.5
    echo "$current_version"
    return 0
}


get_latest_version() {
    local -r pkg="$1"
    version_matcher="[0-9]+(\.[0-9]+)*"

    if [[ "$pkg" == "elixir" ]]; then
        if command -v 'erl' >/dev/null; then
            read -r _ erl_version <<< "$(grep 'erlang' "$tool_versions")"
            version_matcher="$version_matcher-otp-${erl_version%%.*}"
        else
            printf "\n[ERROR] Elixir cannot be updated, erlang doesn't exist. ❌\n\n" >&2
            FEEDBACK+=("[ERROR] Elixir cannot be updated, erlang doesn't exist. ❌")
            return 1
        fi
    fi
    
    [[ "$pkg" == "java" ]] && version_matcher="openjdk-$version_matcher" # openjdk-[0-9]+(\.[0-9]+)*

    if [[ "$asdf_version" -ge 16 ]]; then
        asdf list all "$pkg"
    else
        asdf list-all "$pkg"
    fi | grep -E "^$version_matcher$" | sort -V | tail -1
}


uninstall_current_version() {
    local -r pkg="$1"
    local -r current="$2"

    if asdf uninstall "$pkg" "$current" 2>/dev/null; then
        echo "[SUCCESS] Successfully removed \"$pkg\" (v$current)! ✅"
        FEEDBACK+=("[SUCCESS] Successfully removed \"$pkg\" (v$current)! ✅")
    else
        printf "\n[ERROR] Unable to uninstall \"%s\" %s ❌\n        Was it installed using asdf?\n" "$pkg" "$current"
        FEEDBACK+=("[ERROR] Unable to uninstall \"$pkg\" $current! Was it installed using asdf? ❌")
    fi

    return 0
}


install_latest_release() {
    local -r pkg="$1"
    local -r current="$2"
    local -r latest="$3"

    if asdf install "$pkg" "$latest"; then
        if [[ -n "$current" ]]; then
            FEEDBACK+=("[SUCCESS] Successfully updated \"$pkg\" from $current to $latest! ✅ 🎉")
        else
            FEEDBACK+=("[SUCCESS] Latest \"$pkg\" (v$latest) installed! ✅ 🚀 [NEW]")
        fi

        
        if [[ "$asdf_version" -ge 16 ]]; then
            asdf set --home "$pkg" "$latest"
        else
            asdf global "$pkg" "$latest"
        fi

        asdf reshim "$pkg"

        if [[ "$pkg" == "python" ]]; then
            sleep 0.8
            printf "\n[INFO] Re-installing pynvim...\n"
            FEEDBACK+=("[INFO] Attempted to re-install pynvim. Was it successful? ❔❓") # for nvim health checks (Python provider needed for wilder)

            python -m pip uninstall -y pynvim
            echo
            python -m pip install --user pynvim
        fi

        if [[ "$pkg" == "elixir" ]]; then
            sleep 0.8
            printf "\n[INFO] Allowing mix to install Hex package manager locally...\n"
            FEEDBACK+=("[INFO] Attempted to install Hex package manager locally. Was it successful? ❔❓")

            mix local.hex --force && mix local.rebar --force
            mix archive.install hex phx_new --force # needed to use command `mix phx.new` to create new Phoenix projects.
        fi

        [[ "$pkg" == "java" ]] && FEEDBACK+=("[WARN] After a java update/install, you must manually restart the shell. 🚨❗")

        sleep 0.8
        location="$(get_location "$pkg")"
        echo "=> 📝 Location: $location"

    else
        echo "[ERROR] Unable to update \"$pkg\" to v$latest! Please manually install. ❌"
        FEEDBACK+=("[ERROR] Failed to update \"$pkg\" to v$latest! Please manually install. ❌")
        return 1
    fi

    return 0
}
