# EID1067 – Proyecto Final Reto 4: "¿Quién instaló eso?"

* **Organización:** Instituto Universitario del Pacífico (Gobierno y Activos — NIST CSF 2.0 *Gobernar* e *Identificar*)
* **Equipo Lightning Wolves:** Daniela González (Líder de Respuesta y GRC) · Allan Caballero (Ingeniero de Infraestructura Defensiva) · Mery Solis (Analista SOC)

## 1. Servicios Contenedorizados Funcionales
* **Wazuh SIEM / XDR (4.8.0):** [servicios/wazuh/README.md](./servicios/wazuh/README.md) · [docker-compose.yml](./servicios/wazuh/docker-compose.yml)
* **GLPI CMDB + MariaDB (10.11):** [servicios/glpi/README.md](./servicios/glpi/README.md) · [docker-compose.yml](./servicios/glpi/docker-compose.yml)
* **Despliegue:** `cp .env.example .env && ./servicios/wazuh/generar-certs.sh && ./scripts/lab-up.sh` ([lab-up.sh](./scripts/lab-up.sh) · [lab-down.sh](./scripts/lab-down.sh) · [lab-reset.sh](./scripts/lab-reset.sh))

## 2. Guía por Objetivo Logrado ("Cómo se logró")
* **Obj. 1 (Inventario GLPI):** [objetivos/01-inventario-glpi/README.md](./objetivos/01-inventario-glpi/README.md)
* **Obj. 2 (Matriz de Criticidad):** [objetivos/02-matriz-criticidad/README.md](./objetivos/02-matriz-criticidad/README.md)
* **Obj. 3 (Syscollector y CVEs):** [objetivos/03-syscollector-vulnerabilidades/README.md](./objetivos/03-syscollector-vulnerabilidades/README.md)
* **Obj. 4 (Política y Lista Blanca):** [objetivos/04-politica-lista-blanca/README.md](./objetivos/04-politica-lista-blanca/README.md)
* **Obj. 5 (Postura y 10 Controles):** [objetivos/05-postura-hardening-10-controles/README.md](./objetivos/05-postura-hardening-10-controles/README.md)
* **Excelencia (CDB, Dashboard y Móviles):** [objetivos/06-excelencia-cdb-dashboard-moviles/README.md](./objetivos/06-excelencia-cdb-dashboard-moviles/README.md)
* **Incidente Simulado y MTTD / MTTR:** [objetivos/07-incidente-simulado-mttd-mttr/README.md](./objetivos/07-incidente-simulado-mttd-mttr/README.md)

## 3. Documentación Oficial y Entregables
* [E1 — Ficha del Reto y Matriz RACI](./docs/01-ficha-reto-raci.md)
* [E2 — Arquitectura Istmo SOC y Matriz de Criticidad](./docs/02-arquitectura-matriz-criticidad.md)
* [E4 — Informe de Postura, Vulnerabilidades y 10 Controles](./docs/03-informe-postura-vulnerabilidades.md)
* [Política de Uso Aceptable, Lista Blanca y BYOD](./docs/04-politica-uso-aceptable-whitelist.md)
* [Triage Documentado de 10 Alertas Reales](./docs/05-triage-10-alertas.md)
* [E5 — Plan de Respuesta a Incidentes (NIST SP 800-61 Rev. 3) y Playbook](./docs/06-irp-playbook-nist800-61.md)
* [E6 — Informe Forense Inicial, Hashes SHA-256 y Cadena de Custodia](./docs/07-informe-forense-custodia.md)
* [E7 — Acta de Simulacro Tabletop, Cronología, MTTD y MTTR](./docs/08-acta-tabletop-mttd-mttr.md)
* [E8 — Informe Ejecutivo y Lecciones Aprendidas](./docs/09-informe-ejecutivo.md)
* [E9 — Guion de Cápsula de Concienciación (5 minutos)](./docs/10-capsula-concienciacion.md)
* [Bitácora Semanal del Equipo](./BITACORA.md) · [Evidencias](./evidencias/capturas/README.md)
