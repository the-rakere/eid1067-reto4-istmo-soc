# Paso 06: Demostración del Incidente Simulado (T1496) y MTTD / MTTR

### 1. Evidenciar `7-Zip 19.00` desactualizado en `WIN-SRV22` (PowerShell)
```powershell
Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* |
  Where-Object { $_.DisplayName -like "*7-Zip*" } |
  Select-Object DisplayName, DisplayVersion
```

### 2. Ejecutar simulación controlada de minería (`MITRE T1496`) marcando `t0`
```powershell
$t0 = Get-Date
Write-Host "[t0 - INICIO]: $($t0.ToString('HH:mm:ss'))" -ForegroundColor Yellow
Resolve-DnsName -Name "pool.minexmr-test.local" -ErrorAction SilentlyContinue | Out-Null
eventcreate /ID 901 /L APPLICATION /T WARNING /SO "SIMULACION-MINERIA-RETO4" /D "Conexion a pool.minexmr-test.local"
$job = Start-Job -ScriptBlock { $end = (Get-Date).AddSeconds(20); while ((Get-Date) -lt $end) { [math]::Sqrt(987654321) | Out-Null } }
Wait-Job $job | Out-Null; Remove-Job $job
```

### 3. Verificar alertas (`100402` / `100403`) y calcular `MTTD` / `MTTR`
```bash
sudo docker exec single-node-wazuh.manager-1 grep -E '"id":"100402"|"id":"100403"' /var/ossec/logs/alerts/alerts.json | tail -n 6
```
* **MTTD ($t_1 - t_0$):** **<= 1 minuto** desde ejecución hasta alerta en Wazuh.
* **MTTR ($t_2 - t_1$):** **<= 5 minutos** siguiendo [`docs/06-irp-playbook-nist800-61.md`](../docs/06-irp-playbook-nist800-61.md) y verificación de CPU normal (< 10 %).
