# Paso 06: Demostración del Incidente Simulado (T1496) y MTTD / MTTR

## 1. Evidenciar `7-Zip 19.00` en Inventario (`WIN-SRV22`)
Validar en **GLPI (`WIN-SRV22 > Software`)** y **Wazuh (`Vulnerability Detection`)** o en PowerShell:

    Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object { $_.DisplayName -like "*7-Zip*" } | Select-Object DisplayName, DisplayVersion

## 2. Simulación controlada de minería (`MITRE T1496`) marcando `t0`
Ejecutar en **PowerShell (Administrador)** en **WIN-SRV22 (`10.10.10.10`)** usando el dominio real cargado en `dominios-mineria.cdb`:

    $t0 = Get-Date
    Write-Host "[t0 - INICIO]: $($t0.ToString('HH:mm:ss'))" -ForegroundColor Yellow
    Clear-DnsClientCache
    Resolve-DnsName -Name "stratum.cryptopool.iup" -ErrorAction SilentlyContinue | Out-Null
    $job = Start-Job -ScriptBlock { $end = (Get-Date).AddSeconds(20); while ((Get-Date) -lt $end) { [math]::Sqrt(987654321) | Out-Null } }
    Wait-Job $job | Out-Null; Remove-Job $job

## 3. Verificar alertas (`100402` / `100403`) y calcular `MTTD` / `MTTR`
En **UBU-SOC (`10.10.10.20`)** y **Wazuh Dashboard > Threat Hunting (`agente-win`)**:

    sudo docker exec single-node-wazuh.manager-1 grep -E '"id":"100402"|"id":"100403"' /var/ossec/logs/alerts/alerts.json | tail -n 6

* **MTTD (`t1 - t0`):** `<= 1 min` (disparo de **Regla `100402`** Nivel 12 por consulta DNS a `stratum.cryptopool.iup`).
* **MTTR (`t2 - t1`):** `<= 5 min` aplicando playbook NIST SP 800-61 Rev. 3 y retorno de CPU `< 10 %`.

* **Nota para pruebas repetidas:** Si ejecutas varias pruebas seguidas en el mismo minuto, alterna con `xmr-pool.pacifico-test.local` para evitar la supresión de caché DNS de Windows.
