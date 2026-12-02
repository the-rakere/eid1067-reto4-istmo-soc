# Paso 06: Demostración del Incidente Simulado (T1496) y MTTD / MTTR

## 1. Evidenciar `7-Zip 19.00` en Inventario (`WIN-SRV22`)
Validar en **GLPI (`WIN-SRV22 > Software`)** y **Wazuh (`Vulnerability Detection`)** o en PowerShell:

    Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object { $_.DisplayName -like "*7-Zip*" } | Select-Object DisplayName, DisplayVersion

## 2. Simulación controlada de minería (`MITRE T1496`) marcando `t0`
Ejecutar directamente en **PowerShell (Administrador)** en **WIN-SRV22 (`10.10.10.10`)** (en primer plano, sin subprocesos ni `Start-Job` para evitar artefactos temporales):

    Clear-DnsClientCache
    $t0 = Get-Date
    Write-Host "[t0 - INICIO]: $($t0.ToString('HH:mm:ss'))" -ForegroundColor Yellow
    Resolve-DnsName -Name "xmr-pool.pacifico-test.local" -ErrorAction SilentlyContinue | Out-Null
    $end = (Get-Date).AddSeconds(20)
    while ((Get-Date) -lt $end) { [math]::Sqrt(987654321) | Out-Null }
    Write-Host "[FIN SIMULACION]: $((Get-Date).ToString('HH:mm:ss'))" -ForegroundColor Green

## 3. Contención (Sinkhole DNS) y cálculo de `MTTD` / `MTTR`
Aplicar bloqueo en `hosts` y registrar `t2`:

    Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "`n0.0.0.0 pool.minexmr.local`n0.0.0.0 stratum.cryptopool.iup`n0.0.0.0 xmr-pool.pacifico-test.local"
    Clear-DnsClientCache
    $t2 = Get-Date
    Write-Host "[t2 - CONTENCION COMPLETADA]: $($t2.ToString('HH:mm:ss'))" -ForegroundColor Cyan

* **MTTD (`t1 - t0`):** `7,58 s` ($\le 1\text{ min}$, disparo de **Regla `100402`** Nivel 12 por consulta DNS a `xmr-pool.pacifico-test.local`).
* **MTTR (`t2 - t1`):** $\le 5\text{ min}$ aplicando playbook NIST SP 800-61 Rev. 3 y retorno de CPU `< 10 %`.
