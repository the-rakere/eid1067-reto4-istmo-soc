# Paso 01: Validación de Red, FortiGate Syslog y Contenedores Docker
- **UBU-SOC (`10.10.10.20`):** `ip -br addr show ens33 && ping -c 2 10.10.10.1 && ping -c 2 10.10.10.10`
- **WIN-SRV22 (`10.10.10.10`):** `Test-NetConnection 10.10.10.20 -Port 1514` y `-Port 8088`
- **Contenedores y Syslog:** `docker ps` (5 contenedores `Up`), `/var/ossec/bin/agent_control -l` (`001` y `002` `Active`) y `sudo tcpdump -nn -i any udp port 514`.
