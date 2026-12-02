# 🛡️ EID1067 – Reto 4: "¿Quién instaló eso?" (Instituto Universitario del Pacífico)

![Validación Reto 4](https://img.shields.io/badge/Validaci%C3%B3n%20Reto%204-Completado-brightgreen)
![Framework](https://img.shields.io/badge/Framework-NIST%20CSF%202.0-blue)
![SIEM](https://img.shields.io/badge/Wazuh-4.8.0-005571)
![CMDB](https://img.shields.io/badge/GLPI-10.0.16%20%2B%20MariaDB%2010.11-orange)

Arquitectura defensiva y gobierno de activos **Homelab Istmo SOC** alineada a las funciones **Gobernar** e **Identificar** del **NIST CSF 2.0**, diseñada para inventariar activos críticos, detectar software no autorizado o vulnerable mediante listas CDB y demostrar mejoras medibles de postura de seguridad.

---

## 📑 Tabla de Contenidos
1. [Documentos Principales y Política](#-documentos-principales-y-política)
2. [Estructura del Repositorio](#-estructura-del-repositorio)
3. [Despliegue Rápido (Docker Compose)](#-despliegue-rápido-docker-compose)
4. [Guía Paso a Paso de Validación](#-guía-paso-a-paso-de-validación)
5. [Objetivos y Alcance de Excelencia](#-objetivos-y-alcance-de-excelencia)
6. [Evidencias de Línea Base (Wazuh SCA)](#-evidencias-de-línea-base-wazuh-sca)
7. [Autores](#-autores)

---

## 📄 Documentos Principales y Política
- **Informe Técnico Completo (Lectura directa en GitHub):** [docs/INFORME-COMPLETO-RETO4.md](./docs/INFORME-COMPLETO-RETO4.md) · [Respaldo Word (.docx)](./docs/Informe_Reto4_v3.docx)
- **Política de Uso Aceptable y Lista Blanca (POL-TI-004 v1.1):** [Política Oficial PDF](./docs/E4-POL - Política de Uso Aceptable y Software Autorizado (Lista Blanca) - Reto 4.pdf) · [Versión Markdown](./docs/04-politica-uso-aceptable-whitelist.md)
- **Bitácora Semanal del Equipo:** [BITACORA.md](./BITACORA.md)

---

## 📁 Estructura del Repositorio

```text
eid1067-reto4-istmo-soc/
├── .github/workflows/          # Validación automática en GitHub Actions
├── servicios/
│   ├── wazuh/                  # Stack Wazuh 4.8.0 (Dockerfile, ossec.conf, reglas y listas CDB)
│   └── glpi/                   # Stack GLPI 10.0.16 + MariaDB 10.11 y agentes Linux/Windows
├── objetivos/                  # Guías individuales ("Cómo se logró") para Objetivos 1–5 + Excelencia
├── paso-a-paso-de-validacion/  # Procedimientos ejecutables de prueba, comprobación y validación
├── scripts/                    # lab-up.sh, lab-down.sh, lab-reset.sh y scripts de hardening
├── docs/                       # Entregables E1–E9, política POL-TI-004 v1.1 e informe completo
└── evidencias/                 # Capturas de línea base SCA y exportaciones CSV
```

---

## 🚀 Despliegue Rápido (Docker Compose)

```bash
git clone https://github.com/the-rakere/eid1067-reto4-istmo-soc.git
cd eid1067-reto4-istmo-soc
cp .env.example .env
./scripts/lab-up.sh
```

---

## ✅ Guía Paso a Paso de Validación

| Paso | Procedimiento de Validación | Criterio de Aceptación |
| :---: | :--- | :--- |
| **01** | [01-validacion-red-fortigate-servicios.md](./paso-a-paso-de-validacion/01-validacion-red-fortigate-servicios.md) | Red `10.10.10.0/24`, Syslog FortiGate (`514/udp`) y **5 contenedores** `Up` |
| **02** | [02-validacion-inventario-glpi-y-moviles.md](./paso-a-paso-de-validacion/02-validacion-inventario-glpi-y-moviles.md) | **2 servidores** sincronizados en GLPI + **3 móviles BYOD** |
| **03** | [03-validacion-syscollector-y-cves.md](./paso-a-paso-de-validacion/03-validacion-syscollector-y-cves.md) | Syscollector activo y **151 CVEs** priorizados por riesgo (`CVSS × Criticidad`) |
| **04** | [04-validacion-hardening-postura-sca.md](./paso-a-paso-de-validacion/04-validacion-hardening-postura-sca.md) | **10 controles** aplicados y mejora SCA (**+33 pp** Ubuntu / **+25 pp** Windows) |
| **05** | [05-validacion-excelencia-cdb-y-tablero.md](./paso-a-paso-de-validacion/05-validacion-excelencia-cdb-y-tablero.md) | Listas `.cdb`, regla **`100401`** (Nivel 12) y Tablero de Cumplimiento |
| **06** | [06-validacion-incidente-simulado-mttd-mttr.md](./paso-a-paso-de-validacion/06-validacion-incidente-simulado-mttd-mttr.md) | Incidente simulado (`7-Zip 19.00` + minería `T1496`), `MTTD` y `MTTR` |

---

## 🎯 Objetivos y Alcance de Excelencia

| Objetivo | Guía Técnica ("Cómo se logró") | Artefactos Enlazados |
| :--- | :--- | :--- |
| **Obj. 1: Inventario GLPI** | [objetivos/01-inventario-glpi/README.md](./objetivos/01-inventario-glpi/README.md) | [Dockerfile](./servicios/glpi/Dockerfile) · [Compose](./servicios/glpi/docker-compose.yml) · [Agentes](./servicios/glpi/agent/00-soc.cfg) |
| **Obj. 2: Matriz de Criticidad** | [objetivos/02-matriz-criticidad/README.md](./objetivos/02-matriz-criticidad/README.md) | [E2 Arquitectura y Criticidad](./docs/02-arquitectura-matriz-criticidad.md) |
| **Obj. 3: Syscollector y CVEs** | [objetivos/03-syscollector-vulnerabilidades/README.md](./objetivos/03-syscollector-vulnerabilidades/README.md) | [ossec.conf](./servicios/wazuh/config/ossec.conf) · [E4 Vulnerabilidades](./docs/03-informe-postura-vulnerabilidades.md) |
| **Obj. 4: Política POL-TI-004 v1.1** | [objetivos/04-politica-lista-blanca/README.md](./objetivos/04-politica-lista-blanca/README.md) | [Política Markdown](./docs/04-politica-uso-aceptable-whitelist.md) · [Lista Software](./servicios/wazuh/lists/software-prohibido) |
| **Obj. 5: Postura y 10 Controles** | [objetivos/05-postura-hardening-10-controles/README.md](./objetivos/05-postura-hardening-10-controles/README.md) | [Hardening Ubuntu](./scripts/hardening-ubuntu-final.sh) · [Hardening Windows](./scripts/hardening-windows-final.ps1) |
| **Excelencia: CDB, Tablero y Móviles** | [objetivos/06-excelencia-cdb-dashboard-moviles/README.md](./objetivos/06-excelencia-cdb-dashboard-moviles/README.md) | [local_rules.xml](./servicios/wazuh/rules/local_rules.xml) · [dominios-mineria](./servicios/wazuh/lists/dominios-mineria) |
| **Incidente Simulado y MTTD/MTTR** | [objetivos/07-incidente-simulado-mttd-mttr/README.md](./objetivos/07-incidente-simulado-mttd-mttr/README.md) | [E6 Forense](./docs/07-informe-forense-custodia.md) · [E7 Tabletop](./docs/08-acta-tabletop-mttd-mttr.md) |

---

## 📊 Evidencias de Línea Base (Wazuh SCA)

### Línea Base Ubuntu (`UBU-SOC` – `10.10.10.20`)
![Línea Base Ubuntu](./evidencias/capturas/linea-base-ubuntu.jpeg)

### Línea Base Windows (`WIN-SRV22` – `10.10.10.10`)
![Línea Base Windows](./evidencias/capturas/linea-base-windows.jpeg)

---

## 👥 Autores

| Integrante | Usuario GitHub | Rol en el Proyecto |
| :--- | :--- | :--- |
| **Allan Caballero** | `allan.caballero7588` | Arquitectura de red, despliegue Docker (Wazuh/GLPI), hardening y listas CDB |
| **Mery Solis** | `mery.solis7262` | Telemetría Wazuh SCA/Syscollector, triage de alertas y priorización de CVEs |
| **Daniela González** | `daniela.gonzalez4945` | Gobierno, política `POL-TI-004 v1.1`, matriz de criticidad CIA e informes |
