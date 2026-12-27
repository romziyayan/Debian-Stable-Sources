#!/bin/bash
clear
sudo mv /etc/apt/sources.list /etc/apt/sources.list~
sudo mv /etc/apt/sources.list.d/debian.sources /etc/apt/sources.list.d/debian.sources~
sudo tee /etc/apt/sources.list.d/stable.sources > /dev/null << EOF
#Debian
Types: deb deb-src
URIs: https://deb.debian.org/debian/
Suites: stable-backports-sloppy stable-backports stable-updates stable
Components: contrib main non-free-firmware non-free
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

#Debian Security
Types: deb deb-src
URIs: https://deb.debian.org/debian-security/
Suites: stable-security
Components: contrib main non-free-firmware non-free
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

#Debian Debug
Types: deb deb-src
URIs: https://deb.debian.org/debian-debug/
Suites: stable-backports-debug stable-backports-sloppy-debug stable-debug stable-proposed-updates-debug
Components: contrib main non-free-firmware non-free
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

#Debian Security Debug
Types: deb deb-src
URIs: https://deb.debian.org/debian-security-debug/
Suites: stable-security-debug
Components: contrib main non-free-firmware non-free
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
swapFile="/swap"
sudo dd if=/dev/zero of=$swapFile bs=1M count=1025
sudo chmod 600 $swapFile
sudo mkswap -f $swapFile
sudo swapon $swapFile
echo "$swapFile swap swap defaults 0 0" | sudo tee -a /etc/fstab > /dev/null
#echo "59 23 1 * * /sbin/reboot" | sudo crontab -
sudo tee /etc/systemd/system/auto-reboot.service > /dev/null << EOF
[Unit]
Description=Auto reboot monthly.

[Service]
Type=oneshot
ExecStart=/usr/bin/systemctl reboot
EOF
sudo tee /etc/systemd/system/auto-reboot.timer > /dev/null << EOF
[Unit]
Description=Auto reboot monthly.

[Timer]
OnCalendar=monthly
Persistent=true

[Install]
WantedBy=timers.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now auto-reboot.timer
sudo apt update
sudo apt install htop btop unzip git curl wget fastfetch screen tmux tasksel traceroute apache2 apache2-doc mariadb-server mariadb-client php libapache2-mod-php php-sqlite3 php-mysql php-curl lsb-release locales python3 python3-pip python3-venv python3-dev python3-full pipx sqlite3 -y
sudo a2enmod rewrite
sudo a2enmod headers
sudo a2enmod expires
sudo a2enmod deflate
sudo systemctl restart apache2
sudo tee /var/www/html/info.php > /dev/null << EOF
<?php phpinfo(); ?>
EOF
sudo timedatectl set-timezone Asia/Jakarta
sudo tee /etc/locale.conf > /dev/null << EOF
LANG=en_US.UTF-8
LANGUAGE=en_US.UTF-8
LC_ALL=id_ID.UTF-8
EOF
sudo tee -a /etc/locale.gen > /dev/null << EOF
en_US.UTF-8 UTF-8
id_ID.UTF-8 UTF-8
EOF
sudo locale-gen
sudo tailscale funnel --bg 80
sudo systemctl reboot
