# Paso 05: Validación de Excelencia (Listas CDB, Regla 100401 y Tablero)

**Objetivo:** Comprobar la compilación de listas CDB, la detección automática Nivel 12 (`100401`–`100403`) y los 3 paneles del Tablero de Cumplimiento.

## 1. Verificar Listas CDB (`.cdb`), `ossec.conf` y Reglas en `UBU-SOC`

Ejecuta en **UBU-SOC (`10.10.10.20`)** para confirmar los binarios compilados `.cdb`, la carga en `ossec.conf` y que la **Regla `100401`** evalúa el campo `package`:

    sudo docker exec single-node-wazuh.manager-1 ls -lh /var/ossec/etc/lists/software-prohibido* /var/ossec/etc/lists/dominios-mineria*
    sudo docker exec single-node-wazuh.manager-1 grep -E "software-prohibido|dominios-mineria" /var/ossec/etc/ossec.conf
    sudo docker exec single-node-wazuh.manager-1 sed -n '/<group name="reto4/,/<\/group>/p' /var/ossec/etc/rules/local_rules.xml
    sudo docker exec single-node-wazuh.manager-1 /var/ossec/bin/wazuh-analysisd -t

* **Resultado esperado:** Existen `software-prohibido.cdb` y `dominios-mineria.cdb`, la regla `100401` contiene `<list field="package" lookup="match_key">etc/lists/software-prohibido</list>` y `wazuh-analysisd -t` finaliza sin errores.

## 2. Pruebas Controladas en Vivo (Alertas Nivel 12)

### 2.1 Disparo Real de Regla `100401` (Paquete Prohibido vía `dpkg` – MITRE `T1072`)
Instala temporalmente un paquete incluido en `software-prohibido.cdb` (`netcat-traditional`), verifica la alerta **Nivel 12** en `alerts.json` y desinstálalo al terminar:

    sudo apt-get purge -y netcat-traditional 2>/dev/null || true
    sudo apt-get update -qq && sudo apt-get install -y netcat-traditional
    sleep 3
    sudo docker exec single-node-wazuh.manager-1 grep -E '"id":"100401"' /var/ossec/logs/alerts/alerts.json | tail -n 1
    sudo apt-get purge -y netcat-traditional && sudo apt-get autoremove -y

* **Resultado esperado:** JSON con `"level":12`, `"id":"100401"` y `"description":"Reto 4 - Software prohibido instalado detectado mediante lista CDB: netcat-traditional"`.

### 2.2 Disparo de Reglas `100402` y `100403` (Dominio de Minería – MITRE `T1496`)
En **WIN-SRV22** (PowerShell Admin), lanza una consulta DNS hacia `pool.minexmr.local` (capturada por Sysmon Event ID `22` -> Regla `100402`):

    Resolve-DnsName -Name "pool.minexmr.local" -ErrorAction SilentlyContinue

En **UBU-SOC**, simula un evento transversal (`100403`) y verifica ambas alertas en el Manager:

    logger -t xmrig "PRUEBA-CONTROLADA-RETO4: conexion a pool.minexmr.local"
    sleep 3
    sudo docker exec single-node-wazuh.manager-1 grep -E '"id":"10040[23]"' /var/ossec/logs/alerts/alerts.json | tail -n 3

## 3. Verificación en Wazuh Dashboard (`https://10.10.10.20`)

1. **Threat Hunting (`Security Alerts`):** Filtrar por `rule.groups: reto4` y confirmar las alertas **Nivel 12** (`100401`, `100402` y `100403`) con técnicas MITRE ATT&CK **`T1072`** y **`T1496`**.
2. **Tablero de Cumplimiento (`Explore > Dashboards`):** Abrir **`Cumplimiento y Gobierno de Activos - Reto 4`** y validar los **3 paneles activos**:
   * **Panel 1 – Postura SCA por Agente:** Muestra `UBU-SOC` (`71 %`) y `WIN-SRV22` (`71 %`).
   * **Panel 2 – Alertas de Software Prohibido y Minería:** Contabiliza los eventos Nivel 12 de `rule.groups: reto4`.
   * **Panel 3 – Vulnerabilidades Detectadas:** Distribución de los **151 CVEs** por severidad (`Vulnerability Detection`).
