#!/bin/bash


# Define colors
BOLD_YELLOW="\e[1;93m"
GREEN_BG_WHITE_TXT="\e[97;42m"
RED_BG_WHITE_TXT="\e[97;41m"
RESET="\e[0m"

# Define prompts for user input
INFO_NET="$BOLD_YELLOW
Local network:
 * 192.168.1.0 - network address
 * /24 - subnet mask
Example: 192.168.1.0/24
$RESET"

INFO_PORT="$BOLD_YELLOW
Ports:
 * SSH (22)
 * HTTP (80)
 * HTTPS (443)
Example: 22 80 443
$RESET"

# Read user input
echo -e "$INFO_NET"
read -p "Enter the local network IP range allowed to access this machine: " LOCAL_NET

echo -e "$INFO_PORT"
read -p "Enter the ports that should be accessible in the LAN: " LOCAL_PORTS

# Set variable
PACKAGES="iptables netfilter-persistent"
LOCAL_NET=$(echo $LOCAL_NET)
LOCAL_PORTS=$(echo $LOCAL_PORTS | tr ',' ' ')

# Check if packages iptables netfilter-persistent are installed
check_packages() {

    for pkg in $PACKAGES; do
        if dpkg -l | grep -q "$pkg"; then
            echo -e "$GREEN_BG_WHITE_TXT $pkg installed! $RESET"
        else
            echo -e "$RED_BG_WHITE_TXT $pkg is not installed, installing... $RESET"
            dpkg --configure -a; sudo apt update && sudo apt -y install netfilter-persistent
            if dpkg -l | grep -q "$pkg"; then
                echo -e "$GREEN_BG_WHITE_TXT $pkg installed! $RESET"
            else
                echo -e "$RED_BG_WHITE_TXT $pkg is not installed, EXIT! $RESET"
                exit 1
            fi
        fi
    done

}

# Set firewall rules
set_firewall_rules() {

    echo "[*] Setting up basic iptables rules..."

    # Delete all curent rules
    iptables -F
    # Delete all custom user-defined chains
    iptables -X

    # Block all inbound packets by default
    iptables -P INPUT DROP
    # Disable routing/forwarding through this host
    iptables -P FORWARD DROP
    # Block all outbound packets by default
    iptables -P OUTPUT DROP

    # Allow all incoming traffic on the loopback interface
    iptables -A INPUT -i lo -j ACCEPT
    # Allow all outgoing traffic on the loopback interface
    iptables -A OUTPUT -o lo -j ACCEPT

    for PORT in $LOCAL_PORTS; do
        # Allow incoming TCP connections from the local network to specific specified ports for new and established sessions.
        iptables -A INPUT -p tcp -s $LOCAL_NET --dport $PORT -m state --state NEW,ESTABLISHED -j ACCEPT
    done

    # Allow outgoing TCP traffic back to the local network for already established connections
    iptables -A OUTPUT -p tcp -d $LOCAL_NET -m state --state ESTABLISHED -j ACCEPT

    # Log dropped incoming packets to syslog (limited to 5 logs per minute to prevent log flooding) with a specific prefix.
    iptables -A INPUT -m limit --limit 5/min -j LOG --log-prefix "IPTABLES-DROP-IN: " --log-level 7
    # Log dropped outgoing packets to syslog (limited 5 per minute) with specific prefix.
    iptables -A OUTPUT -m limit --limit 5/min -j LOG --log-prefix "IPTABLES-DROP-OUT: " --log-level 7

    echo "[+] Firewall rules updated"

}

echo ""
check_packages
echo ""
set_firewall_rules

# Save active firewall rules to survive reboot
sudo netfilter-persistent save

