# Paso 01: Validación de Red (`VMnet2`), FortiGate Syslog y Servicios Docker

## 1. Direccionamiento y conectividad en `UBU-SOC` (`10.10.10.20`)
**Comando (Bash en `UBU-SOC`):**
```bash
ip -br addr show ens33 && ip route | grep default
ping -c 2 10.10.10.1 && ping -c 2 10.10.10.10 && ping -c 2 8.8.8.8
```
**Resultado esperado:**
```text
ens33            UP             10.10.10.20/24
default via 10.10.10.1 dev ens33 proto static
2 packets transmitted, 2 received, 0% packet loss
```

## 2. Conectividad hacia Wazuh (`1514`) y GLPI (`8088`) desde `WIN-SRV22`
**Comando (PowerShell Administrador en `WIN-SRV22`):**
```powershell
Test-NetConnection -ComputerName 10.10.10.20 -Port 1514
Test-NetConnection -ComputerName 10.10.10.20 -Port 8088
```
**Resultado esperado:**
```text
ComputerName     : 10.10.10.20
RemotePort       : 1514   # (y 8088 en la segunda prueba)
TcpTestSucceeded : True
```

## 3. Estado de los 5 contenedores activos (`UBU-SOC`)
**Comando (Bash en `UBU-SOC`):**
```bash
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
```
**Resultado esperado:**
```text
NAMES                           IMAGE                            STATUS
single-node-wazuh.manager-1     wazuh/wazuh-manager:4.8.0        Up
single-node-wazuh.indexer-1     wazuh/wazuh-indexer:4.8.0        Up
single-node-wazuh.dashboard-1   wazuh/wazuh-dashboard:4.8.0      Up
glpi_app                        diouxx/glpi:latest               Up
glpi_db                         mariadb:10.11                    Up
```

## 4. Agentes registrados en Wazuh Manager y servicios locales (`UBU-SOC`)
**Comando (Bash en `UBU-SOC`):**
```bash
sudo docker exec single-node-wazuh.manager-1 /var/ossec/bin/agent_control -l
sudo systemctl is-active wazuh-agent glpi-agent
```
**Resultado esperado:**
```text
Wazuh agent_control. List of available agents:
   ID: 000, Name: wazuh.manager (server), IP: 127.0.0.1, Active/Local
   ID: 001, Name: agente-win, IP: 10.10.10.10, Active
   ID: 002, Name: UBU-SOC, IP: 10.10.10.20, Active
active
active
```

## 5. Validación en vivo de Syslog desde `FortiGate-VM64` (`UDP/514`)
**Comando en FortiGate CLI:**
```text
show log syslogd setting
```
**Resultado esperado en FortiGate:**
```text
config log syslogd setting
    set status enable
    set server "10.10.10.20"
    set source-ip "10.10.10.1"
end
```
**Comando en `UBU-SOC` (captura de 2 paquetes con salida inmediata `-l`):**
```bash
sudo tcpdump -nn -l -i ens33 -c 2 udp port 514
```
**Resultado esperado en `UBU-SOC`:**
```text
tcpdump: verbose output suppressed, use -v[v]... for full protocol decode
listening on ens33, link-type EN10MB (Ethernet), snapshot length 262144 bytes
22:07:03.898085 IP 10.10.10.1.22809 > 10.10.10.20.514: SYSLOG local7.notice, length: 530
22:07:03.898086 IP 10.10.10.1.22809 > 10.10.10.20.514: SYSLOG local7.notice, length: 530
2 packets captured
2 packets received by filter
0 packets dropped by kernel
```
