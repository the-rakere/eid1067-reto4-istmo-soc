# EID1067 - Reto 4: "¿Quién instaló eso?" (Instituto Universitario del Pacífico)

![Estado](https://img.shields.io/badge/Estado-Validado%20y%20Operativo-brightgreen)
![NIST](https://img.shields.io/badge/NIST%20CSF-2.0%20(Gobernar%20%26%20Identificar)-blue)
![Wazuh](https://img.shields.io/badge/Wazuh-4.8.0-005571)
![GLPI](https://img.shields.io/badge/GLPI-10.0.16%20%2B%20MariaDB%2010.11-orange)

Plataforma de **gobierno de activos, monitoreo continuo y respuesta ante software no autorizado** sobre la arquitectura **Homelab Istmo SOC** para el **Instituto Universitario del Pacífico** (3 sedes sin inventario confiable, aumento del 40 % en consumo eléctrico nocturno y procesos desconocidos al 100 % de CPU).

Alineado con **NIST CSF 2.0** (*Gobernar* e *Identificar*), integra inventario CMDB (**GLPI + MariaDB**), SIEM/XDR (**Wazuh**), listas CDB de software y dominios de minería prohibidos, hardening medido (**+33 pp** en Linux y **+25 pp** en Windows) y guías de demostración en vivo.

---

## Comenzando

Estas instrucciones permiten desplegar una copia funcional de **Istmo SOC (Reto 4)** para auditoría, validación técnica y demostración. Revisa la **[Guía Paso a Paso de Demostración](./paso-a-paso-de-validacion/README.md)** para ejecutar cada prueba en vivo frente al evaluador.

### Pre-requisitos
* **Hipervisor:** VMware Workstation con redes `VMnet8` (WAN), `VMnet2` (`10.10.10.0/24`, LAN) y `VMnet3` (`172.16.10.0/24`, DMZ).
* **Perímetro:** FortiGate-VM `7.4.12` (`10.10.10.1`) enviando Syslog por `UDP/514` hacia `10.10.10.20`.
* **Servidor SOC:** Ubuntu Server `24.04.5 LTS` (`UBU-SOC` - `10.10.10.20`) con Docker Engine, Compose v2 y `glpi-agent`.
* **Servidor Monitoreado:** Windows Server `2022` (`WIN-SRV22` - `10.10.10.10`) con Wazuh Agent `4.8.0`, Sysmon y `glpi-agent`.

### Instalación y Despliegue
1. Clona este repositorio en `UBU-SOC` y copia `.env.example` hacia `.env`.
2. Ejecuta `./scripts/lab-up.sh` para levantar los 5 contenedores aislados (`Wazuh` y `GLPI + MariaDB`).
3. Ingresa a **Wazuh Dashboard** (`https://10.10.10.20`) y **GLPI CMDB** (`http://10.10.10.20:8088`).

---

## Ejecutando las Pruebas (Demostración en Vivo)

La secuencia completa para demostrar cada objetivo del Reto 4, la excelencia y el incidente simulado está en **[paso-a-paso-de-validacion/README.md](./paso-a-paso-de-validacion/README.md)**:

* **[Paso 01 - Red, FortiGate Syslog y Contenedores](./paso-a-paso-de-validacion/01-validacion-red-fortigate-servicios.md):** Valida `10.10.10.0/24`, Syslog `UDP/514`, 5 contenedores `Up` y 2 agentes `Active`.
* **[Paso 02 - Inventario GLPI y Móviles BYOD](./paso-a-paso-de-validacion/02-validacion-inventario-glpi-y-moviles.md):** Sincroniza `UBU-SOC` y `WIN-SRV22` en Producción + 3 móviles BYOD.
* **[Paso 03 - Syscollector y 151 CVEs por Riesgo](./paso-a-paso-de-validacion/03-validacion-syscollector-y-cves.md):** Muestra paquetes recolectados y priorización por Riesgo (`CVSS x Criticidad`).
* **[Paso 04 - Hardening (10 Controles) y Postura SCA](./paso-a-paso-de-validacion/04-validacion-hardening-postura-sca.md):** Demuestra mejoras de **+33 pp** en Ubuntu y **+25 pp** en Windows.
* **[Paso 05 - Excelencia: Listas CDB, Regla 100401 y Tablero](./paso-a-paso-de-validacion/05-validacion-excelencia-cdb-y-tablero.md):** Prueba `.cdb` compiladas, alerta `100401` (Nivel 12) y 3 paneles.
* **[Paso 06 - Incidente Simulado (T1496) y MTTD / MTTR](./paso-a-paso-de-validacion/06-validacion-incidente-simulado-mttd-mttr.md):** Ejecuta `7-Zip 19.00` + minería simulada (`pool.minexmr-test.local`), `MTTD` y `MTTR`.

---

## Evidencias de Línea Base (Wazuh SCA)

### Línea Base Ubuntu (`UBU-SOC` - `10.10.10.20`)
![Línea Base Ubuntu](./evidencias/capturas/linea-base-ubuntu.jpeg)

### Línea Base Windows (`WIN-SRV22` - `10.10.10.10`)
![Línea Base Windows](./evidencias/capturas/linea-base-windows.jpeg)

---

## Documentación y Guías por Objetivo
* **Informe Técnico Completo:** [docs/INFORME-COMPLETO-RETO4.md](./docs/INFORME-COMPLETO-RETO4.md) · **Bitácora:** [BITACORA.md](./BITACORA.md)
* **Objetivos (`objetivos/`):** [Obj. 1 GLPI](./objetivos/01-inventario-glpi/README.md) · [Obj. 2 Criticidad](./objetivos/02-matriz-criticidad/README.md) · [Obj. 3 CVEs](./objetivos/03-syscollector-vulnerabilidades/README.md) · [Obj. 4 POL-TI-004](./objetivos/04-politica-lista-blanca/README.md) · [Obj. 5 Hardening](./objetivos/05-postura-hardening-10-controles/README.md) · [Excelencia](./objetivos/06-excelencia-cdb-dashboard-moviles/README.md) · [Incidente T1496](./objetivos/07-incidente-simulado-mttd-mttr/README.md)
* **Entregables (`docs/`):** [E1 RACI](./docs/01-ficha-reto-raci.md) · [E2 Arquitectura](./docs/02-arquitectura-matriz-criticidad.md) · [E4 Postura](./docs/03-informe-postura-vulnerabilidades.md) · [POL-TI-004 v1.1](./docs/04-politica-uso-aceptable-whitelist.md) · [Triage 10 Alertas](./docs/05-triage-10-alertas.md) · [E5 IRP](./docs/06-irp-playbook-nist800-61.md) · [E6 Forense](./docs/07-informe-forense-custodia.md) · [E7 Tabletop](./docs/08-acta-tabletop-mttd-mttr.md) · [E8 Ejecutivo](./docs/09-informe-ejecutivo.md) · [E9–E10 Guiones](./docs/10-capsula-concienciacion.md) · [E11 Defensa y 30 Preguntas](./docs/11-guion-defensa-banco-preguntas.md)

---

## Construido con
* **Wazuh 4.8.0** – SIEM/XDR, inventario `syscollector`, `SCA`, Vulnerability Detection y listas `CDB`.
* **GLPI 10.0.16 & MariaDB 10.11** – CMDB centralizada de hardware, software y dispositivos móviles BYOD.
* **Docker & Docker Compose** – Orquestación aislada y reproducible de los servicios del SOC.
* **FortiGate-VM 7.4.12** – Firewall perimetral LAN/WAN y fuente de telemetría Syslog (`UDP/514`).

## Colaborando y Versión
Flujo de trabajo sobre rama `main` con exclusión estricta de secretos en [`.gitignore`](./.gitignore). **Versión v3.0 (Diciembre 2026)**.

## Autores
* **Allan Caballero** (`allan.caballero7588`) – *Arquitectura de Red, Docker (Wazuh/GLPI), Scripts de Hardening y Listas CDB*
* **Mery Solis** (`mery.solis7262`) – *Telemetría Wazuh SCA/Syscollector, Triage de Alertas y Priorización de CVEs*
* **Daniela González** (`daniela.gonzalez4945`) – *Gobierno NIST CSF 2.0, Política POL-TI-004 v1.1, Matriz de Criticidad CIA e Informes*

## Licencia y Expresiones de Gratitud
Proyecto académico para **EID1067 – Técnicas de Seguridad Informática I (ITSE)** bajo licencia MIT educativa. Agradecimiento al docente de la asignatura y a las comunidades abiertas de Wazuh y GLPI.

---

## Construido con
* **Wazuh 4.8.0** – SIEM/XDR, inventario `syscollector`, `SCA`, Vulnerability Detection y listas `CDB`.
* **GLPI 10.0.16 & MariaDB 10.11** – CMDB centralizada de hardware, software y dispositivos móviles BYOD.
* **Docker & Docker Compose** – Orquestación aislada y reproducible de los servicios del SOC.
* **FortiGate-VM 7.4.12** – Firewall perimetral LAN/WAN y fuente de telemetría Syslog (`UDP/514`).

## Colaborando y Versión
Flujo de trabajo sobre rama `main` con exclusión estricta de secretos en [`.gitignore`](./.gitignore). **Versión v3.0 (Diciembre 2026)**.

## Autores
* **Allan Caballero** (`allan.caballero7588`) – *Arquitectura de Red, Docker (Wazuh/GLPI), Scripts de Hardening y Listas CDB*
* **Mery Solis** (`mery.solis7262`) – *Telemetría Wazuh SCA/Syscollector, Triage de Alertas y Priorización de CVEs*
* **Daniela González** (`daniela.gonzalez4945`) – *Gobierno NIST CSF 2.0, Política POL-TI-004 v1.1, Matriz de Criticidad CIA e Informes*

## Licencia y Expresiones de Gratitud
Proyecto académico para **EID1067 – Técnicas de Seguridad Informática I (ITSE)** bajo licencia MIT educativa. Agradecimiento al docente de la asignatura y a las comunidades abiertas de Wazuh y GLPI.
