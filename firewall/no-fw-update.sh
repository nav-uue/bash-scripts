#!/bin/bash


echo "[*] $(date): Starting secure system upgrade procedure..."

# 1. TEMPORARILY OPEN PORTS FOR UPGRADE (insert rules at the top of the chains)
# Allow DNS traffic (UDP 53)
iptables -I OUTPUT 1 -p udp --dport 53 -m state --state NEW,ESTABLISHED -j ACCEPT
iptables -I INPUT 1 -p udp --sport 53 -m state --state ESTABLISHED -j ACCEPT

# Allow outbound HTTP/HTTPS traffic (TCP 80, 443)
iptables -I OUTPUT 2 -p tcp -m multiport --dports 80,443 -m state --state NEW,ESTABLISHED -j ACCEPT
iptables -I INPUT 2 -p tcp -m multiport --sports 80,443 -m state --state ESTABLISHED -j ACCEPT

echo "[+] Upgrade window is open. Launching package manager..."

# 2. RUN SYSTEM UPGRADE (Ubuntu/Debian example)
dpkg --configure -a
apt-get update && apt-get upgrade -y

# 3. ENFORCE PORT CLOSURE
# Delete exactly the same rules that were added above
echo "[-] Closing the upgrade window, returning to full isolation..."
iptables -D OUTPUT -p udp --dport 53 -m state --state NEW,ESTABLISHED -j ACCEPT
iptables -D INPUT -p udp --sport 53 -m state --state ESTABLISHED -j ACCEPT
iptables -D OUTPUT -p tcp -m multiport --dports 80,443 -m state --state NEW,ESTABLISHED -j ACCEPT
iptables -D INPUT -p tcp -m multiport --sports 80,443 -m state --state ESTABLISHED -j ACCEPT

echo "[+] $(date): Upgrade complete. Internet access is fully blocked again."

