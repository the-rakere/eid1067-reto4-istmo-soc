# Paso 02: Demostración de Inventario en GLPI y Móviles BYOD

### 1. Forzar sincronización de `glpi-agent` en ambos servidores
```bash
# En UBU-SOC (10.10.10.20):
sudo systemctl is-active glpi-agent
sudo glpi-agent --force --server=[http://10.10.10.20:8088/front/inventory.php](http://10.10.10.20:8088/front/inventory.php)
```
```powershell
# En WIN-SRV22 (10.10.10.10 - PowerShell Admin):
Get-Service glpi-agent
& "C:\Program Files\GLPI-Agent\glpi-agent.bat" --server="[http://10.10.10.20:8088/front/inventory.php](http://10.10.10.20:8088/front/inventory.php)" --force
```

### 2. Mostrar activos y móviles BYOD en GLPI (`http://10.10.10.20:8088`)
1. **Activos > Computadoras:** Señalar `WIN-SRV22` y `UBU-SOC` en estado **Producción**.
2. **Activos > Teléfonos (Excelencia):** Mostrar los **3 dispositivos móviles BYOD** registrados conforme a `POL-TI-004 v1.1`.
