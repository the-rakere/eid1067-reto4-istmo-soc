# EID1067 – Proyecto Final Reto 4: "¿Quién instaló eso?" (Instituto Universitario del Pacífico)

Arquitectura defensiva y gobierno de activos **Homelab Istmo SOC** alineada a **NIST CSF 2.0** (*Gobernar* e *Identificar*).

- **Informe Técnico Completo (Word):** [docs/Informe_Reto4_v3.docx](./docs/Informe_Reto4_v3.docx)
- **Política Oficial (POL-TI-004 v1.1):** [docs/E4-POL - Política de Uso Aceptable y Software Autorizado (Lista Blanca) - Reto 4.pdf](./docs/E4-POL - Política de Uso Aceptable y Software Autorizado (Lista Blanca) - Reto 4.pdf) · [Versión Markdown](./docs/04-politica-uso-aceptable-whitelist.md)
- **Guía Paso a Paso de Validación:** [paso-a-paso-de-validacion/README.md](./paso-a-paso-de-validacion/README.md)

## 1. Guía Paso a Paso de Validación (`paso-a-paso-de-validacion/`)
- [Paso 01: Red, FortiGate Syslog y Contenedores](./paso-a-paso-de-validacion/01-validacion-red-fortigate-servicios.md)
- [Paso 02: Inventario GLPI y Móviles BYOD](./paso-a-paso-de-validacion/02-validacion-inventario-glpi-y-moviles.md)
- [Paso 03: Syscollector y 151 CVEs por Riesgo](./paso-a-paso-de-validacion/03-validacion-syscollector-y-cves.md)
- [Paso 04: Hardening (10 Controles) y Postura SCA](./paso-a-paso-de-validacion/04-validacion-hardening-postura-sca.md)
- [Paso 05: Excelencia (Listas CDB, Regla 100401 y Tablero)](./paso-a-paso-de-validacion/05-validacion-excelencia-cdb-y-tablero.md)
- [Paso 06: Incidente Simulado (T1496) y MTTD / MTTR](./paso-a-paso-de-validacion/06-validacion-incidente-simulado-mttd-mttr.md)

## 2. Objetivos del Reto 4 (`objetivos/`)
- [Obj. 1: Inventario GLPI](./objetivos/01-inventario-glpi/README.md) · [Obj. 2: Matriz de Criticidad](./objetivos/02-matriz-criticidad/README.md) · [Obj. 3: Syscollector y CVEs](./objetivos/03-syscollector-vulnerabilidades/README.md) · [Obj. 4: Política POL-TI-004 v1.1](./objetivos/04-politica-lista-blanca/README.md) · [Obj. 5: Postura y 10 Controles](./objetivos/05-postura-hardening-10-controles/README.md) · [Excelencia: CDB, Tablero y Móviles](./objetivos/06-excelencia-cdb-dashboard-moviles/README.md) · [Incidente Simulado y MTTD/MTTR](./objetivos/07-incidente-simulado-mttd-mttr/README.md)

## 3. Documentación Oficial (`docs/`) y Scripts (`scripts/`)
- **Documentos:** [E1 Ficha y RACI](./docs/01-ficha-reto-raci.md) · [E2 Criticidad](./docs/02-arquitectura-matriz-criticidad.md) · [E4 Postura/CVEs](./docs/03-informe-postura-vulnerabilidades.md) · [POL-TI-004 v1.1](./docs/04-politica-uso-aceptable-whitelist.md) · [Triage 10 Alertas](./docs/05-triage-10-alertas.md) · [E5 IRP](./docs/06-irp-playbook-nist800-61.md) · [E6 Forense](./docs/07-informe-forense-custodia.md) · [E7 Tabletop](./docs/08-acta-tabletop-mttd-mttr.md) · [E8 Ejecutivo](./docs/09-informe-ejecutivo.md) · [E9 Cápsula](./docs/10-capsula-concienciacion.md) · [Bitácora](./BITACORA.md)
- **Servicios y Scripts:** [Wazuh](./servicios/wazuh/README.md) · [GLPI + MariaDB](./servicios/glpi/README.md) · [lab-up.sh](./scripts/lab-up.sh) · [lab-down.sh](./scripts/lab-down.sh) · [lab-reset.sh](./scripts/lab-reset.sh)
