# E2 – Arquitectura Istmo SOC y Matriz de Criticidad de Activos

**Organización:** Instituto Universitario del Pacífico · **Marco:** NIST CSF 2.0 (`ID.AM`) y Ley 81 de 2019 (Panamá)

## 1. Diagrama de Arquitectura Lógica ("Istmo SOC")

                       [ INTERNET / WAN ]
                                |
                [ VMnet8 · NAT 192.168.234.0/24 ]
                                |
                                v
               +---------------------------------+
               | FORTIGATE-VM64 (10.10.10.1)     |
               | port1 WAN | port2 LAN .1/24     |
               | Syslog UDP/514 -> 10.10.10.20   |
               +--------+---------------+--------+
                        |               |
         VMnet2 (10.10.10.0/24)         v VMnet3 (172.16.10.0/24)
         LAN Producción                 DMZ Reservada
                        |
        +---------------+---------------+
        |                               |
        v                               v
    +-----------------------+   +-------------------------------+
    | WIN-SRV22 (.10.10)    |   | UBU-SOC (.10.20 · Ubuntu 24)  |
    | • Win Server 2022     |   | • Wazuh 4.8.0 + Listas CDB    |
    | • Wazuh + Sysmon64    |   | • GLPI 10.0.16 + MariaDB      |
    | • GLPI Agent (:8088)  |   | • Reglas 100401–100403        |
    +-----------------------+   +-------------------------------+

## 2. Matriz de Criticidad de Activos (CIA + Impacto al Negocio)
Escala `1–4` (`Total = C + I + D + IN`, máx. `16`): **Crítico (`14–16`)**, **Alto (`11–13`)**, **Medio (`8–10`)**, **Bajo (`4–7`)**.

| Activo | IP / Ubicación | C | I | D | IN | Total | Nivel | Factor | Justificación |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **UBU-SOC** | `10.10.10.20` | 4 | 4 | 4 | 4 | **16/16** | Crítico | `1.25` | Aloja Wazuh SIEM, GLPI y MariaDB; su caída deja ciego al SOC. |
| **WIN-SRV22** | `10.10.10.10` | 4 | 4 | 3 | 4 | **15/16** | Crítico | `1.20` | Servidor productivo monitoreado con Sysmon64 y telemetría. |
| **Wazuh SIEM** | Docker `UBU-SOC` | 4 | 4 | 3 | 4 | **15/16** | Crítico | `1.25` | Evidencia forense y alertas Nivel 12; clave para auditoría. |
| **FortiGate-VM** | `10.10.10.1` | 3 | 4 | 4 | 3 | **14/16** | Crítico | `1.20` | Único gateway WAN/LAN y fuente Syslog `UDP/514`. |
| **GLPI / MariaDB** | `10.10.10.20:8088` | 3 | 4 | 3 | 3 | **13/16** | Alto | `1.10` | CMDB maestra de activos y software; prima su integridad. |
| **MOV-ADM-01** | Galaxy A54 (BYOD) | 3 | 2 | 2 | 3 | **10/16** | Medio | `1.00` | Móvil administrativo en GLPI con acceso a correo. |
| **MOV-DOC-02** | iPhone 13 (BYOD) | 3 | 2 | 2 | 2 | **9/16** | Medio | `1.00` | Móvil docente en GLPI con información académica. |
| **MOV-BYOD-003** | Lenovo Tab P12 | 2 | 2 | 2 | 2 | **8/16** | Medio | `1.00` | Tableta BYOD de consulta general sin servicios críticos. |
