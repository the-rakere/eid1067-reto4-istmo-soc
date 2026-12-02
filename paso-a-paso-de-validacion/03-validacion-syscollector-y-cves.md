# Paso 03: Demostración de Syscollector y 151 CVEs por Riesgo

### 1. Confirmar módulos activos en Wazuh (`UBU-SOC`)
```bash
sudo docker exec single-node-wazuh.manager-1 grep -A 6 "<vulnerability-detection>" /var/ossec/etc/ossec.conf
sudo docker exec single-node-wazuh.manager-1 grep -A 8 'wodle name="syscollector"' /var/ossec/etc/ossec.conf
```

### 2. Mostrar inventario y priorización en Wazuh (`https://10.10.10.20`)
1. **Endpoints Summary > WIN-SRV22 > Inventory Data:** Mostrar paquetes recolectados (`7-Zip 19.00`).
2. **Vulnerability Detection:** Mostrar los **151 CVEs** priorizados por $\text{Riesgo} = \text{CVSS} \times \text{Criticidad}$ ([`docs/03-informe-postura-vulnerabilidades.md`](../docs/03-informe-postura-vulnerabilidades.md)).
