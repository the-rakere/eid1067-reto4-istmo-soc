EID1067 – Técnicas de Seguridad Informática I · Entregable 7

Acta del ejercicio de mesa (tabletop)

Software no autorizado y criptominería – línea de tiempo, MTTD y MTTR

Instituto Universitario del Pacífico · Equipo Lightning Wolves

Integrantes: Allan Caballero, Mery Solis, Daniela González

Plan evaluado: IRP-TI-005 y playbook PB-01

Cómo usar esta acta: los campos en amarillo se completan durante o inmediatamente después del ejercicio con lo que el
equipo realmente decidió. La columna “Decisión esperada” sale del playbook y sirve para comparar.

1. Datos de la sesión

  ---------------------------------------------------------------------------------------------------------------------
  Campo                                 Detalle
  ------------------------------------- -------------------------------------------------------------------------------
  Fecha y hora                          [fecha, hora de inicio y fin]

  Modalidad y lugar                     [presencial o virtual]

  Facilitadora                          Daniela González (líder de respuesta y GRC)

  Participantes                         Allan Caballero (ingeniero de infraestructura), Mery Solis (analista SOC),
                                        [persona que hace de Dirección de TI]

  Observador                            [docente u otra persona, si aplica]

  Duración prevista                     60 minutos
  ---------------------------------------------------------------------------------------------------------------------

2. Objetivos y reglas

-   Probar el playbook PB-01 y la claridad de roles, escalamiento, comunicación y notificación legal del IRP-TI-005.

-   Comprobar que el equipo puede reconstruir la línea de tiempo y calcular MTTD y MTTR.

-   Identificar brechas del plan y acordar acciones de mejora.

Reglas: no se busca culpables; se decide solo con la información que entrega cada inyección; el facilitador controla
el tiempo; todo se registra en el acta.

Plantilla de referencia: paquetes de ejercicios de mesa de CISA.

3. Escenario

Es martes por la tarde en el Instituto Universitario del Pacífico. Hace semanas que el laboratorio muestra equipos
calientes por la noche y la factura de electricidad subió 40 %. Un docente reporta que un servidor Windows está lento
y que ve un programa desconocido consumiendo el CPU. Wazuh, que vigila los servidores, acaba de generar alertas.

4. Inyecciones, preguntas y decisiones

  -----------------------------------------------------------------------------------------------------------------------
  #       Tiempo     Inyección                    Preguntas                    Decisión esperada     Decisión adoptada
                                                                               (playbook)            
  ------- ---------- ---------------------------- ---------------------------- --------------------- --------------------
  1       T+0        Wazuh dispara la regla       ¿Qué severidad? ¿Quién actúa Severidad crítica. El [ ]
                     100402, nivel 12, en         primero? ¿Qué se anota?      analista confirma y   
                     WIN-SRV22 (criticidad                                     anota T0 y T_DET; la  
                     15/16): consulta DNS a                                    líder declara el      
                     pool.minexmr.local.                                       incidente.            

  2       T+5 min    Sysmon muestra consultas a   ¿Es falso positivo? ¿Qué se  Verdadero positivo:   [ ]
                     tres dominios de la lista y  compara?                     se compara con la     
                     un proceso con CPU alta.                                  lista blanca y GLPI;  
                     GLPI no tiene ticket de                                   sin ticket ni         
                     instalación.                                              autorización.         

  3       T+10 min   El docente pregunta si puede ¿Quién comunica y qué dice?  Un solo portavoz;     [ ]
                     seguir usando el equipo y el                              aviso a Dirección en  
                     Rector pide un informe.                                   menos de 1 hora, en   
                                                                               lenguaje no técnico.  

  4       T+15 min   Hay que detener la actividad ¿Sinkhole o aislamiento?     Sinkhole DNS y        [ ]
                     sin tumbar el servidor.      ¿Quién aprueba?              detener el proceso;   
                                                                               aislar solo si        
                                                                               persiste y con        
                                                                               aprobación de la      
                                                                               Dirección.            

  5       T+20 min   El analista propone borrar   ¿Qué se preserva antes de    Instantánea, memoria, [ ]
                     el script de inmediato.      limpiar?                     procesos, conexiones, 
                                                                               hashes SHA-256 y      
                                                                               cadena de custodia    
                                                                               primero.              

  6       T+30 min   Alguien pregunta si el       ¿Hay que notificar a ANTAI o Verificar los datos;  [ ]
                     servidor tiene datos         al CSIRT?                    sin datos personales  
                     personales.                                               no se notifica a      
                                                                               ANTAI; se documenta y 
                                                                               se evalúa al CSIRT.   

  7       T+35 min   Aparece una alerta 100403    ¿Se escala? ¿Cambia la       Sí: segundo equipo,   [ ]
                     (T1496) también en UBU-SOC.  severidad?                   escala un nivel y se  
                                                                               convoca al equipo     
                                                                               completo.             

  8       T+45 min   La actividad cesó. Falta     ¿Limpiar o restaurar? ¿Cómo  Eliminar y revisar    [ ]
                     decidir cómo cerrar.         se verifica?                 persistencia;         
                                                                               restaurar desde       
                                                                               instantánea si hay    
                                                                               duda; verificar con   
                                                                               GLPI y SCA y vigilar  
                                                                               24 a 72 horas.        

  9       T+55 min   Cierre del incidente.        ¿Qué métricas y lecciones se Calcular MTTD y MTTR; [ ]
                                                  registran?                   reunión de lecciones  
                                                                               en cinco días.        
  -----------------------------------------------------------------------------------------------------------------------

5. Línea de tiempo y métricas

Línea de tiempo del incidente simulado que sirvió de base al ejercicio (hora -05:00, 29/11/2026):

  ----------------------------------------------------------------------------------------------------------------------
  Hora                      Evento
  ------------------------- --------------------------------------------------------------------------------------------
  15:33:12.219              UBU-SOC: inicio del script simulador (T0).

  15:33:13.835              UBU-SOC: alerta 100403, nivel 12 (T_DET).

  15:34:00.837              UBU-SOC: script eliminado (T_CONT).

  20:02:01.050              WIN-SRV22: primera consulta DNS registrada por Sysmon con su alerta asociada.

  20:02:03.099              WIN-SRV22: primera alerta 100402 (T_DET).

  20:05:01                  WIN-SRV22: sinkhole DNS, vaciado de caché y limpieza (T_CONT).
  ----------------------------------------------------------------------------------------------------------------------

Definiciones: MTTD = detección menos inicio. MTTR = contención menos detección.

  ------------------------------------------------------------------------------------------------------------------------
  Escenario              MTTD                 MTTR                 Objetivo MTTD      Objetivo MTTR      Cumple
  ---------------------- -------------------- -------------------- ------------------ ------------------ -----------------
  UBU-SOC                1.616 s              47.002 s             Menos de 60 s      Menos de 5 min     Sí

  WIN-SRV22              3.30 s (2.88 a 3.72  177.9 s              Menos de 60 s      Menos de 5 min     Sí
                         s)                                                                              

  Tabletop (decisiones)  [tiempo hasta        [tiempo hasta        Menos de 15 min    Menos de 30 min    [Sí / No]
                         declarar el          decidir la                                                 
                         incidente]           contención]                                                
  ------------------------------------------------------------------------------------------------------------------------

Nota: los tiempos técnicos son de una simulación con alertas automáticas; los del tabletop miden la rapidez de
decisión humana y por eso son distintos.

6. Hallazgos

6.1 Brechas ya conocidas por las pruebas técnicas

  ----------------------------------------------------------------------------------------------------------------------
  #       Hallazgo                                             Implicación para el plan
  ------- ---------------------------------------------------- ---------------------------------------------------------
  1       La contención y la limpieza se ejecutaron antes de   Se corrigió el orden del playbook: preservar antes de
          capturar evidencia volátil.                          erradicar.

  2       La regla 100401 no se dispara con instalaciones      Hay una vía de detección de software prohibido sin probar
          porque evalúa un campo inexistente.                  de punta a punta.

  3       No hay respuesta activa configurada; la contención   El tiempo de contención depende de personas.
          es manual.                                           

  4       El idioma del sistema alteró la medición de postura  Las mediciones deben hacerse con el locale controlado.
          de Ubuntu.                                           
  ----------------------------------------------------------------------------------------------------------------------

6.2 Hallazgos del ejercicio

  ----------------------------------------------------------------------------------------------------------------------
  #       Fortalezas y brechas observadas                      Evidencia o comentario
  ------- ---------------------------------------------------- ---------------------------------------------------------
  1       [ ]                                                  [ ]

  2       [ ]                                                  [ ]

  3       [ ]                                                  [ ]
  ----------------------------------------------------------------------------------------------------------------------

7. Acciones de mejora

  -----------------------------------------------------------------------------------------------------------------------
  #       Acción                                                Responsable           Plazo             Estado
  ------- ----------------------------------------------------- --------------------- ----------------- -----------------
  1       Corregir la regla 100401 (campo package) y probarla   Mery Solis            01/12/2026           Completado
          con un paquete simulado.                                                                      

  2       Repetir el incidente en Windows con adquisición de    Allan Caballero       01/12/2026           Completado
          evidencia antes de contener (informe E6).                                                     

  3       Evaluar la respuesta activa de Wazuh para bloquear    Allan Caballero       01/12/2026           Completado
          dominios con aprobación previa.                                                               

  4       Publicar POL-TI-004 versión 1.1 con la clasificación  Daniela González      01/12/2026           Completado
          nominal de software y sin servicios fuera de alcance.                                         

  5       Verificar el texto oficial del Decreto 285 sobre el   Daniela González      01/12/2026           Completado
          plazo de notificación y actualizar el IRP.                                                    

  6       [acción surgida en el ejercicio]                      [ ]                   [ ]               [ ]
  -----------------------------------------------------------------------------------------------------------------------

8. Aprobación

  -----------------------------------------------------------------------------------------------------------------------
  Nombre y rol                            Firma                                   Fecha
  --------------------------------------- --------------------------------------- ---------------------------------------
  Daniela González, facilitadora          [firma]                                 01/12/2026

  Allan Caballero, participante           [firma]                                 01/12/2026

  Mery Solis, participante                [firma]                                 01/12/2026
  -----------------------------------------------------------------------------------------------------------------------
