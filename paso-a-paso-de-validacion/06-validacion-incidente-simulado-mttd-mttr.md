# Paso 06: Demostración del Incidente Simulado (T1496) y MTTD / MTTR

## 1. Instalar y evidenciar `7-Zip 19.00` en Inventario (`WIN-SRV22`)
En **PowerShell (Administrador)** en **WIN-SRV22 (`10.10.10.10`)**:

    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri "https://www.7-zip.org/a/7z1900-x64.msi" -OutFile "C:\Windows\Temp\7z1900-x64.msi"
    Start-Process msiexec.exe -Wait -ArgumentList '/i C:\Windows\Temp\7z1900-x64.msi /qn /norestart'
    Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object { $_.DisplayName -like "*7-Zip*" } | Select-Object DisplayName, DisplayVersion
    & "C:\Program Files\GLPI-Agent\glpi-agent.bat" --force
    Restart-Service WazuhSvc

Validar en **GLPI (`WIN-SRV22 > Software`)** y **Wazuh (`agente-win > Vulnerability Detection`)**.

## 2. Simulación controlada de minería (`MITRE T1496`) marcando `t0`
Ejecutar directamente en **PowerShell (Administrador)** en **WIN-SRV22 (`10.10.10.10`)** (en primer plano, sin subprocesos ni `Start-Job` para evitar artefactos temporales):

    Clear-DnsClientCache
    $t0 = Get-Date
    Write-Host "[t0 - INICIO]: $($t0.ToString('HH:mm:ss'))" -ForegroundColor Yellow
    Resolve-DnsName -Name "xmr-pool.pacifico-test.local" -ErrorAction SilentlyContinue | Out-Null
    $end = (Get-Date).AddSeconds(20)
    while ((Get-Date) -lt $end) { [math]::Sqrt(987654321) | Out-Null }
    Write-Host "[FIN SIMULACION]: $((Get-Date).ToString('HH:mm:ss'))" -ForegroundColor Green

## 3. Contención (Sinkhole DNS + Erradicación) y cálculo de `MTTD` / `MTTR`
Aplicar bloqueo en `hosts`, desinstalar `7-Zip 19.00` y registrar `t2`:

    Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "`n0.0.0.0 pool.minexmr.local`n0.0.0.0 stratum.cryptopool.iup`n0.0.0.0 xmr-pool.pacifico-test.local"
    Clear-DnsClientCache
    Start-Process msiexec.exe -Wait -ArgumentList '/x C:\Windows\Temp\7z1900-x64.msi /qn /norestart'
    Remove-Item "C:\Windows\Temp\7z1900-x64.msi" -Force -ErrorAction SilentlyContinue
    $t2 = Get-Date
    Write-Host "[t2 - CONTENCION COMPLETADA]: $($t2.ToString('HH:mm:ss'))" -ForegroundColor Cyan

* **MTTD (`t1 - t0`):** `7,58 s` ($\le 1\text{ min}$, disparo de **Regla `100402`** Nivel 12 por consulta DNS a `xmr-pool.pacifico-test.local`).
* **MTTR (`t2 - t1`):** $\le 5\text{ min}$ aplicando playbook NIST SP 800-61 Rev. 3 y retorno de CPU `< 10 %`.
