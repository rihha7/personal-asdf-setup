#!/usr/bin/env bash

# Helper to add new plugins listed in PACKAGES

add_plugin() {
    sleep 0.5

    if asdf plugin add "$1"; then
        echo "[SUCCESS] Successfully added plugin \"$1\"! 🎉"
        FEEDBACK+=("[SUCCESS] Successfully added plugin \"$1\"! 🎉")
    else
        printf "\n[ERROR] Unable to add plugin \"%s\"! ❌\n        Was it spelt correctly?\n\n" "$1"
        FEEDBACK+=("[ERROR] Failed to add plugin \"$1\"! ❌")
        FEEDBACK+=("        Was it spelt correctly?")

        return 1
    fi

    return 0
}
