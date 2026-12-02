EID1067 – Técnicas de Seguridad Informática I · Entregable 5

Plan de Respuesta a Incidentes y Playbook

Incidente tipo: software no autorizado y criptominería – Instituto Universitario del Pacífico

Código: IRP-TI-005 · Versión 1.0 · 1 de diciembre de 2026 (v3.0)

Equipo: Lightning Wolves

Integrantes: Allan Caballero, Mery Solis, Daniela González

Marco: NIST SP 800-61 Rev. 3 (NIST CSF 2.0) y Ley 81 de 2019 de Panamá

1. Propósito, alcance y supuestos

Este plan define cómo el Instituto Universitario del Pacífico detecta, contiene, erradica y se recupera de incidentes
de seguridad, y cómo se comunica y notifica durante el proceso. Su playbook principal cubre el escenario que motivó el
Reto 4: software no autorizado y criptominería en equipos del instituto que consumen CPU y energía sin que nadie lo
haya aprobado.

Alcance. Activos del laboratorio que representan la infraestructura institucional: servidor Linux UBU-SOC
(10.10.10.20, con GLPI, MariaDB y Wazuh en Docker), servidor Windows WIN-SRV22 (10.10.10.10), firewall FortiGate
(10.10.10.1), la CMDB en GLPI y los dispositivos móviles BYOD registrados.

Supuestos. (1) Wazuh recibe eventos de ambos servidores; (2) Sysmon64 está instalado en WIN-SRV22; (3) el inventario
de GLPI y Wazuh es la fuente de verdad de los activos; (4) la contención hoy es guiada (manual): no hay respuesta
activa automática configurada; (5) el plan se prueba con el incidente simulado del Reto 4 y con el tabletop
(entregable E7).

2. Marco de referencia: NIST SP 800-61 Rev. 3

La Revisión 3 de la SP 800-61 integra la respuesta a incidentes en la gestión de riesgos de ciberseguridad y la
organiza según las funciones del NIST CSF 2.0 (Gobernar, Identificar, Proteger, Detectar, Responder y Recuperar), con
mejora continua. Para que el plan sea legible con ambos enfoques, la tabla muestra también la equivalencia con las
cuatro fases clásicas.

  -----------------------------------------------------------------------------------------------------------------------
  Función CSF 2.0    Fase clásica              Qué hace el instituto                     Herramientas y evidencia
  ------------------ ------------------------- ----------------------------------------- --------------------------------
  Gobernar (GV)      Preparación               Política POL-TI-004, roles, criterios de  Este plan, POL-TI-004, matriz
                                               severidad, escalamiento y notificación.   RACI

  Identificar (ID)   Preparación               Inventario de activos con criticidad;     GLPI, matriz de criticidad (E2),
                                               gestión de vulnerabilidades.              syscollector, detección de CVE

  Proteger (PR)      Preparación               Hardening, lista blanca de software, UFW, Wazuh SCA, Lynis, listas CDB
                                               GPO y contraseñas.                        

  Detectar (DE)      Detección y análisis      Alertas de software y dominios            Wazuh reglas 100401 a 100403,
                                               prohibidos; triage; clasificación.        Sysmon ID 1 y 22, tablero de
                                                                                         cumplimiento

  Responder (RS)     Contención, erradicación  Análisis, contención, preservación de     Playbook PB-01, FTK Imager,
                     y recuperación            evidencia, comunicación y notificación.   hashes SHA-256, cadena de
                                                                                         custodia (E6)

  Recuperar (RC)     Contención, erradicación  Restauración, verificación y monitoreo    Instantáneas VMware, GLPI Agent,
                     y recuperación            reforzado.                                Wazuh SCA

  Mejorar (ID.IM)    Actividad posterior al    Lecciones aprendidas, ajuste de reglas,   Informe del incidente, acta de
                     incidente                 listas y política.                        tabletop (E7)
  -----------------------------------------------------------------------------------------------------------------------

3. Roles y responsabilidades

  ---------------------------------------------------------------------------------------------------------------------
  Rol                         Responsable             Responsabilidades en un incidente
  --------------------------- ----------------------- -----------------------------------------------------------------
  Líder de respuesta y GRC    Daniela González        Declara el incidente y su severidad, coordina al equipo, decide
                                                      la comunicación y la notificación legal, y firma el informe
                                                      final.

  Analista SOC                Mery Solis              Monitorea Wazuh, hace el triage de alertas, confirma verdadero o
                                                      falso positivo, mantiene reglas y listas CDB, registra la línea
                                                      de tiempo.

  Ingeniero de                Allan Caballero         Ejecuta la contención y la erradicación, aísla equipos, preserva
  infraestructura defensiva                           evidencia, restaura desde instantáneas y verifica con SCA y GLPI.

  Dirección de TI / Comité de Autoridad institucional Aprueba acciones de alto impacto (aislar un servidor crítico),
  seguridad                                           excepciones y comunicaciones externas.

  Usuarios                    Docentes y              Reportan anomalías (equipo lento o caliente, software
                              administrativos         desconocido) mediante ticket en GLPI y no manipulan evidencia.
  ---------------------------------------------------------------------------------------------------------------------

Los roles son de liderazgo, no de exclusividad: cualquier integrante debe poder ejecutar los pasos del playbook. Si el
líder no está disponible, lo reemplaza el analista SOC.

4. Clasificación de severidad

La severidad combina tres factores: el nivel de la alerta de Wazuh, la criticidad del activo (matriz E2: UBU-SOC 16/16
y WIN-SRV22 15/16) y si hay datos personales involucrados. Se toma el valor más alto.

  ----------------------------------------------------------------------------------------------------------------------
  Nivel         Severidad             Criterio                                       Ejemplo
  ------------- --------------------- ---------------------------------------------- -----------------------------------
  1             Baja                  Alerta informativa o falso positivo            Inicio de sesión PAM normal (regla
                                      confirmado; nivel Wazuh hasta 6; sin ejecución 5501).
                                      sospechosa.                                    

  2             Media                 Software fuera de la línea base sin indicios   Instalación de un paquete no
                                      de actividad maliciosa; nivel Wazuh de 7 a 11. listado (regla 2902).

  3             Alta                  Coincidencia con lista CDB (nivel 12) en un    Reglas 100401 a 100403 en un puesto
                                      equipo no crítico, o CVE crítico explotable.   de trabajo.

  4             Crítica               Coincidencia con lista CDB en un servidor con  Regla 100402 o 100403 en WIN-SRV22
                                      criticidad de 15 o más, varios equipos         o UBU-SOC.
                                      afectados, o datos personales expuestos.       
  ----------------------------------------------------------------------------------------------------------------------

5. Criterios de escalamiento y tiempos objetivo

  ----------------------------------------------------------------------------------------------------------------------
  Severidad          Cuándo escalar                            A quién                       Tiempo objetivo
  ------------------ ----------------------------------------- ----------------------------- ---------------------------
  Baja               No se escala. Se documenta en la          Analista SOC                  Triage en 4 horas
                     bitácora.                                                               

  Media              Si se repite o si el software no tiene    Líder de respuesta            Triage en 1 hora
                     justificación.                                                          

  Alta               De inmediato tras confirmar la alerta.    Líder de respuesta y          Triage en 15 minutos;
                                                               Dirección de TI               contención en 1 hora

  Crítica            De inmediato; se convoca al equipo        Dirección de TI y Comité de   Triage en 15 minutos;
                     completo.                                 seguridad                     contención en 30 minutos;
                                                                                             aviso a Dirección en 1 hora
  ----------------------------------------------------------------------------------------------------------------------

Se escala un nivel adicional cuando: la actividad persiste después de la contención, aparece en un segundo equipo, hay
indicios de salida de información, o se afecta un activo con criticidad de 15 o más. Estos tiempos son objetivos
internos; en la simulación del Reto 4 la detección tardó entre 1.6 y 3.7 segundos y la contención entre 47 y 178
segundos.

6. Plan de comunicación

  ----------------------------------------------------------------------------------------------------------------------
  Destinatario              Cuándo                       Quién comunica               Contenido
  ------------------------- ---------------------------- ---------------------------- ----------------------------------
  Equipo de respuesta       Al declarar el incidente     Líder de respuesta           Severidad, activos afectados,
                                                                                      asignaciones y canal de
                                                                                      coordinación.

  Dirección de TI / Rector  Severidad alta o crítica;    Líder de respuesta           Resumen en lenguaje no técnico:
                            actualización cada hora                                   qué pasó, impacto, qué se hace y
                            mientras dure                                             qué se necesita.

  Usuarios afectados        Cuando se aísla un equipo o  Dirección de TI              Qué servicio está afectado, tiempo
                            servicio                                                  estimado y qué deben hacer.

  ANTAI y titulares         Si hay datos personales en   Líder de respuesta, con      Naturaleza del incidente, datos
  afectados                 riesgo (sección 7)           aprobación de la Dirección   afectados, medidas tomadas y
                                                                                      recomendaciones.

  CSIRT Panamá (AIG)        Incidentes de severidad      Líder de respuesta           Descripción técnica, indicadores
                            crítica o con posible                                     de compromiso y acciones de
                            impacto externo                                           contención.
  ----------------------------------------------------------------------------------------------------------------------

Regla de comunicación: un solo portavoz, hechos confirmados antes que hipótesis, y todo mensaje queda registrado en la
bitácora con fecha y hora.

7. Notificación legal

La Ley 81 de 2019 de protección de datos personales (en vigor desde el 29 de marzo de 2021 y reglamentada por el
Decreto Ejecutivo 285 de 2021) establece el principio de seguridad de los datos y exige que, ante un incidente que
ponga en riesgo datos personales, se notifique a la autoridad (ANTAI) y a los titulares afectados. La ley habla de
notificar de inmediato; algunos análisis publicados señalan un máximo de 72 horas en el reglamento. El instituto
adopta 72 horas como tope interno y procura notificar mucho antes. [verificar el texto oficial del Decreto 285 antes
de la defensa]

  ---------------------------------------------------------------------------------------------------------------------
  Pregunta de decisión                        Acción
  ------------------------------------------- -------------------------------------------------------------------------
  ¿Hay datos personales en los sistemas       Si no, no hay notificación a ANTAI; se documenta la decisión. Si sí,
  afectados?                                  continuar.

  ¿Hubo acceso, pérdida, alteración o salida  Si sí, el Líder de respuesta prepara la notificación con la información
  de esos datos, o riesgo razonable de ello?  del incidente y la envía con aprobación de la Dirección.

  ¿Es posible identificar a los titulares     Si sí, se les comunica qué datos, qué riesgo y qué medidas deben tomar.
  afectados?                                  

  ¿El incidente tiene impacto externo o es    Se informa también al CSIRT Panamá (AIG).
  crítico?                                    
  ---------------------------------------------------------------------------------------------------------------------

En el incidente simulado del Reto 4 los sistemas afectados no tenían datos personales y no hubo exfiltración, por lo
que no correspondía notificar. La decisión queda registrada en el acta del tabletop (E7).

8. Playbook PB-01: software no autorizado y criptominería

Disparadores: alertas de Wazuh de las reglas 100401 (paquete de la lista software-prohibido), 100402 (consulta DNS a
un dominio de la lista dominios-mineria) y 100403 (coincidencia de nombres de software o dominios en logs);
discrepancia entre el inventario de GLPI y el de Wazuh; reporte de un usuario sobre un equipo lento o caliente;
aumento de consumo de CPU o energía.

Técnicas ATT&CK asociadas: T1496 (Resource Hijacking) y T1072 (herramientas de despliegue de software).

8.1 Detección y análisis

  ----------------------------------------------------------------------------------------------------------------------------
  #      Acción                                    Responsable        Herramienta o comando                  Tiempo
  ------ ----------------------------------------- ------------------ -------------------------------------- -----------------
  1      Confirmar la alerta y anotar la hora de   Analista SOC       Wazuh Dashboard, Threat Hunting,       5 min
         inicio (T0) y la de detección (T_DET).                       filtro rule.groups: reto4              

  2      Identificar el agente, el activo y su     Analista SOC       GLPI (Activos, Ordenadores) y matriz   5 min
         criticidad.                                                  E2                                     

  3      Descartar falso positivo: comparar el     Analista SOC       GLPI, POL-TI-004                       5 min
         software con la lista blanca de                                                                     
         POL-TI-004 y con el ticket de instalación                                                           
         en GLPI.                                                                                            

  4      Revisar procesos y DNS del equipo (Sysmon Analista SOC /     Get-WinEvent -LogName                  10 min
         ID 1 y 22; procesos con más CPU).         Ingeniero          Microsoft-Windows-Sysmon/Operational   
                                                                      -MaxEvents 20; ps aux --sort=-%cpu |   
                                                                      head                                   

  5      Clasificar la severidad (sección 4) y     Líder de respuesta Matriz de severidad                    5 min
         declarar el incidente.                                                                              
  ----------------------------------------------------------------------------------------------------------------------------

8.2 Contención

  -----------------------------------------------------------------------------------------------------------------------------
  #      Acción                                    Responsable        Herramienta o comando                   Tiempo
  ------ ----------------------------------------- ------------------ --------------------------------------- -----------------
  6      Cortar la comunicación con los dominios   Ingeniero          Windows: agregar 0.0.0.0 por dominio en 5 min
         de minería (sinkhole DNS local).                             C:\Windows\System32\drivers\etc\hosts y 
                                                                      ejecutar ipconfig /flushdns             

  7      Detener el proceso que consume CPU sin    Ingeniero          Stop-Process (Windows) o kill (Linux)   5 min
         borrar aún el archivo.                                                                               

  8      Si hay actividad en más equipos o         Ingeniero, con     FortiGate (tercera política libre) o    10 min
         persiste, aislar el equipo con una        aprobación de la   VMware, Connected                       
         política de bloqueo con registro en el    Dirección si es un                                         
         FortiGate o desconectando su adaptador de servidor                                                   
         red virtual.                                                                                         
  -----------------------------------------------------------------------------------------------------------------------------

8.3 Preservación de evidencia

  -----------------------------------------------------------------------------------------------------------------------
  #      Acción                                    Responsable        Herramienta o comando             Tiempo
  ------ ----------------------------------------- ------------------ --------------------------------- -----------------
  9      Antes de erradicar, tomar una instantánea Ingeniero          VMware, FTK Imager o DumpIt,      15 min
         de la VM y capturar la evidencia volátil                     Get-Process,                      
         (memoria, procesos, conexiones, caché                        Get-NetTCPConnection,             
         DNS).                                                        Get-DnsClientCache                

  10     Calcular el hash SHA-256 de cada          Ingeniero y Líder  Get-FileHash -Algorithm SHA256 o  10 min
         evidencia y abrir la cadena de custodia                      sha256sum                         
         (informe E6).                                                                                  

  11     Exportar las alertas y el registro de     Analista SOC       alerts.json del manager,          10 min
         eventos relevantes.                                          exportación de Sysmon (evtx)      
  -----------------------------------------------------------------------------------------------------------------------

8.4 Erradicación y recuperación

  -----------------------------------------------------------------------------------------------------------------------
  #      Acción                                    Responsable        Herramienta o comando             Tiempo
  ------ ----------------------------------------- ------------------ --------------------------------- -----------------
  12     Eliminar el software o el script y        Ingeniero          Windows: eliminar el directorio   15 min
         revisar persistencia (tareas programadas,                    del artefacto; Linux: dpkg -r     
         servicios, cron).                                            paquete y eliminar temporales     

  13     Si la versión era vulnerable, retirarla o Ingeniero          Vulnerability Detection, GLPI     15 min
         actualizarla y documentar los CVE.                                                             

  14     Si hay dudas de integridad, restaurar     Ingeniero          VMware, instantánea               30 min
         desde la instantánea limpia y reaplicar                      Fase2-Inicio-LineaBase            
         controles.                                                                                     

  15     Verificar: sincronizar inventario,        Analista SOC /     glpi-agent.bat --force, Wazuh     24 a 72 h
         repetir SCA y confirmar que no reaparecen Ingeniero          SCA, tablero                      
         alertas durante 24 a 72 horas.                                                                 
  -----------------------------------------------------------------------------------------------------------------------

8.5 Actividad posterior

-   Calcular MTTD (detección menos inicio) y MTTR (contención menos detección) y compararlos con los objetivos.

-   Actualizar la lista CDB y la política si se descubrió software o dominios nuevos.

-   Realizar la reunión de lecciones aprendidas en los cinco días siguientes y registrar las acciones con responsable
    y fecha.

-   Entregar el informe del incidente a la Dirección (formato del entregable E8).

9. Playbook PB-02: vulnerabilidad crítica en software instalado

  ----------------------------------------------------------------------------------------------------------------------
  #      Acción                                                Responsable                  Evidencia
  ------ ----------------------------------------------------- ---------------------------- ----------------------------
  1      Confirmar que el CVE aplica a la versión instalada y  Analista SOC                 Vulnerability Detection,
         no es un falso positivo (por ejemplo, un CPE mal                                   ficha del paquete
         asociado).                                                                         

  2      Calcular el riesgo: CVSS por el factor de criticidad  Analista SOC                 Tabla de riesgo
         del activo (1.25 para UBU-SOC, 1.20 para WIN-SRV22).                               

  3      Definir plazo: crítico en 7 días, alto en 30 días,    Líder de respuesta           Registro de decisión
         medio en 90 días, o mitigar con control                                            
         compensatorio.                                                                     

  4      Actualizar o retirar el software y volver a escanear. Ingeniero                    Nuevo escaneo de
                                                                                            vulnerabilidades

  5      Actualizar el inventario y cerrar el hallazgo en la   Analista SOC                 GLPI, bitácora
         bitácora.                                                                          
  ----------------------------------------------------------------------------------------------------------------------

10. Métricas del plan

Definiciones: MTTD = momento de la detección menos momento de inicio. MTTR = momento de la contención menos momento de
la detección. Resultados medidos en el incidente simulado del Reto 4 (29/11/2026):

  ----------------------------------------------------------------------------------------------------------------------
  Escenario                 MTTD                         MTTR                         Regla que detectó
  ------------------------- ---------------------------- ---------------------------- ----------------------------------
  UBU-SOC                   1.616 s                      47.002 s                     100403 (nivel 12, T1496)

  WIN-SRV22                 3.30 s (promedio de 3.72 s y 177.9 s                      100402 (nivel 12, T1496), tres
                            2.88 s)                                                   alertas
  ----------------------------------------------------------------------------------------------------------------------

Objetivos de mejora: mantener el MTTD por debajo de 1 minuto, el MTTR por debajo de 5 minutos para severidad alta y
crítica, y cero falsos negativos en las pruebas de las listas CDB (la regla 100401 fue corregida (campo package) y validada en vivo).

11. Pruebas, mantenimiento y limitaciones

-   El plan se prueba con un ejercicio de mesa (acta E7) y con la simulación técnica del Reto 4, y se revisa cada seis
    meses o después de cada incidente.

-   Limitación: la contención es manual. Una mejora prevista es configurar la respuesta activa de Wazuh para bloquear
    dominios o aislar el agente, con aprobación previa.

-   Limitación: los tiempos objetivo son internos y se ajustarán con datos reales de incidentes.

Anexo A. Formulario de reporte de incidente

  ---------------------------------------------------------------------------------------------------------------------
  Campo                                 Valor
  ------------------------------------- -------------------------------------------------------------------------------
  Identificador del incidente           [IUP-AAAA-NNN]

  Fecha y hora de detección (UTC y      [ ]
  -05:00)                               

  Quién detectó y cómo                  [ ]

  Activos afectados (nombre, IP,        [ ]
  criticidad)                           

  Regla o síntoma que lo disparó        [ ]

  Severidad asignada                    [Baja / Media / Alta / Crítica]

  ¿Datos personales involucrados?       [Sí / No]

  Acciones de contención y hora         [ ]

  Evidencia recolectada (hashes         [ ]
  SHA-256)                              

  Notificaciones realizadas (quién,     [ ]
  cuándo)                               

  MTTD y MTTR                           [ ]

  Lecciones y acciones de mejora        [ ]
  ---------------------------------------------------------------------------------------------------------------------

Anexo B. Lista de verificación de cierre

-   Alerta confirmada y severidad registrada.

-   Contención aplicada y verificada.

-   Evidencia preservada con hashes y cadena de custodia.

-   Software o artefacto eliminado y persistencia revisada.

-   Inventario sincronizado y SCA repetido sin regresiones.

-   Comunicaciones y notificaciones realizadas o descartadas con justificación.

-   MTTD y MTTR calculados.

-   Lecciones aprendidas registradas y política o listas actualizadas.
