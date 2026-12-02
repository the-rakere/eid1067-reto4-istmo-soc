# POL-TI-004 v1.1 – Política de Uso Aceptable y Software Autorizado (Lista Blanca)

**Organización:** Instituto Universitario del Pacífico · **Entregable:** E4-POL (Objetivo 4)
**Asignatura:** Técnicas de Seguridad Informática I (EID1067) · **Equipo:** Lightning Wolves

## 1. Control del Documento y Metadatos
| Metadato | Detalle Institucional y Técnico |
| :--- | :--- |
| **Código / Versión** | `POL-TI-004` · **Versión 1.1** (Vigencia: 1 de diciembre de 2026) |
| **Clasificación** | Uso Interno Institucional |
| **Marcos Normativos** | NIST CSF 2.0 (`GV.PO`, `ID.AM`, `PR.PS`, `DE.CM`), CIS Controls v8 (Control 2) y **Ley 81 de 2019** (Panamá) |
| **Autores** | Allan Caballero (Red/Hardening/CDB) · Mery Solis (SOC/Wazuh) · Daniela González (Gobierno/GLPI) |

## 2. Propósito y Alcance
Establecer las normas obligatorias de uso aceptable y la **línea base de software autorizado (lista blanca)** para mitigar riesgos de ejecución de código malicioso, criptominería no autorizada (`cryptojacking`), fuga de datos y brechas bajo la **Ley 81 de 2019**. Aplica a todos los servidores (`WIN-SRV22`, `UBU-SOC`), estaciones, dispositivos móviles institucionales/BYOD registrados en **CMDB GLPI**, contenedores Docker (`10.10.10.0/24`) y todos los usuarios (docentes, administrativos, técnicos e investigadores).

## 3. Principios de Uso Aceptable y Monitoreo Continuo
* **Exclusividad Operativa y Académica:** Se prohíbe el uso de recursos institucionales para fines lucrativos privados, minería de criptomonedas (`MITRE T1496`), alojamiento de servicios no aprobados y evasión de controles del perímetro (**FortiGate-VM**).
* **Integridad y Credenciales:** Solo personal autorizado instala software. Las credenciales son personales e intransferibles; toda sesión debe bloquearse al ausentarse.
* **Monitoreo (Ley 81 de 2019):** Auditoría continua mediante **FortiGate Syslog (`UDP/514`)**, **Microsoft Sysmon** (procesos ID `1` y DNS ID `22`) y **Wazuh Syscollector**.

## 4. Gobierno de Software Autorizado (Lista Blanca Oficial)
**Flujo de aprobación:** `1. Ticket en GLPI (:8088)` -> `2. Validación firma/SHA-256` -> `3. Análisis CVSS ajustado` -> `4. Registro CMDB y despliegue`.

| Plataforma | Software Autorizado (Línea Base v1.1) | Host / Alcance |
| :--- | :--- | :--- |
| **Perímetro y SOC** | FortiOS `7.4.12`, Wazuh `4.8.0` (Manager/Indexer/Dashboard), GLPI `10.0.16`, MariaDB `10.11` | `10.10.10.1` y `UBU-SOC` (`10.10.10.20`) |
| **Windows Server** | Windows Server 2022, Wazuh Agent `4.8.0`, GLPI Agent `1.11`, Sysmon64, OpenSSH, Microsoft Edge | `WIN-SRV22` (`10.10.10.10`) |
| **Linux SOC** | Ubuntu `24.04.5 LTS`, Docker Engine/Compose, Wazuh Agent `4.8.0`, GLPI Agent, UFW, Auditd, Lynis | `UBU-SOC` (`10.10.10.20`) |
| **Flota Móvil / BYOD** | Android / iOS soportados con cifrado activo, bloqueo de pantalla y correo institucional | Registrados en GLPI (`Activos > Teléfonos`) |

## 5. Software Prohibido y Control Mediante Listas CDB en Wazuh
Se prohíben criptomineros, acceso remoto no autorizado, clientes P2P, herramientas ofensivas fuera de laboratorio aprobado y software obsoleto sin soporte. El cumplimiento técnico se ejecuta correlacionando las listas compiladas `/var/ossec/etc/lists/software-prohibido` (`xmrig`, `minerd`, `nicehash`, `utorrent`, `bittorrent`, `anydesk`, `teamviewer`, `netcat-traditional`) y `/var/ossec/etc/lists/dominios-mineria` (`pool.minexmr.local`, `stratum.cryptopool.iup`, `xmr-pool.pacifico-test.local`) mediante las reglas de **Nivel 12** **`100401`**, **`100402`** y **`100403`**, activando contención guiada según el Plan IRP (`NIST SP 800-61 Rev. 3`).

## 6. Roles, Cumplimiento y Clasificación Nominal del Inventario Auditado
* **Roles:** Comité de Seguridad/Dirección TI (aprueba excepciones), Mery Solis (Analista SOC), Allan Caballero (Infraestructura/CDB/FortiGate), Daniela González (Gestor CMDB GLPI/Ley 81), Usuarios (reportan vía GLPI). Conciliación semanal GLPI-Wazuh y revisión semestral.

| Software Detectado en Auditoría | Host | Clasificación (POL-TI-004 v1.1) | Acción de Gobierno |
| :--- | :--- | :--- | :--- |
| `Brave 158.1.100.59` | `WIN-SRV22` | **No autorizado** (oficial: Edge) | Retirar o solicitar excepción en GLPI |
| `Bonjour 3.1.0.1` / `Apple Mobile Device Support` | `WIN-SRV22` | **No autorizado** (fuera de línea base) | Desinstalar del servidor |
| `CodeMeter v8.20` / `FTK Imager 8.3.0.27` | `WIN-SRV22` | **Excepción temporal aprobada** | Uso exclusivo forense (E6); retirar al cierre |
| `7-Zip 19.00 (x64)` | `WIN-SRV22` | **Software vulnerable de prueba** | Evidenciado en CVEs y desinstalado |
