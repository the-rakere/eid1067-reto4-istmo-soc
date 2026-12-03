# Paso 02: Demostración de Inventario en GLPI y Móviles BYOD

**Objetivo:** Verificar el **Objetivo Específico 1** (inventario automático de hardware y software en **GLPI 10.0.16**) y el criterio de **Alcance de Excelencia** correspondiente al registro de dispositivos móviles institucionales/BYOD conforme a `POL-TI-004 v1.1`.

---

## 1. Forzar sincronización de `glpi-agent` en ambos servidores

### 1.1 En `UBU-SOC` (`10.10.10.20` – Bash)
```bash
sudo systemctl is-active glpi-agent
sudo glpi-agent --force --server=http://10.10.10.20:8088/front/inventory.php
```

**Resultado esperado en `UBU-SOC`:**
```text
active
```
*(El segundo comando finaliza sin errores tras enviar el inventario XML/JSON vía `HTTP 200 OK` al servidor GLPI).*

### 1.2 En `WIN-SRV22` (`10.10.10.10` – PowerShell Administrador)
```powershell
Get-Service glpi-agent
& "C:\Program Files\GLPI-Agent\glpi-agent.bat" --server="http://10.10.10.20:8088/front/inventory.php" --force
```

**Resultado esperado en `WIN-SRV22`:**
```text
Status   Name               DisplayName
------   ----               -----------
Running  glpi-agent         GLPI Agent
```
*(La ejecución forzada termina sin errores y actualiza la marca de tiempo de último contacto en GLPI).*

---

## 2. Validar activos y móviles BYOD en GLPI Web (`http://10.10.10.20:8088`)

1. **Activos > Ordenadores (2 servidores en `Producción`):**
   * **`UBU-SOC` (`10.10.10.20`):** Estado = `Producción`, Ubicación = `Sede Central`, SO = `Ubuntu 24.04.5 LTS`, con componentes de hardware y paquetes sincronizados.
   * **`WIN-SRV22` (`10.10.10.10`):** Estado = `Producción`, Ubicación = `Sala de Servidores`, SO = `Microsoft Windows Server 2022 Standard Evaluation`, con componentes y catálogo de aplicaciones en la pestaña **Software**.
2. **Activos > Teléfonos (3 dispositivos móviles BYOD – Alcance de Excelencia):**
   * **`MOV-ADM-01`:** `Samsung Galaxy A54 (BYOD)` — Smartphone — Estado: `Producción`.
   * **`MOV-DOC-02`:** `Apple iPhone 13 (BYOD)` — Smartphone — Estado: `Producción`.
   * **`MOV-BYOD-003`:** `Lenovo Tab P12 (Android 14)` — Tablet — Estado: `activo`.
