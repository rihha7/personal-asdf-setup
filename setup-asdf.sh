#!/usr/bin/env bash

source utils/add-plugins.sh
source utils/update-release.sh

declare -ra PACKAGES=(java erlang elixir ruby kotlin python) 
declare -a FEEDBACK=()


load_msg() {
    sleep 1
    printf "\n%s\n" "$1"
    sleep 0.5
}


# [1] Update apt packages...
load_msg "=> [1] Update apt packages 🔄" && echo
sudo apt update -y && sudo apt upgrade -y && sudo apt autoremove -y # update distro packages --assume-yes


# [2] Update asdf plugins...
load_msg "=> [2] Update asdf plugins 🧩" && echo
asdf plugin update --all


# [3] Install new plugins, update to latest release... 
packages_list=$(printf ", %s" "${PACKAGES[@]}")
load_msg "=> [3] Install / Update versions! 🚧 (for ${packages_list:2})"
for pkg in "${PACKAGES[@]}"; do
    # 1. If package not in plugin list, add plugin
    # 2. If add plugin was successful, or package is in plugin list, run update
    
    pkg="${pkg,,}"

    sleep 0.3
    printf "\n-----------\n🛠  Starting \"%s\" update...\n" "$pkg"
    
    if ! asdf plugin list | grep -q "$pkg"; then
        sleep 0.3
        printf "\n[INFO] \"%s\" not in plugin list 🚫\n" "$pkg"
        FEEDBACK+=("[INFO] \"$pkg\" not in plugin list 🚫")
        sleep 0.5

        if ! add_plugin "$pkg"; then
            continue
        fi
    fi
    
    update_version "$pkg"
done


# [4] Output FEEDBACK to user
echo
load_msg "=> [4] Logs 🗨️"
for message in "${FEEDBACK[@]}"; do
    echo "   $message"
    sleep 0.8
done
echo ""
sleep 0.5

