# Bitácora Semanal del Proyecto – Equipo Lightning Wolves (Reto 4)

Registro cronológico de actividades técnicas, decisiones de arquitectura, hallazgos y aportes individuales de los tres integrantes del equipo para el **Instituto Universitario del Pacífico** (EID1067 – Cuatrimestre III-2026).

---

## Entrada 01 – Segmentación de Red, Despliegue Base Wazuh y GLPI
* **Fecha:** 2026-11-15 al 2026-11-21
* **Participantes y Aportes:**
  * **Allan Caballero (`allan.caballero7588`):** Configuración de redes virtuales en VMware (`VMnet8` NAT WAN y `VMnet2` Host-Only `10.10.10.0/24` sin DHCP), direccionamiento estático en `UBU-SOC` (`10.10.10.20`) y `WIN-SRV22` (`10.10.10.10`), y despliegue de GLPI 10 + MariaDB con `glpi-agent` en ambos servidores.
  * **Mery Solis (`mery.solis7262`):** Verificación de conectividad de agentes Wazuh v4.8.0 (`WIN-SRV22` y `UBU-SOC` en estado `Active`) y pruebas iniciales de alcance desde Kali (`192.168.234.134`) en `VMnet8`.
* **Evidencias Asociadas:** `E-01` a `E-04`, `E-13` a `E-15`, `E-35`.
* **Incidencias Resueltas:** Se estandarizó el nombre de host `WIN-SRV22` en GLPI (antes aparecía con el nombre autogenerado `WIN-D6N5FO12O31`).

---

## Entrada 02 – Auditoría de Postura Inicial/Final y Reforzamiento (10 Controles)
* **Fecha:** 2026-11-22
* **Participantes y Aportes:**
  * **Allan Caballero (`allan.caballero7588`):** Medición de línea base con Wazuh SCA y Lynis, desarrollo y ejecución de scripts de endurecimiento (`hardening-cis.ps1` en Windows Server 2022 y `hardening-ubuntu-v2.sh` en Ubuntu 24.04.5 LTS) aplicando 10 controles priorizados alineados a CIS Benchmarks y NIST CSF 2.0.
  * **Mery Solis (`mery.solis7262`):** Exportación y contraste de resultados CSV de Wazuh SCA antes y después del reforzamiento.
* **Resultados Medidos:**
  * **WIN-SRV22 (Wazuh SCA):** `31 %` $\rightarrow$ `56 %` (**+25 puntos porcentuales**, +85 controles aprobados).
  * **UBU-SOC (Wazuh SCA):** `20 %` $\rightarrow$ `53 %` (**+33 puntos porcentuales**, +51 controles aprobados).
  * **UBU-SOC (Lynis):** Índice `60` $\rightarrow$ `69` (+9 puntos; 251 $\rightarrow$ 254 pruebas).
* **Evidencias Asociadas:** `E-05` a `E-12`.

---

## Entrada 03 – Consolidación Documental de Avance (E1, E2 y E3)
* **Fecha:** 2026-11-23
* **Participantes y Aportes:**
  * **Daniela González (`daniela.gonzalez4945`):** Redacción de la Ficha del Reto 4 (`E1`), pregunta esencial, alcance mínimo y de excelencia, matriz RACI y metodología de valoración de criticidad CIA + Impacto al Negocio (`E2`) alineada a la Ley 81 de 2019.
  * **Allan Caballero (`allan.caballero7588`):** Elaboración del diagrama lógico de red (`VMnet8`, `VMnet2`, `VMnet3`), inventario técnico de 15 activos y estructuración modular del repositorio Git (`E3`).
  * **Mery Solis (`mery.solis7262`):** Revisión de activos de telemetría SOC, mapeo de flujos de monitoreo (Sysmon, Suricata, Syslog) y validación de criterios de severidad.
* **Artefactos Generados:** Ficha del Reto (`E1`), Matriz de Criticidad (`E2`) y estructura base de repositorio (`E3`).

---

## Entrada 04 – Estructuración de Repositorio Git Aislado y Scripts de Ciclo de Vida
* **Fecha:** 2026-11-24 al 2026-11-28
* **Participantes y Aportes:**
  * **Allan Caballero (`allan.caballero7588`):** Creación del repositorio `eid1067-reto4-istmo-soc`, configuración de `.gitignore` de seguridad (exclusión de `.env`, llaves privadas y logs), definición de `.env.example`, separación de servicios con versiones fijadas y desarrollo de `scripts/lab-up.sh`, `scripts/lab-down.sh` y `scripts/lab-reset.sh`.
  * **Daniela González (`daniela.gonzalez4945`):** Validación de cumplimiento de reglas del profesor (prohibición de etiquetas `latest`, aislamiento por directorio y reglas de enfrentamiento ético).
* **Incidencias Resueltas:** Compatibilidad de scripts con `docker-compose` v1 y ajuste de permisos de lectura (`644`/`755`) para archivos de configuración y certificados de Wazuh.

---

## Entrada 05 – Validación y Simulación Controlada de Criptominería (MITRE ATT&CK T1496)
* **Fecha:** 2026-11-29
* **Participantes y Aportes:**
  * **Mery Solis (`mery.solis7262`):** Configuración de reglas personalizadas y listas CDB en Wazuh (`local_rules.xml`) para detección de software no autorizado y consultas hacia dominios ficticios de minería, además del registro de tiempos de detección (MTTD) y respuesta (MTTR).
  * **Allan Caballero (`allan.caballero7588`):** Ejecución controlada de la simulación de consumo anómalo de CPU y resolución de dominio ficticio de minería en entorno aislado, seguida de la contención y limpieza del artefacto de prueba.
  * **Daniela González (`daniela.gonzalez4945`):** Documentación de la secuencia del incidente para el Playbook (NIST SP 800-61 Rev. 3) y trazabilidad de evidencias.
