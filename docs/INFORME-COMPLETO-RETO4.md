# EID1067 – Informe Técnico Completo Reto 4: "¿Quién instaló eso?"

EID1067 – Técnicas de Seguridad Informática I

Reto 4: “¿Quién instaló eso?”

Gobierno e identificación de activos – Instituto Universitario del Pacífico

Informe técnico de implementación y evidencias

Equipo: Lightning Wolves

Integrantes: Mery Solis, Allan Caballero, Daniela González

Docente: Juan Pablo Zelayandia

30 de noviembre de 2026


## 1. Resumen ejecutivo

El Instituto Universitario del Pacífico tiene tres sedes y no sabe con certeza cuántos equipos posee ni qué software corre en ellos. Un programa desconocido consumiendo el 100 % del CPU y una factura eléctrica 40 % más alta motivaron este reto. La pregunta esencial es cómo gobernar la seguridad de una organización que no conoce sus propios activos.

Sobre el homelab (FortiGate, UBU-SOC y WIN-SRV22) se desplegó un inventario con GLPI y GLPI Agent, se aprovechó el inventario y la detección de vulnerabilidades de Wazuh para encontrar software fuera de línea base y CVE, se redactó la política de uso aceptable y software autorizado (POL-TI-004), y se construyó el alcance de excelencia: listas CDB con software y dominios prohibidos que generan alertas, un tablero de cumplimiento y un inventario de dispositivos móviles simulados. Un incidente simulado de criptominería se detectó automáticamente en ambos servidores en pocos segundos.

Pendiente al cierre de este documento: demostrar que la mejora de postura alcanza los 15 puntos porcentuales exigidos (la comparación equivalente todavía no los alcanza; ver sección 8) y lograr la alerta de la regla 100401 con un evento real de instalación de software prohibido (ya se identificó la causa). La sección 12 detalla estos puntos.

Estado de avance por requisito


| Requisito del reto | Estado | Detalle |
| :--- | :--- | :--- |
| 1. GLPI con GLPI Agent en WIN-SRV22 y UBU-SOC | Cumplido | Dos agentes reportando hardware y software (sección 4). |
| 2. Matriz de criticidad (C, I, D, impacto) | Cumplido | Matriz de 8 activos con C, I, D, impacto y clasificación (sección 5). |
| 3. Syscollector y detección de vulnerabilidades de Wazuh | Cumplido | 151 CVE indexados; 82 en WIN-SRV22 (sección 6). |
| 4. Política de uso aceptable y lista blanca | Elaborada | POL-TI-004 v1.0 (sección 7 y Anexo A). |
| 5. Postura antes y después con 10 controles | Parcial | Líneas base del 22/11 y mediciones posteriores registradas; falta demostrar +15 pp comparables (sección 8). |
| Excelencia (a): lista CDB con alerta | Cumplido con observación | Reglas 100402 y 100403 demostradas; 100401 con causa identificada, pendiente de corregir y probar (sección 9.1). |
| Excelencia (b): tablero de cumplimiento | Cumplido | Los tres paneles operativos; el Panel 3 muestra ambos servidores (sección 9.2). |
| Excelencia (c): móviles simulados | Cumplido | Tres dispositivos BYOD en GLPI (sección 9.3). |
| Incidente simulado con MTTD y MTTR | Cumplido | Ubuntu y Windows (sección 10). |


## 2. Alcance y objetivos

Reto: construir un inventario confiable de hardware y software con criticidad asignada, detectar software no autorizado o vulnerable y mejorar al menos 15 puntos porcentuales la postura de seguridad medida. El reto se alinea con las funciones Gobernar e Identificar del NIST CSF 2.0.

Objetivos específicos:

Desplegar GLPI con GLPI Agent en WIN-SRV22 y UBU-SOC.

Definir una matriz de criticidad (confidencialidad, integridad, disponibilidad e impacto al negocio) para todos los activos.

Usar el inventario de Wazuh (syscollector) y su módulo de detección de vulnerabilidades para encontrar software no autorizado y CVE.

Redactar una política de uso aceptable y de software autorizado (lista blanca).

Medir la postura antes y después (Wazuh SCA, CIS-CAT Lite, Lynis) y aplicar 10 controles priorizados.

Alcance de excelencia: lista CDB en Wazuh con software prohibido que genere alerta, tablero de cumplimiento e inventario de dispositivos móviles simulados.

Validación: instalar una versión antigua de un programa común y ejecutar un script que consume CPU y consulta un dominio ficticio de minería registrado como indicador en una lista de Wazuh.


## 3. Arquitectura y activos

El laboratorio corre sobre VMware Workstation. La LAN es VMnet2 (10.10.10.0/24) y el FortiGate es la puerta de enlace en 10.10.10.1. GLPI, MariaDB y Wazuh corren en contenedores Docker sobre UBU-SOC.

Para ajustar el entorno al alcance estricto del reto, se retiraron los servicios de otros retos (honeypot, IDS, WAF y aplicación vulnerable). Permanecen activos solo los contenedores del Reto 4: wazuh.manager, wazuh.indexer, wazuh.dashboard, glpi_app y glpi_db.


| Activo | Sistema | Dirección IP | Función en el reto |
| :--- | :--- | :--- | :--- |
| FortiGate-VM | FortiOS 7.4.12 | 10.10.10.1 (LAN) | Puerta de enlace y envío de Syslog a Wazuh. |
| UBU-SOC | Ubuntu 24.04.5 LTS | 10.10.10.20 | Docker: GLPI, MariaDB y Wazuh (manager, indexer, dashboard). Agentes Wazuh y GLPI. |
| WIN-SRV22 | Windows Server 2022 Standard Evaluation | 10.10.10.10 | Agentes Wazuh y GLPI; Sysmon64 con configuración SwiftOnSecurity. |
| MOV-ADM-01 | Samsung Galaxy A54 (BYOD) | N/A (simulado) | Dispositivo móvil simulado en GLPI. |
| MOV-DOC-02 | Apple iPhone 13 (BYOD) | N/A (simulado) | Dispositivo móvil simulado en GLPI. |
| MOV-BYOD-003 | Lenovo Tab P12 (Android 14) | N/A (simulado) | Tableta simulada en GLPI. |

(cuando tengamos el diagrama lo insertamos aquí)


## 4. Inventario con GLPI (objetivo 1)

GLPI se despliega con Docker Compose en UBU-SOC (contenedor glpi_app, publicado en el puerto 8088, y glpi_db con MariaDB 10.11). El GLPI Agent corre como servicio en ambos servidores y sincroniza el inventario con la consola web.

Estado inicial: ambos equipos aparecían sincronizados, pero con las columnas Estado y Ubicaciones vacías.


![Figura 1](../evidencias/informe-figuras/figura-01.png)

*Figura 1. GLPI, ordenadores sincronizados (estado inicial, sin estado ni ubicación).*

El 28 de noviembre se normalizaron los activos: UBU-SOC quedó en estado Producción y ubicación Sede Central; WIN-SRV22 quedó en Producción y Sala de Servidores (nombre unificado con el agente WIN-SRV22).


![Figura 2](../evidencias/informe-figuras/figura-02.png)

*Figura 2. GLPI, ordenadores con estado Producción y ubicación asignada.*

Los servicios de agentes y la comunicación con el SIEM se verificaron en ambos equipos.


![Figura 3](../evidencias/informe-figuras/figura-03.png)

*Figura 3. Wazuh Manager: agentes 001 (agente-win) y 002 (UBU-SOC) activos.*


![Figura 4](../evidencias/informe-figuras/figura-04.png)

*Figura 4. WIN-SRV22: servicios glpi-agent y WazuhSvc en ejecución (antes de instalar Sysmon).*


## 5. Matriz de criticidad (objetivo 2)

Cada activo se evalúa en cuatro criterios (confidencialidad, integridad, disponibilidad e impacto al negocio) con una escala de 1 a 4, para un máximo de 16 puntos. Esa puntuación se usa como factor de riesgo en la priorización de vulnerabilidades (sección 6.3): UBU-SOC obtuvo 16/16 y WIN-SRV22 15/16. En cada criterio, 4 = crítico, 3 = alto, 2 = medio y 1 = bajo. El total define el nivel del activo: Crítico (14 a 16), Alto (11 a 13), Medio (8 a 10) o Bajo (4 a 7).


| Activo | C | I | D | Impacto | Total | Nivel | Justificación |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| UBU-SOC | 4 | 4 | 4 | 4 | 16/16 | Crítico | Aloja Wazuh, GLPI y MariaDB. Si cae, se pierden el SIEM y el inventario; si se altera, se pierde la confianza en los datos. |
| WIN-SRV22 | 4 | 4 | 3 | 4 | 15/16 | Crítico | Servidor Windows con Sysmon y logs sensibles. Su caída es recuperable con instantáneas, por eso D = 3. |
| FortiGate-VM | 3 | 4 | 4 | 3 | 14/16 | Crítico | Única salida a Internet y origen del Syslog hacia Wazuh. Una política alterada expone toda la LAN. Su configuración es sensible, pero no contiene datos de usuarios. |
| GLPI / MariaDB (datos de inventario) | 3 | 4 | 3 | 3 | 13/16 | Alto | Revela topología y versiones de software. Es la base de las decisiones de gobierno, por lo que su integridad pesa más que su disponibilidad. |
| Wazuh (alertas y logs) | 4 | 4 | 3 | 4 | 15/16 | Crítico | Los logs contienen comandos, usuarios y eventos de seguridad. Si se manipulan, se oculta un ataque; si el servicio cae, se pierde detección, pero la operación continúa. |
| MOV-ADM-01 | 3 | 2 | 2 | 3 | 10/16 | Medio | Móvil BYOD del personal administrativo con acceso a correo y datos institucionales; su pérdida o robo expone información. |
| MOV-DOC-02 | 3 | 2 | 2 | 2 | 9/16 | Medio | Móvil BYOD de docentes con acceso a información académica; es reemplazable sin afectar la operación. |
| MOV-BYOD-003 | 2 | 2 | 2 | 2 | 8/16 | Medio | Tableta de uso general con pocos datos sensibles y fácil de sustituir. |

Nota: C = confidencialidad, I = integridad, D = disponibilidad. Los móviles son dispositivos BYOD simulados registrados en GLPI (sección 9.3). Los factores de riesgo de la sección 6.3 (1.25 y 1.20) provienen de los totales de UBU-SOC y WIN-SRV22.


## 6. Inventario de Wazuh y detección de vulnerabilidades (objetivo 3)


### 6.1 Configuración del manager

En el manager de Wazuh 4.8.0 están habilitados el módulo syscollector (intervalo de 1 hora, escaneo al iniciar, hardware incluido) y la detección de vulnerabilidades (feed actualizado cada 60 minutos).


![Figura 5](../evidencias/informe-figuras/figura-05.png)

*Figura 5. ossec.conf: syscollector y vulnerability-detection habilitados.*


### 6.2 Software fuera de la línea base

El inventario de paquetes de WIN-SRV22 permitió identificar software que no forma parte de la línea base institucional: Brave 158.1.100.59, Bonjour 3.1.0.1, Apple Mobile Device Support 18.0.0.33 y CodeMeter Runtime Kit v8.20 (asociado a Exterro FTK Imager 8.3.0.27). Además se instaló de forma controlada 7-Zip 19.00 (x64), una versión antigua, para validar la detección.


![Figura 6](../evidencias/informe-figuras/figura-06.png)

*Figura 6. Wazuh, inventario de WIN-SRV22: interfaces, puertos, actualizaciones y paquetes.*


![Figura 7](../evidencias/informe-figuras/figura-07.png)

*Figura 7. Wazuh, paquetes instalados en agente-win (15), con software fuera de línea base.*


![Figura 8](../evidencias/informe-figuras/figura-08.png)

*Figura 8. WIN-SRV22: instalación silenciosa de 7-Zip 19.00 y sincronización forzada de los agentes.*


![Figura 9](../evidencias/informe-figuras/figura-09.png)

*Figura 9. GLPI, software de WIN-SRV22: 7-Zip 19.00 inventariado automáticamente.*


![Figura 10](../evidencias/informe-figuras/figura-10.png)

*Figura 10. Wazuh, Inventory Data: 7-Zip 19.00 detectado por syscollector.*


### 6.3 Vulnerabilidades (CVE) y priorización por riesgo

Wazuh Indexer registra 151 CVE en total; 82 corresponden a WIN-SRV22 (1 crítica, 48 altas, 31 medias y 2 bajas).


![Figura 11](../evidencias/informe-figuras/figura-11.png)

*Figura 11. Vulnerability Detection, agente-win: 82 vulnerabilidades por severidad.*


![Figura 12](../evidencias/informe-figuras/figura-12.png)

*Figura 12. Listado de CVE de agente-win en Wazuh (82 hallazgos).*

La priorización no se hizo solo por CVSS: se multiplicó la puntuación CVSS por un factor derivado de la criticidad del activo (1.25 para UBU-SOC, 1.20 para WIN-SRV22). Se descartó como falso positivo la entrada de firefox 161.0-1 (Snap) por un CPE mal asociado.


| Activo | CVE | Severidad | CVSS | Riesgo | Detalle / estado |
| :--- | :--- | :--- | :--- | :--- | :--- |
| UBU-SOC | CVE-2023-3326 | Critical | 9.8 | 12.25 | Paquete sssd 2.9.4-1.1ubuntu6.8. Accionable. |
| UBU-SOC | CVE-2024-23653 | Critical | 9.8 | 12.25 | Paquete docker.io 29.1.3-0ubuntu3~24.04.2. Accionable. |
| WIN-SRV22 | CVE-2023-38545 | Critical | 9.8 | 11.76 | Windows Server 2022 10.0.20348.587 (curl). Accionable. |
| UBU-SOC | CVE-2024-23652 | Critical | 9.1 | 11.38 | Paquete docker.io. Accionable. |
| WIN-SRV22 | CVE-2022-22017 | High | 9.3 | 11.16 | Windows Server 2022 10.0.20348.587. Accionable. |
| UBU-SOC | CVE-2007-2176 / CVE-2009-2469 | High | 10.0 | 12.50 | Falso positivo de CPE en firefox 161.0-1 (Snap). |


![Figura 13](../evidencias/informe-figuras/figura-13.png)

*Figura 13. Salida del cálculo de riesgo (CVSS × factor de criticidad) sobre los CVE indexados.*

Remediación pendiente: exportar el CSV de CVE de agente-win y desinstalar 7-Zip 19.00 como cierre de la remediación.


## 7. Política de uso aceptable y software autorizado (objetivo 4)

Se redactó la Política de Uso Aceptable y Software Autorizado (Lista Blanca), código POL-TI-004, versión 1.0, vigente desde el 29 de noviembre de 2026 y alineada con NIST CSF 2.0 (GV.PO, ID.AM, PR.PS y DE.CM), CIS Controls v8 (control 2) y la Ley 81 de 2019 de Panamá. Define el propósito y alcance, los principios de uso aceptable, el flujo de aprobación de software (ticket en GLPI, validación de integridad con SHA-256, análisis de vulnerabilidades y registro en la CMDB), la línea base de software autorizado por plataforma, las categorías de software prohibido, los roles y el régimen de excepciones y sanciones. El resumen de su contenido está en el Anexo A.

La política se aplicó sobre los hallazgos del inventario de la sección 6.2:


| Software detectado | Clasificación | Tratamiento |
| :--- | :--- | :--- |
| Brave 158.1.100.59 | No autorizado / prohibido | Navegador fuera de la línea base (la política autoriza Microsoft Edge). Retirar o solicitar excepción por ticket. |
| Bonjour 3.1.0.1 | No autorizado / prohibido | Servicio de descubrimiento no incluido en la línea base. Retirar. |
| Apple Mobile Device Support 18.0.0.33 | No autorizado / prohibido | No forma parte de la línea base del servidor. Retirar. |
| CodeMeter Runtime Kit v8.20 / FTK Imager 8.3.0.27 | Autorizado con excepción temporal | Excepción documentada para la adquisición forense de evidencia (entregable E6); retirar al terminar. |
| 7-Zip 19.00 (x64) | Software vulnerable de prueba | Instalado a propósito para el incidente simulado; se documentan sus hallazgos y luego se desinstala. |

Observación: la versión 1.0 del documento de la política todavía no incluye esta clasificación nominal. Debe añadirse como anexo (sección 12).

La lista de software prohibido que implementa la política en Wazuh se describe en la sección 9.1.


## 8. Postura de seguridad antes y después (objetivo 5)

La medición oficial es Wazuh SCA (CIS Benchmark). Lynis se usa como referencia en Linux, y CIS-CAT Lite como referencia complementaria porque su edición gratuita no cubre Windows Server 2022 ni Ubuntu 24.04. El reto exige una mejora de al menos 15 puntos porcentuales.


### 8.1 Líneas base iniciales (22 de noviembre)

Las primeras mediciones de Wazuh SCA, tomadas el 22 de noviembre, fueron 20 % en UBU-SOC y 56 % en WIN-SRV22.


![Figura 14](../evidencias/informe-figuras/figura-14.png)

*Figura 14. Wazuh SCA, UBU-SOC, 22/11/2026 13:38: 20 % (33 pasados, 128 fallidos, 21 no aplicables).*


![Figura 15](../evidencias/informe-figuras/figura-15.png)

*Figura 15. Wazuh SCA, WIN-SRV22, 22/11/2026 13:57: 56 % (193 pasados, 146 fallidos, 3 no aplicables).*


### 8.2 Mediciones posteriores

En Ubuntu, el SCA dio 30 % el 28 y el 29 de noviembre. Ese mismo día, 42 minutos después y sin aplicar ningún control, dio 53 %: lo único que cambió fue fijar de forma persistente LC_ALL=C.UTF-8 en el servicio del agente. Con el idioma del sistema en español, varios comandos del benchmark devuelven texto traducido y el evaluador los marca como fallidos, de modo que las lecturas de 20 % y 30 % subestiman la postura real. El 30 de noviembre el Panel 3 mostró 56 % para UBU-SOC.


![Figura 16](../evidencias/informe-figuras/figura-16.png)

*Figura 16. Wazuh SCA, UBU-SOC, 28/11: 30 % con el locale en español.*


![Figura 17](../evidencias/informe-figuras/figura-17.png)

*Figura 17. Override de systemd del agente de Wazuh con LC_ALL=C.UTF-8.*


![Figura 18](../evidencias/informe-figuras/figura-18.png)

*Figura 18. Wazuh SCA, UBU-SOC, 29/11 20:29: 53 % (86 pasados, 76 fallidos, 20 no aplicables).*


![Figura 19](../evidencias/informe-figuras/figura-19.png)

*Figura 19. Wazuh SCA, WIN-SRV22, 28/11: 56 %.*


![Figura 20](../evidencias/informe-figuras/figura-20.png)

*Figura 20. Panel 3 del tablero, 30/11: UBU-SOC 53 y agente-win 56.*


![Figura 21](../evidencias/informe-figuras/figura-21.png)

*Figura 21. Panel 3 del tablero, 30/11 20:32: UBU-SOC 56 y agente-win 56.*

Lynis se midió en UBU-SOC con índice 69 y 254 pruebas, con respaldo del reporte del 28/11 y repetición el 30/11.


![Figura 22](../evidencias/informe-figuras/figura-22.png)

*Figura 22. Respaldo del reporte de Lynis del 28/11 (lynis-report-antes-69.dat).*


![Figura 23](../evidencias/informe-figuras/figura-23.png)

*Figura 23. Lynis 30/11: índice de hardening 69 con 254 pruebas.*


### 8.3 Resultado y alcance de la mejora


| Activo / herramienta | Inicial (22/11) | Más reciente (30/11) | Mejora | Observación |
| :--- | :--- | :--- | :--- | :--- |
| UBU-SOC, Wazuh SCA | 20 % | 56 % | +36 pp | Incluye al menos 23 pp por corrección de medición (idioma). Con el mismo locale en español, la mejora comparable es 20 % → 30 % (+10 pp). |
| WIN-SRV22, Wazuh SCA | 56 % | 56 % | 0 pp | Sin variación medible desde el 22/11. [confirmar si existe una medición anterior a 56 %] |
| UBU-SOC, Lynis | [valor inicial] | 69 | [ ] | No se afecta por el idioma. Reportes previos indican 60, pendiente de evidencia. |

Conclusión: la mejora de 15 puntos porcentuales no queda demostrada de forma comparable en ninguno de los dos servidores. Por eso se define un segundo ciclo de medición limpio, con el locale ya persistente, que parte de la medición del 30 de noviembre y exige llegar al menos a 71 % en cada servidor.


### 8.4 Ciclo limpio de mejora (en curso)


| Servidor | Antes (30/11) | Meta (+15 pp) | Después | Checks a mejorar |
| :--- | :--- | :--- | :--- | :--- |
| UBU-SOC, Wazuh SCA | 56 % | 71 % o más | [ ] | Unos 24 a 29 checks fallidos más deben pasar (de 162 aplicables). |
| WIN-SRV22, Wazuh SCA | 56 % | 71 % o más | [ ] | Unos 48 checks más deben pasar (de 339 aplicables). |
| UBU-SOC, Lynis | 69 | 75 o más | [ ] | Referencia complementaria. |

Antes de aplicar los controles se conserva el estado actual mediante instantáneas de VMware (Fase2-Inicio-LineaBase del 28/11 y la que se tome antes de este ciclo).


![Figura 24](../evidencias/informe-figuras/figura-24.png)

*Figura 24. Instantánea Fase2-Inicio-LineaBase de UBU-SOC.*


![Figura 25](../evidencias/informe-figuras/figura-25.png)

*Figura 25. Instantánea Fase2-Inicio-LineaBase de WIN-SRV22.*


### 8.5 Controles priorizados (10)

Controles descritos en la bitácora del primer ciclo. Cada uno debe quedar con evidencia y con el check de SCA que modifica.


| # | Control | Activo | Evidencia / estado |
| :--- | :--- | :--- | :--- |
| 1 | Política de contraseñas con net accounts (historial, vigencia, longitud) | WIN-SRV22 | [confirmar aplicación; en la captura del 22/11 los checks 27000 a 27003 figuran como fallidos] |
| 2 | Umbral y duración de bloqueo de cuenta | WIN-SRV22 | [confirmar aplicación; checks 27006 a 27008] |
| 3 | Deshabilitar cuenta de Invitado y SMBv1 | WIN-SRV22 | [confirmar y capturar] |
| 4 | Windows Firewall y UAC restrictivos | WIN-SRV22 | [confirmar y capturar] |
| 5 | Directivas de auditoría con auditpol | WIN-SRV22 | [confirmar y capturar] |
| 6 | SSH endurecido (99-hardening.conf: sin root, claves débiles fuera) | UBU-SOC | Scripts hardening-ubuntu.sh y hardening-ubuntu-v2.sh; mejora en SCA. |
| 7 | Firewall UFW restrictivo | UBU-SOC | UFW activo (verificado en la sesión del 29/11). |
| 8 | Parámetros de red del kernel (sysctl) y bloqueo de módulos (modprobe) | UBU-SOC | Scripts de hardening; [capturar sysctl -a \| grep] |
| 9 | Permisos estrictos (umask 027) y reglas de auditd | UBU-SOC | El umask 027 ya afectó la creación de paquetes el 30/11; [capturar auditctl -l] |
| 10 | Cambio de la contraseña predeterminada de GLPI y desactivación de cuentas por defecto | GLPI | [confirmar y capturar] |


## 9. Alcance de excelencia


### 9.1 Listas CDB de software y dominios prohibidos

En el manager de Wazuh se crearon dos listas CDB en /var/ossec/etc/lists/ y se declararon en ossec.conf: software-prohibido (xmrig, minerd, nicehash, utorrent, bittorrent, anydesk, teamviewer, netcat-traditional) y dominios-mineria (pool.minexmr.local, stratum.cryptopool.iup, xmr-pool.pacifico-test.local). Antes de este trabajo solo existían las listas por defecto.


![Figura 26](../evidencias/informe-figuras/figura-26.png)

*Figura 26. Estado previo: solo listas por defecto y reglas locales sin relación con el reto.*


![Figura 27](../evidencias/informe-figuras/figura-27.png)

*Figura 27. Listas software-prohibido y dominios-mineria creadas y compiladas (.cdb).*


![Figura 28](../evidencias/informe-figuras/figura-28.png)

*Figura 28. Verificación de las listas compiladas en el manager.*

Se crearon tres reglas personalizadas de nivel 12, mapeadas a MITRE ATT&CK:


| Regla | Condición | Fuente | MITRE ATT&CK |
| :--- | :--- | :--- | :--- |
| 100401 | Paquete instalado (dpkg) que figura en la lista software-prohibido | Linux, dpkg (regla base 2902) | T1072 |
| 100402 | Consulta DNS (Sysmon ID 22) a un dominio de la lista dominios-mineria | Windows, Sysmon | T1496 – Resource Hijacking |
| 100403 | Coincidencia transversal con nombres de software o dominios de minería en logs de procesos y comandos | Logs de ambos equipos | T1496 – Resource Hijacking |


![Figura 29](../evidencias/informe-figuras/figura-29.png)

*Figura 29. local_rules.xml con las reglas 100401, 100402 y 100403.*

Observación y diagnóstico: las pruebas con netcat-traditional (28/11) y con un paquete simulado de utorrent (30/11) generaron alertas de las reglas nativas 2901, 2902 y 2904, pero no la 100401. El análisis de alerts.json mostró que el decodificador dpkg guarda el nombre del paquete en el campo package y no en dpkg_package, que es el que evaluaba la regla. La corrección consiste en cambiar el campo de la lista en la regla 100401, reiniciar el manager y repetir la instalación para capturar la alerta de nivel 12 (sección 12).


![Figura 30](../evidencias/informe-figuras/figura-30.png)

*Figura 30. Instalación de netcat-traditional y alertas nativas de Wazuh (aún sin la alerta 100401).*


![Figura 31](../evidencias/informe-figuras/figura-31.png)

*Figura 31. Alertas del 30/11 20:46 por la instalación del paquete simulado de utorrent (sudo 5402 y sesiones PAM).*


![Figura 32](../evidencias/informe-figuras/figura-32.png)

*Figura 32. Alerta de la regla 100403 (T1496, nivel 12) del 30/11 20:54. [[confirmar que corresponde a la reinstalación de utorrent]]*


### 9.2 Tablero de cumplimiento

En Wazuh Dashboard se creó el tablero “Cumplimiento y Gobierno de Activos - Reto 4”, con tres paneles: alertas de software prohibido y minería (filtro rule.groups: reto4), vulnerabilidades por severidad y puntaje de postura SCA por servidor.


![Figura 33](../evidencias/informe-figuras/figura-33.png)

*Figura 33. Tablero de cumplimiento en construcción (Panel 3 aún sin datos).*


![Figura 34](../evidencias/informe-figuras/figura-34.png)

*Figura 34. Tablero de cumplimiento con los paneles 1, 2 y 3.*

Tras restablecer VMnet2, limpiar el estado SCA del agente 001 y persistir el locale, el Panel 3 muestra ya a ambos servidores activos (sección 8.2).


### 9.3 Inventario de dispositivos móviles simulados

En GLPI (Activos > Teléfonos) se registraron tres dispositivos BYOD simulados: MOV-ADM-01 (Samsung Galaxy A54), MOV-DOC-02 (Apple iPhone 13) y MOV-BYOD-003 (Lenovo Tab P12, Android 14).


![Figura 35](../evidencias/informe-figuras/figura-35.png)

*Figura 35. GLPI, teléfonos: primeros dos dispositivos móviles simulados.*


![Figura 36](../evidencias/informe-figuras/figura-36.png)

*Figura 36. GLPI, teléfonos: inventario ampliado a tres dispositivos.*


## 10. Incidente simulado y métricas

Se simuló criptominería (MITRE ATT&CK T1496) con software antiguo instalado y scripts propios. Todas las pruebas se ejecutaron solo contra el laboratorio, usando dominios ficticios registrados en la lista dominios-mineria.


### 10.1 Escenario en UBU-SOC

El script /tmp/sim_miner_xmrig.sh registró en syslog (etiqueta reto4-sim) una línea que simulaba un proceso xmrig conectando a un pool de minería, resolvió los dominios ficticios con getent y generó 15 segundos de carga de CPU. La regla 100403 (nivel 12) disparó la alerta de forma automática. Después se eliminó el script.


![Figura 37](../evidencias/informe-figuras/figura-37.png)

*Figura 37. Script simulador y marcas de tiempo T0 y T_REM.*


![Figura 38](../evidencias/informe-figuras/figura-38.png)

*Figura 38. Alerta de la regla 100403 en alerts.json.*


![Figura 39](../evidencias/informe-figuras/figura-39.png)

*Figura 39. Alerta 100403 (T1496, Impact) en Threat Hunting del dashboard.*


### 10.2 Escenario en WIN-SRV22

Con Sysmon64 instalado (configuración SwiftOnSecurity), se ejecutó un script de carga de CPU de 2 hilos durante 25 segundos y se resolvieron los tres dominios ficticios. Cada consulta DNS generó un evento Sysmon ID 22 y la regla 100402 disparó tres alertas de nivel 12. La contención consistió en un sinkhole DNS local (0.0.0.0 en el archivo hosts para los tres dominios), vaciado de la caché DNS y eliminación del directorio temporal C:\Temp\SimReto4.


![Figura 40](../evidencias/informe-figuras/figura-40.png)

*Figura 40. Sysmon64 en ejecución y eventos de creación de proceso (ID 1).*


![Figura 41](../evidencias/informe-figuras/figura-41.png)

*Figura 41. Tres alertas de la regla 100402 por los tres dominios de minería.*


![Figura 42](../evidencias/informe-figuras/figura-42.png)

*Figura 42. Alertas 100402 (T1496, Impact) en Wazuh Dashboard.*


![Figura 43](../evidencias/informe-figuras/figura-43.png)

*Figura 43. Fin de la carga simulada en WIN-SRV22.*


![Figura 44](../evidencias/informe-figuras/figura-44.png)

*Figura 44. Contención y erradicación completadas (T3).*


### 10.3 Métricas

Se usan las mismas definiciones en ambos escenarios: MTTD = momento de la detección menos el momento de inicio; MTTR = momento de la contención o erradicación menos el momento de la detección. Aquí MTTR mide el tiempo hasta contener y erradicar el artefacto; no hubo servicio interrumpido que restaurar.


| Escenario | Inicio (T0) | Detección (T_DET) | Contención (T_CONT) | MTTD | MTTR |
| :--- | :--- | :--- | :--- | :--- | :--- |
| UBU-SOC | 2026-11-29 20:33:12.219 UTC (inicio del script) | 20:33:13.835 UTC (regla 100403) | 20:34:00.837 UTC (script eliminado) | 1.616 s | 47.002 s |
| WIN-SRV22 | Consultas DNS de Sysmon (ID 22) | 2026-11-30 01:02:03.099 UTC (primera alerta 100402) | 2026-11-30 01:05:01 UTC (T3) | 3.30 s (promedio de 3.72 s y 2.88 s) | 177.9 s |

Nota: en Ubuntu, el tiempo hasta la contención incluye los 15 segundos de carga controlada. En Windows, el MTTD promedio se calculó con las alertas 2 y 3, cuyas consultas DNS tienen marca de tiempo registrada (3.72 s y 2.88 s).


## 11. Núcleo operativo: FortiGate y recepción de eventos

El tráfico de la LAN sale por el FortiGate: la ruta por defecto de UBU-SOC apunta a 10.10.10.1 y desde el equipo se alcanza Internet (8.8.8.8). El FortiGate tiene port1 (WAN, DHCP) y port2 (LAN, 10.10.10.1/24) y una política de salida a Internet con NAT.


![Figura 45](../evidencias/informe-figuras/figura-45.png)

*Figura 45. UBU-SOC: ruta por defecto vía 10.10.10.1 y salida a Internet.*


![Figura 46](../evidencias/informe-figuras/figura-46.png)

*Figura 46. FortiGate: interfaces port1 (WAN) y port2 (LAN).*


![Figura 47](../evidencias/informe-figuras/figura-47.png)

*Figura 47. FortiGate: tabla de rutas.*


![Figura 48](../evidencias/informe-figuras/figura-48.png)

*Figura 48. FortiGate: política de salida a Internet.*

El FortiGate envía sus logs por Syslog (UDP 514, facilidad local7) al manager de Wazuh. Se confirmó la llegada de los paquetes con tcpdump y la presencia de los eventos del firewall en los logs de Wazuh.


![Figura 49](../evidencias/informe-figuras/figura-49.png)

*Figura 49. FortiGate: configuración de syslogd hacia 10.10.10.20:514/udp.*


![Figura 50](../evidencias/informe-figuras/figura-50.png)

*Figura 50. UBU-SOC: paquetes Syslog recibidos en el puerto 514.*


![Figura 51](../evidencias/informe-figuras/figura-51.png)

*Figura 51. Eventos del FortiGate registrados en los logs de Wazuh.*


![Figura 52](../evidencias/informe-figuras/figura-52.png)

*Figura 52. WIN-SRV22: conectividad TCP hacia Wazuh (1514) y GLPI (8088).*


## 12. Limitaciones y pendientes

Postura (prioridad alta): ejecutar el ciclo limpio de la sección 8.4 hasta que cada servidor llegue al menos a 71 % en Wazuh SCA (UBU-SOC con unos 24 a 29 checks más, WIN-SRV22 con unos 48), con evidencia por cada control.

Regla 100401: cambiar el campo de la lista a package en local_rules.xml, reiniciar el manager, reinstalar el paquete simulado, capturar la alerta de nivel 12 y revertir (dpkg -r utorrent y borrar los temporales).

Controles de Windows: confirmar cuáles se aplicaron realmente y capturar la evidencia (sección 8.5).

Política POL-TI-004: pasar a la versión 1.1 con tres ajustes de consistencia: (1) quitar las referencias a Suricata y al WAF, que ya no forman parte del entorno; (2) alinear la lista de software prohibido con la lista CDB (la política nombra cgminer, ethminer, RustDesk, qBittorrent, Nmap y otros que la CDB no contiene) y precisar que las reglas son 100401, 100402 y 100403, y que no existe una regla para Sysmon ID 1; (3) añadir la clasificación nominal de la sección 7 y corregir que la contención hoy es guiada, no automática.

Reproducibilidad: crear un Dockerfile por servicio con versión fija (la imagen de GLPI usa la etiqueta latest) y confirmar .env.example y la ausencia de credenciales en el repositorio.

Vulnerabilidades: conservar los CSV de CVE (82 en WIN-SRV22 y 51 en UBU-SOC según la bitácora) y capturar la desinstalación de 7-Zip 19.00.

Evidencia: recapturar la lista de contenedores ya sin servicios de otros retos, y capturar el resultado de CIS-CAT Lite si se ejecutó (hay un registro del asesor en la papelera del equipo) o documentar la limitación de cobertura.

Benchmark: en Wazuh 4.8 el benchmark de Ubuntu 24.04 se ejecuta con la política adaptada cis_ubuntu22-04; debe declararse como limitación en la defensa.


## 13. Bitácora de ejecución


| Fecha | Actividad | Evidencia |
| :--- | :--- | :--- |
| 28/11/2026 | Auditoría de cumplimiento (solo lectura) y toma de instantáneas Fase2-Inicio-LineaBase (UBU-SOC 19:40; WIN-SRV22 19:42). | Figuras de las secciones 4, 6 y 8 |
| 28/11/2026 | Creación de listas CDB y reglas 100401–100403; prueba de instalación de netcat-traditional. | Sección 9.1 |
| 28/11/2026 | Normalización de ordenadores en GLPI y registro de dos móviles BYOD. | Secciones 4 y 9.3 |
| 29/11/2026 | Simulación de criptominería en UBU-SOC y medición de MTTD y MTTR. | Sección 10.1 |
| 29/11/2026 | Instalación de 7-Zip 19.00, verificación en GLPI y Wazuh, y detección de 82 CVE en WIN-SRV22. | Sección 6 |
| 29/11/2026 | Creación del tablero de cumplimiento; tercer móvil en GLPI. | Secciones 9.2 y 9.3 |
| 29/11/2026 | Instalación de Sysmon64, simulación de criptominería en WIN-SRV22 y contención. | Sección 10.2 |
| 29/11/2026 | Corrección del locale del agente de Wazuh en UBU-SOC y nueva lectura de SCA (53 %). | Sección 8.2 |
| 30/11/2026 | Panel 3 con ambos servidores; retiro de servicios de otros retos; respaldo de Lynis (69). | Secciones 3, 8.2 y 9.2 |
| 30/11/2026 | Instalación del paquete simulado de utorrent y diagnóstico de la regla 100401 (campo package). | Sección 9.1 |
| 30/11/2026 | Recopilación de las líneas base iniciales del 22/11 y publicación de POL-TI-004. | Secciones 7 y 8.1 |


![Figura 53](../evidencias/informe-figuras/figura-53.png)

*Figura 53. Bitácora del repositorio en GitHub: entrada 05 con los aportes de los tres integrantes.*


## Anexo A. Política POL-TI-004: resumen

El texto íntegro se entrega como documento independiente (E4-POL). Su estructura es la siguiente:


| Sección | Contenido |
| :--- | :--- |
| 1. Control del documento | Código POL-TI-004, versión 1.0, vigencia 29/11/2026, marcos de referencia, autores del equipo Lightning Wolves y clasificación de uso interno. |
| 2. Propósito y alcance | Uso aceptable de recursos y definición de la lista blanca; aplica a servidores, estaciones, móviles institucionales y BYOD registrados en GLPI, contenedores y todos los usuarios. |
| 3. Uso aceptable | Exclusividad operativa y académica (se prohíbe la minería de criptomonedas), integridad del software, gestión de identidades y monitoreo bajo la Ley 81 de 2019. |
| 4. Software autorizado | Flujo de aprobación: ticket en GLPI, validación SHA-256, análisis de vulnerabilidades y registro en la CMDB. Línea base por plataforma (FortiOS, Wazuh, GLPI, MariaDB, Windows Server 2022, Ubuntu 24.04, Edge, móviles). |
| 5. Software prohibido | Criptomineros, acceso remoto no autorizado, P2P, herramientas ofensivas (solo en el nodo de pruebas) y software sin soporte. Control con listas CDB de Wazuh. |
| 6. Roles y cumplimiento | Comité de seguridad, analista SOC, administrador de infraestructura, gestor de activos; conciliación semanal, revisión semestral, excepciones por ticket y sanciones. |


## Anexo B. Incidencia de conectividad en VMnet2 (29/11/2026)

Durante la configuración del Panel 3, UBU-SOC perdió conectividad con el segmento VMnet2: el ping al gateway y a WIN-SRV22 fallaba y el agente 001 pasó a estado desconectado. Se reconectó el adaptador a VMnet2 en VMware, se reactivó la interfaz ens33 y se verificó de nuevo la comunicación en los puertos 1514 y 8088. Tras esto ambos agentes volvieron a estar activos.


![Figura 54](../evidencias/informe-figuras/figura-54.png)

*Figura 54. Pérdida de conectividad entre UBU-SOC y WIN-SRV22.*


![Figura 55](../evidencias/informe-figuras/figura-55.png)

*Figura 55. Reactivación de la interfaz ens33 en UBU-SOC.*


![Figura 56](../evidencias/informe-figuras/figura-56.png)

*Figura 56. Configuración de VMnet2 en VMware (solo host, 10.10.10.0/24).*


![Figura 57](../evidencias/informe-figuras/figura-57.png)

*Figura 57. Conectividad hacia el gateway recuperada.*


![Figura 58](../evidencias/informe-figuras/figura-58.png)

*Figura 58. Wazuh Manager, 30/11: agentes 001 y 002 activos.*
