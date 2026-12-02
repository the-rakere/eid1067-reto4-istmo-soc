# Paso 02: Validación de Inventario en GLPI y Móviles BYOD
1. Ejecutar `sudo glpi-agent --force --server=http://10.10.10.20:8088/front/inventory.php` en `UBU-SOC` y `glpi-agent.bat --force` en `WIN-SRV22`.
2. Verificar en `http://10.10.10.20:8088`: **2 servidores** en *Activos > Computadoras* y **3 móviles BYOD simulados** en *Activos > Teléfonos*.
