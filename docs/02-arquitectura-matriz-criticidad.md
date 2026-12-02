# E2 – Arquitectura Istmo SOC y Matriz de Criticidad de Activos
- **Topología:** `FortiGate-VM` (`10.10.10.1`, Syslog `514/udp`), `UBU-SOC` (`10.10.10.20`, Wazuh `4.8.0` + GLPI `10.0.16` + MariaDB `10.11`) y `WIN-SRV22` (`10.10.10.10`).
- **Criticidad (CIA + Impacto al Negocio):** Escala `1–4` alineada a Ley 81 de 2019 (`Crítico = 1.5`, `Alto = 1.25`, `Medio = 1.0`, `Bajo = 0.75`).
