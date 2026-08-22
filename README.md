# 🛠️ Bash Automation Scripts

A collection of production-ready Bash scripts designed to automate daily routine tasks, system administration, network diagnostics, and Docker management.

## 📂 Repository Structure

Scripts are organized into specialized directories based on their specific use cases:

```text
.
├── docker/          # Install packages, container management, cleanup, and optimization
├── firewall/        # Configure firewall rules and restrict port access
```

---

## 🚀 Script Directory

### 🐳 Docker (`/docker`)
*   `docker_installer.sh` — Install Docker packages from official website.

### 🌐 Firewall (`/firewall`)
*   `fw-init.sh` — Configure iptables to block all traffic except local network and selected ports.
*   `no-fw-update.sh` — Allow system updates through firewall rules.

---

## ⚙️ Prerequisites
*   **OS:** Linux (Ubuntu / Debian)
*   **Shell:** `bash` (version 4.0 or higher recommended)

## 📝 License
This project is open-source and available under the [MIT License]
