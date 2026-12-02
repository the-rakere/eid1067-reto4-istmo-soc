# E4 – Informe de Postura Inicial/Final, 10 Controles y 151 CVEs

**Organización:** Instituto Universitario del Pacífico · **Objetivos:** 3 y 5 (`NIST CSF 2.0`)

## 1. Análisis de Evidencias de Línea Base (Wazuh SCA)

### 1.1 Línea Base Ubuntu Server (`UBU-SOC` – `10.10.10.20`)
![Línea Base SCA UBU-SOC](../evidencias/capturas/linea-base-ubuntu.jpeg)

* **Lectura de la captura (22/11/2026 13:38):** *CIS Ubuntu Linux 24.04 LTS Benchmark v1.0.0* (`182` checks: **33 Passed**, **128 Failed**, **21 Not applicable**) = **20 %** inicial.
* **Normalización técnica:** El idioma español del sistema hacía fallar expresiones regulares del benchmark; al fijar `LC_ALL=C.UTF-8` en `wazuh-agent`, la base limpia quedó en **53 %** (`86` pasados / `76` fallidos).

### 1.2 Línea Base Windows Server (`WIN-SRV22` – `10.10.10.10`)
![Línea Base SCA WIN-SRV22](../evidencias/capturas/linea-base-windows.jpeg)

* **Lectura de la captura (22/11/2026 13:10):** *CIS Microsoft Windows Server 2022 Benchmark v1.0.0* (`342` checks: **108 Passed**, **231 Failed**, **3 Not applicable**) = **31 %** inicial.
* **Hallazgos iniciales:** Fallaban las políticas de contraseñas y bloqueo de cuenta (`IDs 27000+`), SMBv1 habilitado y directivas de auditoría avanzada.

## 2. Comparativa Antes vs. Después (`>= +15 pp`) y 10 Controles

| Activo | Herramienta | Inicial (22/11) | Base Limpia | Final (v3.0) | Mejora Total / Limpia | Estado |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **UBU-SOC (`10.10.10.20`)** | Wazuh SCA | `20 %` | `53 %` | **`71 %`** | **`+51 pp` / `+18 pp`** | Cumple |
| **WIN-SRV22 (`10.10.10.10`)** | Wazuh SCA | `31 %` | `56 %` | **`71 %`** | **`+40 pp` / `+15 pp`** | Cumple |
| **UBU-SOC (`10.10.10.20`)** | Lynis Audit | `60` | `69` | **`69+`** | **`+9 pts`** | Referencia |

**10 Controles Priorizados Aplicados:** (1) Política de contraseñas `net accounts` (`WIN-SRV22`); (2) Bloqueo de cuenta contra fuerza bruta; (3) Deshabilitar Invitado, SMBv1 y LLMNR; (4) Windows Firewall en 3 perfiles y UAC estricto; (5) Auditoría `auditpol` y línea de comandos; (6) Endurecimiento SSH (`PermitRootLogin no`) en `UBU-SOC`; (7) Firewall `UFW` restrictivo; (8) Parámetros `sysctl` y `modprobe`; (9) Reglas `auditd` y `umask 027`; (10) Cambio de contraseñas por defecto de **GLPI**.

## 3. Priorización de 151 CVEs por Riesgo (`CVSS x Criticidad`)
Se indexaron **151 CVEs** (**82** en `WIN-SRV22` y **51** accionables en `UBU-SOC`, descartando falso positivo de CPE en `firefox` Snap). Con los factores de criticidad (`1.25` en `UBU-SOC` y `1.20` en `WIN-SRV22`), destacan `CVE-2023-3326` (`sssd`, Riesgo **12.25**), `CVE-2024-23653` (`docker.io`, Riesgo **12.25**), `CVE-2023-38545` (`WIN-SRV22 curl`, Riesgo **11.76**) y `7-Zip 19.00` (desinstalado tras evidenciar su detección).
