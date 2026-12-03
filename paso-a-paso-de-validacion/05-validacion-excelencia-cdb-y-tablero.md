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

## 2. Probar Regla `100401` (Nivel 12) y Tablero de Cumplimiento

1. Ejecutar prueba controlada de detección de software prohibido y verificar en **Threat Hunting** la alerta **`rule.id: 100401`** (Nivel 12).
2. Abrir el tablero personalizado **Tablero de Cumplimiento - Reto 4** en Wazuh Dashboard y verificar los **3 paneles activos**:
   * Cumplimiento SCA por agente.
   * Alertas de software prohibido y violaciones `POL-TI-004`.
   * Distribución de vulnerabilidades por criticidad de activo.
