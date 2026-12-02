# Guía Paso a Paso de Pruebas, Comprobación y Validación (Reto 4)

| Paso | Guía de Validación | Criterio de Aceptación |
| :---: | :--- | :--- |
| **01** | [01-validacion-red-fortigate-servicios.md](./01-validacion-red-fortigate-servicios.md) | Red `10.10.10.0/24`, Syslog `514/udp` y **5 contenedores** `Up`. |
| **02** | [02-validacion-inventario-glpi-y-moviles.md](./02-validacion-inventario-glpi-y-moviles.md) | **2 servidores** en GLPI + **3 dispositivos móviles BYOD**. |
| **03** | [03-validacion-syscollector-y-cves.md](./03-validacion-syscollector-y-cves.md) | Syscollector activo y **151 CVEs** priorizados por riesgo. |
| **04** | [04-validacion-hardening-postura-sca.md](./04-validacion-hardening-postura-sca.md) | `LC_ALL=C.UTF-8`, **10 controles** y mejora **≥ +15 pp**. |
| **05** | [05-validacion-excelencia-cdb-y-tablero.md](./05-validacion-excelencia-cdb-y-tablero.md) | `.cdb` compilados, regla **`100401`** (Nivel 12) y **3 paneles**. |
| **06** | [06-validacion-incidente-simulado-mttd-mttr.md](./06-validacion-incidente-simulado-mttd-mttr.md) | `7-Zip 19.00` + minería `T1496` (`100402`/`100403`), `MTTD`/`MTTR`. |
