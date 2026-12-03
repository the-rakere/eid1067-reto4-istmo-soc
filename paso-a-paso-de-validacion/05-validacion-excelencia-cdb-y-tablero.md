# Paso 05: Validación de Excelencia (Listas CDB, Regla 100401 y Tablero)

**Objetivo:** Comprobar la compilación de listas CDB, la carga en `ossec.conf`, la detección automática Nivel 12 (`100401`–`100404`) y los 3 paneles del Tablero de Cumplimiento.

---

## 1. Verificar Listas CDB (`.cdb`), `ossec.conf` y Reglas en `UBU-SOC`

Ejecuta en **`UBU-SOC`** (`10.10.10.20`) para confirmar los binarios compilados `.cdb`, su registro en `ossec.conf`, las reglas del grupo `reto4` y que `wazuh-analysisd -t` no arroje `WARNING: (7616)`:

```bash
sudo docker exec single-node-wazuh.manager-1 ls -lh /var/ossec/etc/lists/
sudo docker exec single-node-wazuh.manager-1 grep -E "software-prohibido|dominios-mineria" /var/ossec/etc/ossec.conf
sudo docker exec single-node-wazuh.manager-1 sed -n '/<group name="reto4/,/<\/group>/p' /var/ossec/etc/rules/local_rules.xml
sudo docker exec single-node-wazuh.manager-1 /var/ossec/bin/wazuh-analysisd -t
```

**Resultado esperado:** Existen `software-prohibido.cdb` y `dominios-mineria.cdb`, ambas listas están declaradas en `ossec.conf`, la regla `100401` evalúa `etc/lists/software-prohibido` y `wazuh-analysisd -t` finaliza sin advertencias `7616`.

---

## 2. Probar Regla `100401` (Nivel 12) y Tablero de Cumplimiento

1. Ejecutar prueba controlada de detección de software prohibido y verificar en **Threat Hunting** la alerta **`rule.id: 100401`** (Nivel 12).
2. Abrir el tablero personalizado **Tablero de Cumplimiento - Reto 4** en Wazuh Dashboard y verificar los **3 paneles activos**:
   * Cumplimiento SCA por agente.
   * Alertas de software prohibido y violaciones `POL-TI-004`.
   * Distribución de vulnerabilidades por criticidad de activo.
