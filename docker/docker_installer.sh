#!/bin/bash


# Define colors
BOLD_YELLOW="\e[1;93m"
RESET="\e[0m"

# Define your OS, OS release codename, and architecture.
OS=`lsb_release -a | grep "ID" | awk '{print tolower($NF)}'`
CODENAME=$(lsb_release -a | grep "Codename" | awk '{print $2}')
ARCH=$(dpkg --print-architecture)

# Get real url for our linux distribution.
URL="https://download.docker.com/linux/$OS/dists/$CODENAME/pool/stable/$ARCH/"

# Show info
echo -e ""
echo -e "$BOLD_YELLOW OS: $OS $RESET"
echo -e "$BOLD_YELLOW CODENAME: $CODENAME $RESET"
echo -e "$BOLD_YELLOW ARCH: $ARCH $RESET"
echo -e "\n$BOLD_YELLOW URL: $URL $RESET\n"

# Default name of docker packages
DEFAULT_DOCKER_PACKAGES="containerd.io docker-ce docker-ce-cli docker-buildx-plugin docker-compose-plugin"
# Variable for the latest versions of Docker packages.
DOCKER_PKG=""

# Search for the latest Docker package name.
for pkg in $DEFAULT_DOCKER_PACKAGES; do

    # Fetch the page, extract filenames matching the package, sort them, and pick the last one
    name=$(curl -s "$URL" | grep -oE "href=\"${pkg}_[^\"]+\"" | sed 's/href="//;s/"//' | sort -V | tail -n 1)

    # If the package exists, put it into the DOCKER_PKG variable.
    if [ -n "$name" ]; then
        DOCKER_PKG="$DOCKER_PKG $name"
    else
        echo "Could not find latest version for $pkg (Verify OS/Codename)"
    fi

done

if [ $(echo "$DOCKER_PKG" | wc -w) = "5" ]; then

    # create folder in /tmp if not exist.
    mkdir -p /tmp/docker-packages
    if [ -d "/tmp/docker-packages" ]; then
        # downloading all packages.
        for pkg in $DOCKER_PKG; do
            wget -O /tmp/docker-packages/$pkg "$URL$pkg"
        done
    fi
    # Check the status of downloading and installing packages.
    if [ $(ls -1 /tmp/docker-packages | wc -l) = "5" ]; then

        echo -e "\nAll packages download!!!\n"

        # get the user`s answer
        read -p "Do you whant to continue, install docker packages? (y/n): " answer

        # set to lowercase
        answer=$(echo "$answer" | tr '[:upper:]' '[:lower:]')

        # check the answer
        if [ "$answer" != "y" ] && [ "$answer" != "yes" ]; then
            echo "Installation cancelled by user."
            exit 1
        fi

        echo -e " "
        # fix the broken packages if it exists.
        sudo dpkg --configure -a
        # update system and install packages.
        sudo apt update -y > /dev/null 2>&1
        sudo apt -y install /tmp/docker-packages/*.deb

        echo -e "\nChecking package status: \n"
        for pkg in $DEFAULT_DOCKER_PACKAGES; do
           dpkg -l | grep -q "$pkg" && echo " * $pkg installed." || echo " * $pkg is not installed!!!"
        done

        echo -e "\n ---------- FINISH!!! ---------- \n"

    fi
fi
