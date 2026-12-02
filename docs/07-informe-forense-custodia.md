EID1067 – Técnicas de Seguridad Informática I · Entregable 6

Informe forense inicial

Evidencia volátil, hashes SHA-256 y cadena de custodia – Caso IUP-2026-001

Instituto Universitario del Pacífico · 1 de diciembre de 2026 (v3.0)

Equipo: Lightning Wolves

Integrantes: Allan Caballero, Mery Solis, Daniela González

Clasificación: uso interno

1. Datos del caso

  ---------------------------------------------------------------------------------------------------------------------
  Campo                                 Detalle
  ------------------------------------- -------------------------------------------------------------------------------
  Identificador                         IUP-2026-001

  Tipo de incidente                     Software no autorizado y criptominería simulada (MITRE ATT&CK T1496)

  Naturaleza                            Incidente simulado en el laboratorio del Reto 4. No hay datos personales ni
                                        sistemas de producción.

  Fecha del incidente                   29 de noviembre de 2026 (Ubuntu 15:33 y Windows 20:02, hora -05:00)

  Activos examinados                    WIN-SRV22 (10.10.10.10, Windows Server 2022) y UBU-SOC (10.10.10.20, Ubuntu
                                        24.04.5)

  Responsable de adquisición            Allan Caballero (ingeniero de infraestructura defensiva)

  Responsable del análisis de alertas   Mery Solis (analista SOC)

  Responsable de custodia y registro    Daniela González (líder de respuesta y GRC)

  Autorización                          [Nombre de quien autoriza la adquisición y fecha]
  ---------------------------------------------------------------------------------------------------------------------

2. Resumen

Se ejecutaron dos simulaciones de criptominería con dominios ficticios registrados en la lista dominios-mineria de
Wazuh. En UBU-SOC, un script generó una línea de syslog que imitaba un proceso xmrig, resolvió los dominios y consumió
CPU durante 15 segundos; la regla 100403 (nivel 12) alertó en 1.616 segundos. En WIN-SRV22, un script con dos hilos
consumió CPU durante 25 segundos y resolvió tres dominios; Sysmon registró cada consulta (evento 22) y la regla 100402
(nivel 12) emitió tres alertas, con una detección promedio de 3.30 segundos.

Este informe documenta la evidencia disponible, el procedimiento de adquisición de evidencia volátil y la cadena de
custodia. Hallazgo principal: en la primera ejecución la contención y la limpieza se hicieron antes de capturar la
memoria, así que la evidencia volátil de ese momento no se conservó. El orden se corrigió en el playbook (preservar
antes de erradicar) y la sección 6 define la adquisición para la repetición controlada.

3. Alcance y limitaciones

-   Alcance: triage forense y evidencia volátil de los dos servidores, y los registros del SIEM.

-   No incluye imagen forense completa de disco ni análisis profundo de memoria.

-   Limitación: el escenario es simulado; los dominios son ficticios y el script de CPU no ejecuta minería real.

-   Limitación: en WIN-SRV22 se aplicó un sinkhole DNS, se vació la caché DNS y se eliminó C:\Temp\SimReto4 al
    contener el incidente; en UBU-SOC se eliminó /tmp/sim_miner_xmrig.sh. Lo recuperable proviene de los registros.

4. Metodología

Se sigue el principio de no alterar la evidencia y se respeta el orden de volatilidad (RFC 3227), de lo más volátil a
lo menos volátil:

1.  Hora del sistema y caché DNS.

2.  Memoria RAM.

3.  Conexiones de red y tabla de procesos.

4.  Registros (Sysmon, syslog, alertas de Wazuh).

5.  Archivos del disco relacionados con el incidente.

Herramientas: FTK Imager 8.3.0.27 (instalado en WIN-SRV22) o Magnet DumpIt para la memoria; PowerShell y utilidades de
Linux para el estado del sistema; Get-FileHash y sha256sum para los hashes. Cada evidencia se guarda en un volumen de
destino distinto del disco del sistema, de solo lectura una vez copiada, y se registra en la cadena de custodia.

5. Línea de tiempo

  ---------------------------------------------------------------------------------------------------------------------
  Hora (-05:00)                Hora (UTC)                        Evento
  ---------------------------- --------------------------------- ------------------------------------------------------
  29/11 15:33:12.219           20:33:12.219                      UBU-SOC: inicio del script simulador (T0).

  29/11 15:33:12.232           20:33:12.232                      UBU-SOC: syslog registra la línea del simulador
                                                                 (etiqueta reto4-sim).

  29/11 15:33:13.835           20:33:13.835                      UBU-SOC: alerta 100403, nivel 12, T1496 (MTTD 1.616
                                                                 s).

  29/11 15:34:00.837           20:34:00.837                      UBU-SOC: eliminación del script (contención, 47.002 s
                                                                 después de la detección).

  29/11 20:02:01.050           30/11 01:02:01.050                WIN-SRV22: consulta DNS a stratum.cryptopool.iup
                                                                 (Sysmon ID 22).

  29/11 20:02:03.099           30/11 01:02:03.099                WIN-SRV22: primera alerta 100402 (pool.minexmr.local).

  29/11 20:02:04.772           30/11 01:02:04.772                WIN-SRV22: alerta 100402 por stratum.cryptopool.iup
                                                                 (3.72 s tras la consulta).

  29/11 20:02:14.707           30/11 01:02:14.707                WIN-SRV22: consulta DNS a
                                                                 xmr-pool.pacifico-test.local.

  29/11 20:02:17.588           30/11 01:02:17.588                WIN-SRV22: alerta 100402 por
                                                                 xmr-pool.pacifico-test.local (2.88 s tras la
                                                                 consulta).

  29/11 20:02:42               30/11 01:02:42                    WIN-SRV22: fin de la carga simulada de CPU.

  29/11 20:05:01               30/11 01:05:01                    WIN-SRV22: sinkhole DNS, vaciado de caché y
                                                                 eliminación de C:\Temp\SimReto4 (T3, MTTR 177.9 s
                                                                 desde la primera alerta).
  ---------------------------------------------------------------------------------------------------------------------

[Alertas de la regla 100402 en WIN-SRV22.]

Figura 1. Alertas de la regla 100402 en WIN-SRV22.

[Alerta de la regla 100403 en UBU-SOC (dashboard de Wazuh).]

Figura 2. Alerta de la regla 100403 en UBU-SOC (dashboard de Wazuh).

6. Evidencias y adquisición

6.1 Inventario de evidencias

  -----------------------------------------------------------------------------------------------------------------------
  ID       Descripción                          Origen                Estado                 SHA-256
  -------- ------------------------------------ --------------------- ---------------------- ----------------------------
  E-01     Extracto de alerts.json con las      Manager de Wazuh      Disponible, falta      [hash]
           reglas 100402 y 100403                                     hashear                

  E-02     Registro Sysmon exportado (evtx) de  WIN-SRV22             Por exportar           [hash]
           WIN-SRV22                                                                         

  E-03     Líneas de syslog con la etiqueta     UBU-SOC               Por exportar           [hash]
           reto4-sim                                                                         

  E-04     Copia del script simulador de        Repositorio y equipos Disponible, falta      [hash]
           Windows y de Linux                                         hashear                

  E-05     Capturas del dashboard con las       Wazuh Dashboard       Disponibles            [hash]
           alertas                                                                           

  E-06     Volcado de memoria de WIN-SRV22      WIN-SRV22             Por adquirir           [hash]
                                                                      (repetición            
                                                                      controlada)            

  E-07     Procesos, conexiones y caché DNS de  WIN-SRV22             Por adquirir           [hash]
           WIN-SRV22                                                                         
  -----------------------------------------------------------------------------------------------------------------------

6.2 Procedimiento de adquisición (repetición controlada)

Tomar una instantánea de VMware antes de empezar. En WIN-SRV22, con el simulador en ejecución y antes de contener:

1.  Registrar la hora del sistema: Get-Date -Format o

2.  Caché DNS: Get-DnsClientCache | Export-Csv E:\Evidencia\dns_cache.csv -NoTypeInformation

3.  Memoria: FTK Imager, File, Capture Memory, destino E:\Evidencia\memoria_win-srv22.mem (incluir el archivo de
    paginación solo si hay espacio).

4.  Procesos: Get-Process | Sort-Object CPU -Descending | Select-Object -First 20 Id,ProcessName,CPU,Path | Export-Csv
    E:\Evidencia\procesos.csv

5.  Conexiones: Get-NetTCPConnection | Export-Csv E:\Evidencia\conexiones.csv

6.  Registro Sysmon: wevtutil epl Microsoft-Windows-Sysmon/Operational E:\Evidencia\sysmon.evtx

7.  Hashes: Get-FileHash -Algorithm SHA256 E:\Evidencia\* | Export-Csv E:\Evidencia\hashes.csv

En UBU-SOC:

1.  date -u; ps aux --sort=-%cpu | head -20 > procesos.txt; ss -tunap > conexiones.txt

2.  grep reto4-sim /var/log/syslog > syslog_reto4.txt

3.  docker exec single-node-wazuh.manager-1 grep -E "10040[1-3]" /var/ossec/logs/alerts/alerts.json >
    alertas_reto4.json

4.  sha256sum procesos.txt conexiones.txt syslog_reto4.txt alertas_reto4.json > hashes.txt

Una vez copiada cada evidencia, se verifica el hash en el destino y se registra en la cadena de custodia. Después se
continúa con la contención del playbook.

6.3 Cadena de custodia

  -----------------------------------------------------------------------------------------------------------------------
  ID       Fecha y hora           Entrega            Recibe                Motivo                Ubicación
  -------- ---------------------- ------------------ --------------------- --------------------- ------------------------
  E-01     [ ]                    Mery Solis         Daniela González      Registro de custodia  [ ]

  E-02     [ ]                    Allan Caballero    Daniela González      Registro de custodia  [ ]

  E-03     [ ]                    Allan Caballero    Daniela González      Registro de custodia  [ ]

  E-06     [ ]                    Allan Caballero    Daniela González      Registro de custodia  [ ]

  E-07     [ ]                    Allan Caballero    Daniela González      Registro de custodia  [ ]
  -----------------------------------------------------------------------------------------------------------------------

7. Análisis y hallazgos

7.1 Indicadores de compromiso observados

  ---------------------------------------------------------------------------------------------------------------------
  Tipo                         Valor                                           Fuente
  ---------------------------- ----------------------------------------------- ----------------------------------------
  Dominio                      pool.minexmr.local, stratum.cryptopool.iup,     Sysmon ID 22, regla 100402
                               xmr-pool.pacifico-test.local                    

  Cadena de comando            xmrig --url                                     syslog de UBU-SOC, regla 100403
                               stratum+tcp://pool.minexmr.local:3333 --user    
                               stratum.cryptopool.iup                          

  Archivo                      /tmp/sim_miner_xmrig.sh                         UBU-SOC

  Directorio                   C:\Temp\SimReto4                                WIN-SRV22

  Comportamiento               Dos hilos de CPU al máximo durante 25 s         Scripts del equipo
                               (Windows) y un bucle de 15 s (Linux)            
  ---------------------------------------------------------------------------------------------------------------------

7.2 Mapeo ATT&CK

  ----------------------------------------------------------------------------------------------------------------------
  Técnica                Nombre                                    Observación
  ---------------------- ----------------------------------------- -----------------------------------------------------
  T1496                  Resource Hijacking                        Consumo de CPU y consultas a dominios de minería
                                                                   (reglas 100402 y 100403).

  T1072                  Software Deployment Tools                 Mapeada en la regla 100401 para software prohibido
                                                                   instalado.

  T1059.001              PowerShell                                Los scripts de Windows se ejecutan con PowerShell
                                                                   (observado en el simulador; no es un mapeo de las
                                                                   reglas).
  ----------------------------------------------------------------------------------------------------------------------

7.3 Hallazgos

-   H1. La detección fue rápida y automática en ambos servidores (1.6 a 3.7 segundos).

-   H2. El orden de las acciones: la contención y la limpieza se hicieron sin capturar evidencia volátil. Corrección:
    el playbook PB-01 ahora exige preservar antes de erradicar.

-   H3. La regla 100401 no se dispara con instalaciones de paquetes porque evalúa un campo inexistente (dpkg_package)
    y no package. Está pendiente de corregir.

-   H4. Independiente del incidente, el inventario encontró software fuera de la línea base en WIN-SRV22 (Brave,
    Bonjour, Apple Mobile Device Support y CodeMeter) y una versión antigua de 7-Zip instalada para la validación.

-   H5. No hay indicios de movimiento lateral ni de salida de información en los registros revisados.

8. Impacto

  ---------------------------------------------------------------------------------------------------------------------
  Dimensión                     Evaluación
  ----------------------------- ---------------------------------------------------------------------------------------
  Confidencialidad              Sin evidencia de acceso a datos ni de exfiltración. No hay datos personales en los
                                equipos afectados.

  Integridad                    Se crearon y eliminaron archivos temporales del simulador; no se modificaron datos de
                                los servicios.

  Disponibilidad                Consumo de CPU limitado a 15 y 25 segundos; sin interrupción de servicios.

  Negocio (caso real)           La minería real elevaría la factura eléctrica y degradaría los equipos, como describe
                                el reto del instituto.
  ---------------------------------------------------------------------------------------------------------------------

9. Conclusiones y recomendaciones

1.  Ejecutar la repetición controlada con la adquisición de la sección 6.2 y completar hashes y cadena de custodia.

2.  Corregir la regla 100401 (campo package) y probarla con un paquete simulado.

3.  Configurar la respuesta activa de Wazuh para el bloqueo de dominios, con aprobación previa.

4.  Retirar el software fuera de la línea base o gestionar su excepción por ticket en GLPI.

5.  Conservar los scripts de simulación en el repositorio con su hash.

10. Declaración de integridad

Los firmantes declaran que la información de este informe refleja los hechos registrados y que la evidencia se manejó
según la cadena de custodia indicada.

  -----------------------------------------------------------------------------------------------------------------------
  Nombre y rol                            Firma                                   Fecha
  --------------------------------------- --------------------------------------- ---------------------------------------
  Allan Caballero, adquisición            [firma]                                 01/12/2026

  Mery Solis, análisis                    [firma]                                 01/12/2026

  Daniela González, custodia              [firma]                                 01/12/2026
  -----------------------------------------------------------------------------------------------------------------------
