# Paso 05: Validación de Excelencia (Listas CDB, Regla 100401 y Tablero)

**Objetivo:** Comprobar las listas CDB en el volumen persistente `single-node_wazuh_etc`, su registro en `/var/ossec/etc/ossec.conf`, la detección automática Nivel 12 (`100401`–`100404`) y los 3 paneles del Tablero de Cumplimiento.

---

## 1. Verificar y aplicar `<list>` en `/var/ossec/etc/ossec.conf` (`single-node_wazuh_etc`)

Si tras un reinicio o recreación no aparecen `<list>etc/lists/software-prohibido</list>` y `<list>etc/lists/dominios-mineria</list>` dentro de `/var/ossec/etc/ossec.conf`, aplícalo desde el host hacia el contenedor:

```bash
mkdir -p ~/eid1067-reto4-istmo-soc/servicios/wazuh/etc
sudo rm -f ~/eid1067-reto4-istmo-soc/servicios/wazuh/etc/ossec.conf
sudo docker cp single-node-wazuh.manager-1:/var/ossec/etc/ossec.conf ~/eid1067-reto4-istmo-soc/servicios/wazuh/etc/ossec.conf
sudo chown "$USER":"$USER" ~/eid1067-reto4-istmo-soc/servicios/wazuh/etc/ossec.conf

python3 - << 'PY'
path = "/home/therakere/eid1067-reto4-istmo-soc/servicios/wazuh/etc/ossec.conf"
with open(path, "r", encoding="utf-8") as f:
    data = f.read()

for lst in ["etc/lists/software-prohibido", "etc/lists/dominios-mineria"]:
    tag = f"<list>{lst}</list>"
    if tag not in data:
        if "<list>etc/lists/security-eventchannel</list>" in data:
            data = data.replace(
                "<list>etc/lists/security-eventchannel</list>",
                f"<list>etc/lists/security-eventchannel</list>\n    {tag}",
                1,
            )
        elif "<ruleset>" in data:
            data = data.replace("<ruleset>", f"<ruleset>\n    {tag}", 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(data)
PY

sudo docker cp ~/eid1067-reto4-istmo-soc/servicios/wazuh/etc/ossec.conf single-node-wazuh.manager-1:/var/ossec/etc/ossec.conf
sudo docker exec single-node-wazuh.manager-1 chown root:wazuh /var/ossec/etc/ossec.conf
sudo docker exec single-node-wazuh.manager-1 chmod 640 /var/ossec/etc/ossec.conf
sudo docker exec single-node-wazuh.manager-1 /var/ossec/bin/wazuh-analysisd -t
sudo docker exec single-node-wazuh.manager-1 /var/ossec/bin/wazuh-control restart
```

Luego verifica listas, `ossec.conf`, reglas del grupo `reto4` y `wazuh-analysisd -t`:

```bash
sudo docker exec single-node-wazuh.manager-1 ls -lh /var/ossec/etc/lists/
sudo docker exec single-node-wazuh.manager-1 grep -E "software-prohibido|dominios-mineria" /var/ossec/etc/ossec.conf
sudo docker exec single-node-wazuh.manager-1 sed -n '/<group name="reto4/,/<\/group>/p' /var/ossec/etc/rules/local_rules.xml
sudo docker exec single-node-wazuh.manager-1 /var/ossec/bin/wazuh-analysisd -t
```

**Resultado esperado:** Existen `software-prohibido.cdb` y `dominios-mineria.cdb`, ambas listas están declaradas en `ossec.conf` y `wazuh-analysisd -t` finaliza sin `WARNING: (7616)`.

---

## 2. Pruebas Controladas en Vivo (Alertas Nivel 12)

### 2.1 Disparo Real de Regla `100401` (Paquete Prohibido vía `dpkg` – MITRE `T1072`)
Instala temporalmente un paquete incluido en `software-prohibido.cdb` (`netcat-traditional`), verifica la alerta **Nivel 12** en `alerts.json` y desinstálalo al terminar:

```bash
sudo apt-get purge -y netcat-traditional 2>/dev/null || true
sudo apt-get update -qq && sudo apt-get install -y netcat-traditional
sleep 3
sudo docker exec single-node-wazuh.manager-1 grep -E '"id":"100401"' /var/ossec/logs/alerts/alerts.json | tail -n 1
sudo apt-get purge -y netcat-traditional && sudo apt-get autoremove -y
```

* **Resultado esperado:** JSON con `"level":12`, `"id":"100401"` y `"description":"Reto 4 - Software prohibido instalado detectado mediante lista CDB: netcat-traditional"`.

### 2.2 Disparo de Reglas `100402` y `100403` (Dominio de Minería – MITRE `T1496`)
En **`WIN-SRV22`** (PowerShell Administrador), lanza una consulta DNS hacia `pool.minexmr.local` (capturada por Sysmon Event ID `22` -> Regla `100402`):

```powershell
Resolve-DnsName -Name "pool.minexmr.local" -ErrorAction SilentlyContinue
```

En **`UBU-SOC`**, simula un evento transversal (`100403`) y verifica ambas alertas en el Manager:

```bash
logger -t xmrig "PRUEBA-CONTROLADA-RETO4: conexion a pool.minexmr.local"
sleep 3
sudo docker exec single-node-wazuh.manager-1 grep -E '"id":"10040[23]"' /var/ossec/logs/alerts/alerts.json | tail -n 3
```

---

## 3. Verificación en Wazuh Dashboard (`https://10.10.10.20`)

1. **Threat Hunting (`Security Alerts`):** Filtrar por `rule.groups: reto4` y confirmar las alertas **Nivel 12** (`100401`, `100402` y `100403`) con técnicas MITRE ATT&CK **`T1072`** y **`T1496`**.
2. **Tablero de Cumplimiento (`Explore > Dashboards`):** Abrir **`Tablero de Cumplimiento - Reto 4`** y validar los **3 paneles activos**:
   * **Panel 1 – Postura SCA por Agente:** Cumplimiento SCA de `UBU-SOC` y `WIN-SRV22`.
   * **Panel 2 – Alertas de Software Prohibido y Minería:** Eventos Nivel 12 de `rule.groups: reto4` y violaciones `POL-TI-004`.
   * **Panel 3 – Vulnerabilidades Detectadas:** Distribución de los **151 CVEs** por severidad y criticidad de activo.
