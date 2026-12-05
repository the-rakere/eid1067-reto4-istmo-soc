# EID1067 – Reto 4: "¿Quién instaló eso?" (Instituto Universitario del Pacífico)

![Estado](https://img.shields.io/badge/Estado-Validado%20y%20Operativo-brightgreen)
![Marco](https://img.shields.io/badge/NIST%20CSF-2.0%20(Gobernar%20%26%20Identificar)-blue)
![SIEM](https://img.shields.io/badge/Wazuh-4.8.0%20Single--Node-005571)
![CMDB](https://img.shields.io/badge/GLPI-10.0.16%20%2B%20MariaDB%2010.11-orange)

---

## Contexto del Reto 4

* **Historia:** El **Instituto Universitario del Pacífico** tiene 3 sedes y nadie sabe con certeza cuántos equipos hay. La factura de electricidad del laboratorio subió **40 %** y los equipos se calientan de noche. Un docente encontró un programa desconocido consumiendo el **100 % del CPU**. El rector pregunta en el consejo: *"¿Cómo vamos a proteger lo que ni siquiera sabemos que tenemos?"*.
* **Pregunta esencial:** *¿Cómo gobernar la seguridad de una organización que no conoce sus propios activos?*
* **Reto:** Construir un inventario confiable de hardware y software con criticidad asignada, detectar software no autorizado o vulnerable y mejorar en al menos **15 puntos porcentuales** la postura de seguridad medida.
* **Objetivo general:** Establecer un proceso de gobierno e identificación de activos, alineado con las funciones **Gobernar** e **Identificar** del **NIST CSF 2.0**, que sustente decisiones de control, monitoreo y reforzamiento.

---

## Marco Regulatorio y Alineación Normativa (NIST CSF 2.0)

> **Declaración de Alineación:** Este repositorio (**`eid1067-reto4-istmo-soc`**) se alinea formalmente con **The NIST Cybersecurity Framework (CSF) 2.0**, publicado el **26 de febrero de 2024** (*NIST Cybersecurity White Paper* **`NIST CSWP 29`**, DOI: `https://doi.org/10.6028/NIST.CSWP.29`, Pág. 27), adjunto en formato PDF íntegro en [`marco-regulatorio/NIST.CSWP.29.pdf`](./marco-regulatorio/NIST.CSWP.29.pdf).

* **Sección 2 (`Fig. 1` y `Fig. 2`, Págs. 3–5):** Define **GOVERN (`GV`)** como el eje central de estrategia, roles y políticas, y **IDENTIFY (`ID`)** como la comprensión de activos (*data, hardware, software, systems, facilities, services, people*) y riesgos.
* **Sección 3.1 (`Fig. 3`, Págs. 6–7):** Fundamenta los perfiles **Current Profile** vs. **Target Profile** para medir la mejora de postura (`+33 pp` en `UBU-SOC` y `+25 pp` en `WIN-SRV22`).
* **Sección 5.1 (`Fig. 5`, Págs. 10–11):** Estructura la comunicación de riesgo entre Rectoría (*Executives*), Coordinación TI (*Managers*) y SOC (*Practitioners*).
* **Apéndice A (`CSF Core`, Págs. 15–22):**
  * **GOVERN (`GV`, Págs. 16–17):** `GV.OC-01..03` (contexto y Ley 81 de 2019), `GV.RM-06` (priorización de riesgo), `GV.RR-01..02` (Matriz RACI en [`docs/01-ficha-reto-raci.md`](./docs/01-ficha-reto-raci.md)) y `GV.PO-01..02` (Política **`POL-TI-004 v1.1`** en [`docs/04-politica-uso-aceptable-whitelist.md`](./docs/04-politica-uso-aceptable-whitelist.md)).
  * **IDENTIFY (`ID`, Págs. 18–19):** `ID.AM-01..02` (inventario **GLPI** y **Wazuh `syscollector`**), `ID.AM-03` (red `VMnet8`/`VMnet2`), `ID.AM-05` (matriz CIA en [`docs/02-arquitectura-matriz-criticidad.md`](./docs/02-arquitectura-matriz-criticidad.md)), `ID.RA-01..05` (`151 CVEs` por riesgo) e `ID.IM-01..04` (mejora continua).
  * **Controles Operativos (`PR`, `DE`, `RS`, Págs. 20–22):** `PR.PS-01/04/05`, `DE.CM-01/09`, `DE.AE-03` (listas CDB y reglas `100401`–`100404`) y `RS.MA-01`, `RS.AN-06/07`, `RS.MI-01` ([`docs/06-irp-playbook-nist800-61.md`](./docs/06-irp-playbook-nist800-61.md)).

---

## Comenzando

### Pre-requisitos
* **Hipervisor:** VMware Workstation con redes **`VMnet8` (NAT – `192.168.234.0/24`)** para salida WAN y **`VMnet2` (`10.10.10.0/24` – LAN Producción Sin DHCP)**.
* **Perímetro:** `FortiGate-VM64` (`10.10.10.1`, `port1` WAN DHCP en `VMnet8`, `port2` LAN `.1/24` en `VMnet2`) reenviando Syslog por **`UDP/514` -> `10.10.10.20`**.
* **Servidor SOC (`UBU-SOC` – `10.10.10.20`):** Ubuntu Server `24.04` con **Wazuh `4.8.0`** (`:1514` / `:443`) + Listas CDB + Reglas `100401`–`100404`, **GLPI `10.0.16`** (`:8088`) + **MariaDB `10.11`** y agentes locales.
* **Servidor Monitoreado (`WIN-SRV22` – `10.10.10.10`):** Windows Server `2022` Standard con **Wazuh Agent `4.8.0`** (`-> :1514`) + **Sysmon64** y **GLPI Agent `1.21`** (`-> :8088`).

### Instalación y Despliegue
```bash
git clone [https://github.com/the-rakere/eid1067-reto4-istmo-soc.git](https://github.com/the-rakere/eid1067-reto4-istmo-soc.git)
cd eid1067-reto4-istmo-soc
cp .env.example .env
./scripts/lab-up.sh
```
* **Wazuh Dashboard:** `https://10.10.10.20` · **GLPI CMDB:** `http://10.10.10.20:8088`

---

## Objetivos Específicos y Trazabilidad Técnica

| # | Objetivo Específico del Reto 4 | Implementación y Evidencia en el Repositorio |
| :---: | :--- | :--- |
| **1** | Desplegar **GLPI** (en Docker) con **GLPI Agent** en `WIN-SRV22` y `UBU-SOC`. | **GLPI 10.0.16** + **MariaDB 10.11** en [`servicios/glpi/`](./servicios/glpi/) y agentes activos ([`00-soc.cfg`](./servicios/glpi/agent/00-soc.cfg), [`instalar-agente-win.ps1`](./servicios/glpi/agent/instalar-agente-win.ps1)). |
| **2** | Definir una **matriz de criticidad** (confidencialidad, integridad, disponibilidad e impacto al negocio) para todos los activos. | Clasificación CIA + Impacto al Negocio (alineada a Ley 81 de 2019) en [`docs/02-arquitectura-matriz-criticidad.md`](./docs/02-arquitectura-matriz-criticidad.md). |
| **3** | Usar inventario de **Wazuh (`syscollector`)** y detección de vulnerabilidades para encontrar software no autorizado y CVE. | Recolección continua y **151 CVEs** priorizados por $\text{Riesgo} = \text{CVSS} \times \text{Criticidad}$ en [`docs/03-informe-postura-vulnerabilidades.md`](./docs/03-informe-postura-vulnerabilidades.md). |
| **4** | Redactar una **política de uso aceptable y software autorizado** (lista blanca). | Normativa institucional **`POL-TI-004 v1.1`** con catálogo autorizado, prohibición P2P/minería y gobierno BYOD en [`docs/04-politica-uso-aceptable-whitelist.md`](./docs/04-politica-uso-aceptable-whitelist.md). |
| **5** | Medir postura antes/después (**Wazuh SCA**, **Lynis**) y aplicar **10 controles priorizados** ($\ge +15\text{ pp}$). | Mejora oficial **Wazuh SCA**: **+33 pp** en `UBU-SOC` (`20 % -> 53 %`, Lynis `60 -> 68`) y **+25 pp** en `WIN-SRV22` (`31 % -> 56 %`) con [`scripts/`](./scripts/). |

### Resultados de Aprendizaje Demostrados
* Clasificación justificada de activos de hardware, software y datos mediante matriz CIA e impacto institucional.
* Correlación de hallazgos de vulnerabilidades (`syscollector` + Vulnerability Detection) priorizados por riesgo real y no solo por CVSS.
* Redacción e implementación operativa de la política administrativa `POL-TI-004 v1.1` respaldada por controles técnicos.
* Demostración cuantitativa antes/después de la mejora de postura de seguridad mediante Wazuh SCA y Lynis.

---

## Alcance Mínimo, Excelencia, Validación e Integración

* **Alcance mínimo:** GLPI con 2 agentes (`UBU-SOC` y `WIN-SRV22`), matriz de criticidad ([`E2`](./docs/02-arquitectura-matriz-criticidad.md)), informe de vulnerabilidades ([`E4`](./docs/03-informe-postura-vulnerabilidades.md)), política ([`POL-TI-004 v1.1`](./docs/04-politica-uso-aceptable-whitelist.md)) y medición de postura antes/después.
* **Alcance de excelencia:**
  1. Listas CDB compiladas en Wazuh ([`software-prohibido`](./servicios/wazuh/lists/software-prohibido) y [`dominios-mineria`](./servicios/wazuh/lists/dominios-mineria)) con reglas Nivel 12 (`100401`–`100404` en [`local_rules.xml`](./servicios/wazuh/rules/local_rules.xml)).
  2. Tablero personalizado **Tablero de Cumplimiento - Reto 4** en Wazuh Dashboard con 3 paneles activos.
  3. Inventario de **3 dispositivos móviles BYOD simulados** registrados en **GLPI (`Activos > Teléfonos`)**.
* **Validación e incidente simulado (`MITRE ATT&CK T1496`):** Detección de software común desactualizado (`7-Zip 19.00`) y ejecución controlada de carga de CPU + consulta DNS a dominio ficticio de minería (`xmr-pool.pacifico-test.local`), con `MTTD = 7,58 s` ($\le 1\text{ min}$) y contención (`MTTR` $\le 5\text{ min}$, [`E5 IRP`](./docs/06-irp-playbook-nist800-61.md) y [`E6 Forense`](./docs/07-informe-forense-custodia.md)).
* **Integración curricular:**
  * *Auditoría de Seguridad Informática:* Inventario CMDB y postura SCA como base de auditoría ([`E8`](./docs/09-informe-ejecutivo.md)).
  * *Dispositivos Móviles:* Política BYOD (`POL-TI-004 v1.1`) y registro de 3 móviles en GLPI.
  * *Arquitectura de Computadoras:* Inventario de hardware, componentes y dimensionamiento en GLPI / `syscollector`.
  * *Base de Datos I:* Despliegue relacional de **GLPI 10.0.16** sobre **MariaDB 10.11**.

---

## Ejecutando las Pruebas (Demostración en Vivo)

Secuencia operativa en **[`paso-a-paso-de-validacion/README.md`](./paso-a-paso-de-validacion/README.md)**:

* **[Paso 01 – Red, FortiGate Syslog y Contenedores](./paso-a-paso-de-validacion/01-validacion-red-fortigate-servicios.md):** Red `10.10.10.0/24` (`VMnet2`), Syslog `UDP/514`, **5 contenedores** `Up` y **2 agentes** `Active`.
* **[Paso 02 – Inventario GLPI y Móviles BYOD](./paso-a-paso-de-validacion/02-validacion-inventario-glpi-y-moviles.md):** Sincronización de `UBU-SOC` y `WIN-SRV22` + 3 móviles BYOD.
* **[Paso 03 – Syscollector y 151 CVEs por Riesgo](./paso-a-paso-de-validacion/03-validacion-syscollector-y-cves.md):** Inventario de paquetes y priorización $\text{Riesgo} = \text{CVSS} \times \text{Criticidad}$.
* **[Paso 04 – Hardening (10 Controles) y Postura SCA / Lynis](./paso-a-paso-de-validacion/04-validacion-hardening-postura-sca.md):** Mejoras de **+33 pp** en Ubuntu (`Lynis 60 -> 68`) y **+25 pp** en Windows.
* **[Paso 05 – Excelencia: Listas CDB, Regla `100401` y Tablero](./paso-a-paso-de-validacion/05-validacion-excelencia-cdb-y-tablero.md):** `.cdb` compiladas, alerta Nivel 12 y 3 paneles.
* **[Paso 06 – Incidente Simulado (`T1496`) y `MTTD` / `MTTR`](./paso-a-paso-de-validacion/06-validacion-incidente-simulado-mttd-mttr.md):** `7-Zip 19.00` + carga CPU/DNS (`xmr-pool.pacifico-test.local`).

---

## Evidencias de Línea Base (Wazuh SCA)

### Línea Base Ubuntu (`UBU-SOC` – `10.10.10.20`)
![Línea Base Ubuntu](./evidencias/capturas/linea-base-ubuntu.jpeg)

### Línea Base Windows (`WIN-SRV22` – `10.10.10.10`)
![Línea Base Windows](./evidencias/capturas/linea-base-windows.jpeg)

---

## Entregables Documentales (`docs/` y `BITACORA.md`)
* **Informe Técnico Completo:** [`docs/INFORME-COMPLETO-RETO4.md`](./docs/INFORME-COMPLETO-RETO4.md) · **Bitácora:** [`BITACORA.md`](./BITACORA.md)
* **Documentos:** [`E1 RACI`](./docs/01-ficha-reto-raci.md) · [`E2 Arquitectura`](./docs/02-arquitectura-matriz-criticidad.md) · [`E4 Postura`](./docs/03-informe-postura-vulnerabilidades.md) · [`POL-TI-004 v1.1`](./docs/04-politica-uso-aceptable-whitelist.md) · [`Triage 10 Alertas`](./docs/05-triage-10-alertas.md) · [`E5 IRP`](./docs/06-irp-playbook-nist800-61.md) · [`E6 Forense`](./docs/07-informe-forense-custodia.md) · [`E7 Tabletop`](./docs/08-acta-tabletop-mttd-mttr.md) · [`E8 Ejecutivo`](./docs/09-informe-ejecutivo.md) · [`E9 Cápsula`](./docs/10-capsula-concienciacion.md)

---

## Construido con · Versión · Autores · Licencia
* **Stack:** [Wazuh 4.8.0](https://wazuh.com/), [GLPI 10.0.16](https://glpi-project.org/), [MariaDB 10.11](https://mariadb.org/), [Docker Compose](https://www.docker.com/) y [FortiGate-VM 7.4.12](https://www.fortinet.com/). **Versión v3.0 (Diciembre 2026)**.
* **Allan Caballero** (`allan.caballero7588`) – *Arquitectura de Red, Docker (Wazuh/GLPI), Hardening y Listas CDB*
* **Mery Solis** (`mery.solis7262`) – *Telemetría Wazuh SCA/Syscollector, Triage de Alertas y Priorización de CVEs*
* **Daniela González** (`daniela.gonzalez4945`) – *Gobierno NIST CSF 2.0, Política POL-TI-004 v1.1, Matriz CIA e Informes*
* **Licencia:** Proyecto académico para **EID1067 – Técnicas de Seguridad Informática I (ITSE)** bajo licencia MIT educativa.

.
