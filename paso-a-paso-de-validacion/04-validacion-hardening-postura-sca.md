# Paso 04: Validación de Hardening (10 Controles) y Postura SCA / Lynis

**Objetivo:** Verificar el **Objetivo Específico 5** (medición de postura antes y después de aplicar 10 controles priorizados de hardening en Linux y Windows, exigiendo una mejora mínima de **>= +15 puntos porcentuales**).

---

## 1. Verificar normalización de idioma (`LC_ALL=C.UTF-8`), UFW y Lynis en `UBU-SOC`

```bash
systemctl show wazuh-agent -p Environment
sudo ufw status verbose
sudo lynis audit system --quick
# O consulta instantánea del reporte generado:
sudo grep -E "^hardening_index=|^lynis_tests_done=" /var/log/lynis-report.dat
```

**Resultado esperado en `UBU-SOC`:**
```text
Environment=LC_ALL=C.UTF-8
Estado: activo
  Hardening index : 68 [#############       ]
  Tests performed : 254
```
*(Mejora verificada en Lynis respecto a la línea base inicial: **`60` -> `68`**).*

---

## 2. Verificar controles aplicados en `WIN-SRV22` (`10.10.10.10` – PowerShell Administrador)

```powershell
net accounts
Get-NetFirewallProfile | Select-Object Name, Enabled
Get-SmbServerConfiguration | Select-Object EnableSMB1Protocol, RequireSecuritySignature
```

**Resultado esperado en `WIN-SRV22`:**
* Longitud mínima de contraseña `>= 14`, historial `24`, bloqueo por intentos fallidos activo, perfiles de Firewall `True` y `EnableSMB1Protocol : False`.

---

## 3. Comparativa Oficial de Postura en Wazuh SCA (`https://10.10.10.20`)

1. **Línea Base Inicial (Capturas en `evidencias/capturas/`):**
   * **`UBU-SOC (002)` (`CIS Ubuntu Linux 24.04 LTS Benchmark v1.0.0`):** **`20 %`** (`33` Passed / `128` Failed) — ver [`linea-base-ubuntu.jpeg`](../evidencias/capturas/linea-base-ubuntu.jpeg).
   * **`WIN-SRV22 (001)` (`CIS Microsoft Windows Server 2022 Benchmark v1.0.0`):** **`31 %`** (`108` Passed / `231` Failed) — ver [`linea-base-windows.jpeg`](../evidencias/capturas/linea-base-windows.jpeg).
2. **Postura Post-Hardening (Wazuh > Endpoints > Configuration Assessment):**
   * **`UBU-SOC (002)`:** **`20 %` -> `53 %`** (**+33 pp** tras normalización `LC_ALL=C.UTF-8` y ejecución de [`scripts/hardening-ubuntu-final.sh`](../scripts/hardening-ubuntu-final.sh)).
   * **`WIN-SRV22 (001)`:** **`31 %` -> `56 %`** (**+25 pp** tras ejecución de [`scripts/hardening-windows-final.ps1`](../scripts/hardening-windows-final.ps1)).
