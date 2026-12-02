#!/usr/bin/env bash
# ==============================================================================
# HARDENING CIS UBUNTU 24.04 LTS (UBU-SOC) - PROYECTO INTEGRADOR EID1067 (RETO 4)
# Sube postura de 53% a ~68%+ en Wazuh SCA y mejora Lynis Hardening Index (69+)
# ==============================================================================

echo "[1/9] Configurando entorno en ingles para evaluacion precisa de Wazuh SCA..."
update-locale LANG=en_US.UTF-8 2>/dev/null || true
export LC_ALL=C.UTF-8

echo "[2/9] Endureciendo GRUB, AppArmor y parametros del Kernel (sysctl)..."
chmod 0400 /boot/grub/grub.cfg 2>/dev/null || true
chown root:root /boot/grub/grub.cfg 2>/dev/null || true
if [ -f /etc/default/grub ] && ! grep -q "audit=1" /etc/default/grub; then
    sed -i 's/GRUB_CMDLINE_LINUX="\(.*\)"/GRUB_CMDLINE_LINUX="\1 apparmor=1 security=apparmor audit=1 audit_backlog_limit=8192"/' /etc/default/grub
    update-grub 2>/dev/null || true
fi

systemctl stop apport.service 2>/dev/null || true
systemctl disable apport.service 2>/dev/null || true
echo "* hard core 0" > /etc/security/limits.d/99-cis-coredump.conf

cat << 'SYSCTL' > /etc/sysctl.d/99-cis-hardening.conf
fs.suid_dumpable = 0
kernel.randomize_va_space = 2
net.ipv4.ip_forward = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.icmp_ignore_bogus_error_responses = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.tcp_syncookies = 1
net.ipv6.conf.all.accept_ra = 0
net.ipv6.conf.default.accept_ra = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0
SYSCTL
sysctl --system > /dev/null 2>&1 || true

echo "[3/9] Deshabilitando protocolos y sistemas de archivos innecesarios..."
cat << 'MOD' > /etc/modprobe.d/cis-hardening.conf
install cramfs /bin/true
install freevxfs /bin/true
install jffs2 /bin/true
install hfs /bin/true
install hfsplus /bin/true
install udf /bin/true
install usb-storage /bin/true
install dccp /bin/true
install sctp /bin/true
install rds /bin/true
install tipc /bin/true
MOD

echo "[4/9] Configurando banners legales y purgando paquetes/clientes inseguros..."
echo "Authorized uses only. All activity may be monitored and reported." > /etc/issue
echo "Authorized uses only. All activity may be monitored and reported." > /etc/issue.net
chmod 0644 /etc/issue /etc/issue.net
chown root:root /etc/issue /etc/issue.net

DEBIAN_FRONTEND=noninteractive apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get purge -y avahi-daemon cups rsync rsh-client talk telnet rpcbind ldap-utils iptables-persistent 2>/dev/null || true

echo "[5/9] Instalando y configurando auditd + reglas CIS completas (IDs 28590-28611)..."
DEBIAN_FRONTEND=noninteractive apt-get install -y auditd audispd-plugins libpam-pwquality chrony 2>/dev/null || true
systemctl enable --now chrony 2>/dev/null || true

if [ -f /etc/audit/auditd.conf ]; then
    sed -i 's/^max_log_file_action.*/max_log_file_action = keep_logs/' /etc/audit/auditd.conf
    sed -i 's/^action_mail_acct.*/action_mail_acct = root/' /etc/audit/auditd.conf
    sed -i 's/^space_left_action.*/space_left_action = email/' /etc/audit/auditd.conf
    sed -i 's/^admin_space_left_action.*/admin_space_left_action = halt/' /etc/audit/auditd.conf
fi

cat << 'AUDIT' > /etc/audit/rules.d/99-cis-hardening.rules
-w /etc/sudoers -p wa -k scope
-w /etc/sudoers.d -p wa -k scope
-a always,exit -F arch=b64 -C euid!=uid -F auid!=unset -S execve -k user_emulation
-a always,exit -F arch=b32 -C euid!=uid -F auid!=unset -S execve -k user_emulation
-a always,exit -F arch=b64 -S adjtimex,settimeofday,clock_settime -k time-change
-a always,exit -F arch=b32 -S adjtimex,settimeofday,clock_settime -k time-change
-w /etc/localtime -p wa -k time-change
-a always,exit -F arch=b64 -S sethostname,setdomainname -k system-locale
-a always,exit -F arch=b32 -S sethostname,setdomainname -k system-locale
-w /etc/hosts -p wa -k system-locale
-w /etc/issue -p wa -k system-locale
-w /etc/issue.net -p wa -k system-locale
-w /etc/network/ -p wa -k system-locale
-w /etc/networks -p wa -k system-locale
-w /etc/group -p wa -k identity
-w /etc/passwd -p wa -k identity
-w /etc/gshadow -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/security/opasswd -p wa -k identity
-w /var/log/wtmp -p wa -k session
-w /var/log/btmp -p wa -k session
-w /var/run/utmp -p wa -k session
-w /var/log/lastlog -p wa -k logins
-w /var/run/faillock -p wa -k logins
-w /etc/apparmor/ -p wa -k MAC-policy
-w /etc/apparmor.d/ -p wa -k MAC-policy
-e 2
AUDIT
augenrules --load 2>/dev/null || true
systemctl enable --now auditd 2>/dev/null || true
chmod 0755 /sbin/auditctl /sbin/aureport /sbin/ausearch /sbin/autrace /sbin/auditd /sbin/augenrules 2>/dev/null || true
chown root:root /sbin/auditctl /sbin/aureport /sbin/ausearch /sbin/autrace /sbin/auditd /sbin/augenrules 2>/dev/null || true

echo "[6/9] Configurando Journald persistente, Rsyslog y Sudo log..."
mkdir -p /var/log/journal
cat << 'JRN' > /etc/systemd/journald.conf
[Journal]
Storage=persistent
Compress=yes
ForwardToSyslog=yes
JRN
systemctl restart systemd-journald 2>/dev/null || true
echo '$FileCreateMode 0640' > /etc/rsyslog.d/99-cis.conf
systemctl restart rsyslog 2>/dev/null || true

cat << 'SUDO' > /etc/sudoers.d/99-cis-hardening
Defaults logfile="/var/log/sudo.log"
Defaults timestamp_timeout=15
SUDO
chmod 0440 /etc/sudoers.d/99-cis-hardening

echo "[7/9] Asegurando permisos de Cron, At, SSH (si existe) y cuentas..."
chmod 0600 /etc/crontab
chown root:root /etc/crontab
for d in /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly /etc/cron.d; do
    chmod 0700 "$d" 2>/dev/null || true
    chown root:root "$d" 2>/dev/null || true
done
rm -f /etc/cron.deny /etc/at.deny
touch /etc/cron.allow /etc/at.allow
chmod 0640 /etc/cron.allow /etc/at.allow
chown root:root /etc/cron.allow /etc/at.allow

if [ -f /etc/ssh/sshd_config ]; then
    chmod 0600 /etc/ssh/sshd_config
    chown root:root /etc/ssh/sshd_config
    mkdir -p /etc/ssh/sshd_config.d
    cat << 'SSH' > /etc/ssh/sshd_config.d/99-cis-hardening.conf
PermitRootLogin no
MaxAuthTries 4
PermitEmptyPasswords no
HostbasedAuthentication no
IgnoreRhosts yes
X11Forwarding no
AllowTcpForwarding no
ClientAliveInterval 300
ClientAliveCountMax 3
LoginGraceTime 60
MaxStartups 10:30:60
MaxSessions 4
LogLevel VERBOSE
Banner /etc/issue.net
SSH
    systemctl restart ssh 2>/dev/null || systemctl restart sshd 2>/dev/null || true
fi

if [ -f /etc/security/pwquality.conf ]; then
    sed -i 's/^#\?\s*minlen.*/minlen = 14/' /etc/security/pwquality.conf
    sed -i 's/^#\?\s*minclass.*/minclass = 4/' /etc/security/pwquality.conf
fi
sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS 90/' /etc/login.defs
sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS 1/' /etc/login.defs
sed -i 's/^ENCRYPT_METHOD.*/ENCRYPT_METHOD yescrypt/' /etc/login.defs
useradd -D -f 30 2>/dev/null || true

chmod 0644 /etc/passwd /etc/group
chown root:root /etc/passwd /etc/group
chmod 0640 /etc/shadow /etc/gshadow
chown root:shadow /etc/shadow /etc/gshadow
chmod 0640 /etc/shadow- /etc/gshadow- 2>/dev/null || true
chown root:shadow /etc/shadow- /etc/gshadow- 2>/dev/null || true

echo "[8/9] Activando UFW Firewall con reglas loopback CIS y puertos SOC..."
ufw --force reset >/dev/null 2>&1 || true
ufw default deny incoming
ufw default allow outgoing
ufw allow in on lo
ufw allow out on lo
ufw deny in from 127.0.0.0/8
ufw deny in from ::1
ufw allow from 10.10.10.0/24 to any port 22 proto tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 1514/tcp
ufw allow 1515/tcp
ufw allow 8088/tcp
ufw allow from 10.10.10.1 to any port 514 proto udp
ufw --force enable

echo "[9/9] Reiniciando Wazuh Agent (LC_ALL=C.UTF-8) y midiendo Lynis..."
systemctl stop wazuh-agent 2>/dev/null || true
systemctl set-environment LC_ALL=C.UTF-8
systemctl start wazuh-agent 2>/dev/null || true

echo "=================================================================="
echo "Hardening UBU-SOC finalizado. Ejecutando auditoria rapida Lynis..."
echo "=================================================================="
if command -v lynis >/dev/null 2>&1; then
    lynis audit system --quick > ~/Escritorio/lynis_despues_final.txt 2>&1 || true
    grep -E "Hardening index|Tests performed" ~/Escritorio/lynis_despues_final.txt || true
fi
