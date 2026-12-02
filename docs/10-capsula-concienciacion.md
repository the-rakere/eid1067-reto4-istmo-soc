EID1067 – Técnicas de Seguridad Informática I · Entregables 9 y 10

Guiones: cápsula de concienciación y video de evidencias

Reto 4 – Instituto Universitario del Pacífico

Equipo Lightning Wolves

Integrantes: Allan Caballero, Mery Solis, Daniela González

1 de diciembre de 2026 (v3.0)

Entregable 9. Cápsula de concienciación (5 minutos)

Público: docentes y personal administrativo del instituto. Tema: software no autorizado, criptominería y dispositivos
personales. Locución: Daniela González. Formato: presentación con 7 diapositivas, voz en off y subtítulos. Duración
objetivo: 5 minutos (unas 650 palabras a ritmo tranquilo).

  ----------------------------------------------------------------------------------------------------------------------
  Tiempo        Locución                                                      En pantalla
  ------------- ------------------------------------------------------------- ------------------------------------------
  0:00 a 0:30   ¿Alguna vez su computadora se puso lenta o muy caliente sin   Título y una imagen de un equipo con
                que usted hiciera nada especial? A veces la causa no es el    ventilador acelerado.
                equipo: es un programa que alguien instaló sin que nadie lo   
                supiera. En los próximos cinco minutos verá cómo reconocerlo  
                y qué hacer.                                                  

  0:30 a 1:15   Software no autorizado es cualquier programa que se instala   Tres íconos: descargas, acceso remoto y
                sin la aprobación de Tecnología. Por ejemplo, programas para  minería.
                descargar archivos entre usuarios, herramientas de acceso     
                remoto que nadie revisó, o programas que usan su computadora  
                para minar criptomonedas. Parecen inofensivos, pero pueden    
                robar información, abrir puertas a atacantes o gastar la      
                energía del instituto.                                        

  1:15 a 2:15   Esto le pasó a un instituto como el nuestro. La factura de    Dato: 40 % más de electricidad. Captura de
                electricidad del laboratorio subió 40 %, los equipos se       la alerta de Wazuh.
                calentaban de noche y un docente encontró un programa usando  
                todo el procesador. Nadie sabía cuántos equipos había ni qué  
                tenían instalado. Hoy el instituto tiene un inventario y      
                alarmas: en nuestra prueba, el sistema detectó un programa de 
                minería en menos de cuatro segundos.                          

  2:15 a 3:15   Usted puede ayudar. Sospeche si su equipo está lento sin      Lista de cuatro señales con íconos.
                motivo, si el ventilador suena fuerte con el equipo en        
                reposo, si aparecen programas o ventanas que no reconoce, o   
                si el equipo está caliente aunque casi no lo use. Ninguna     
                señal sola prueba un problema, pero todas merecen un aviso.   

  3:15 a 4:15   Qué hacer: si necesita un programa, pida autorización con un  Dos columnas: Sí hago / No hago.
                ticket en GLPI; use solo los programas de la lista            
                autorizada; y si ve algo raro, avise de inmediato. Qué no     
                hacer: no instale programas por su cuenta, no comparta        
                contraseñas, no desactive el antivirus ni los programas de    
                monitoreo y no borre archivos por su cuenta: eso puede        
                destruir pruebas.                                             

  4:15 a 4:45   Si usa su propio teléfono o tableta para trabajar, regístrelo Ícono de teléfono con candado.
                en el inventario, mantenga el sistema actualizado y active el 
                cifrado y el bloqueo de pantalla. Un teléfono sin control     
                también es una puerta de entrada.                             

  4:45 a 5:00   Recuerde: ante la duda, pregunte antes de instalar. Cuidar la Cierre con el enlace al portal de tickets
                seguridad del instituto es tarea de todos. Gracias.           de GLPI.
  ----------------------------------------------------------------------------------------------------------------------

Quiz de tres preguntas (al final de la cápsula o en un formulario)

1.  Su equipo está caliente y lento sin que usted haga nada. ¿Qué hace? Respuesta: avisar por ticket en GLPI y no
    borrar nada.

2.  Necesita un programa que no está en la lista. ¿Qué hace? Respuesta: pedir autorización con un ticket antes de
    instalarlo.

3.  Un compañero le pide su contraseña para terminar un trabajo. ¿Qué hace? Respuesta: no la comparte; las
    credenciales son personales.

Indicadores para medir el resultado

  ----------------------------------------------------------------------------------------------------------------------
  Indicador                                     Cómo se mide                      Meta
  --------------------------------------------- --------------------------------- --------------------------------------
  Participación                                 Personas que ven la cápsula entre [meta, por ejemplo 80 %]
                                                las convocadas                    

  Comprensión                                   Porcentaje de aciertos en el quiz [meta, por ejemplo 80 % o más]

  Reportes                                      Tickets de software o equipos     Aumento de reportes en el primer mes
                                                anómalos antes y después          

  Software no autorizado                        Programas fuera de lista          Disminución sostenida
                                                detectados por semana en Wazuh    
  ----------------------------------------------------------------------------------------------------------------------

Entregable 10. Video de evidencias (5 a 8 minutos)

Sirve de respaldo si la demostración en vivo falla; aun así, el equipo debe llevar su infraestructura a la
sustentación. Duración objetivo: 7 minutos y 15 segundos. Los tres integrantes hablan, y cada uno explica lo que
muestra. Se graba la pantalla con audio claro y subtítulos.

  ----------------------------------------------------------------------------------------------------------------------
  Tiempo        Quién habla        Qué se muestra                        Mensaje clave
  ------------- ------------------ ------------------------------------- -----------------------------------------------
  0:00 a 0:30   Daniela            Portada y pregunta esencial.          El reto: gobernar la seguridad de una
                                                                         organización que no conoce sus propios activos.

  0:30 a 1:15   Allan              Diagrama de red y contenedores en     FortiGate, VMnet2, UBU-SOC con GLPI y Wazuh, y
                                   ejecución (solo los del Reto 4).      WIN-SRV22 con agentes.

  1:15 a 2:15   Allan              GLPI: ordenadores con estado y        Inventario central con 2 servidores y 3 móviles
                                   ubicación, software de WIN-SRV22 y    BYOD simulados.
                                   teléfonos.                            

  2:15 a 3:15   Mery               Wazuh: paquetes del agente Windows,   Software fuera de línea base y priorización por
                                   82 vulnerabilidades y tabla de        CVSS × criticidad.
                                   riesgo.                               

  3:15 a 3:45   Daniela            POL-TI-004: lista blanca y software   La política convierte los hallazgos en reglas
                                   prohibido.                            claras.

  3:45 a 5:15   Mery y Allan       Listas CDB, reglas 100401 a 100403;   Detección en segundos; MTTD y MTTR medidos con
                                   ejecución del script y alerta en el   la misma definición.
                                   dashboard; contención.                

  5:15 a 5:45   Mery               Tablero “Cumplimiento y Gobierno de   Alertas, vulnerabilidades y postura SCA por
                                   Activos – Reto 4”.                    servidor en un solo lugar.

  5:45 a 6:45   Allan              Tabla de postura antes y después;     Resultado honesto: qué mejoró, qué se debió a
                                   capturas del 22/11 y mediciones       medición y qué falta. 71 % en UBU-SOC (+51 pp desde 20 % inicial / +18 pp limpios) y 71 % en WIN-SRV22 (+40 pp desde 31 % inicial)
                                   actuales.                             

  6:45 a 7:15   Daniela            Lecciones aprendidas y próximos       Medir bien, probar cada regla, preservar
                                   pasos.                                evidencia.
  ----------------------------------------------------------------------------------------------------------------------

Lista de verificación de grabación

-   Las ventanas muestran fecha y hora visibles para dar credibilidad a las pruebas.

-   No se muestran contraseñas, claves ni tokens (revisar el archivo .env y los campos de inicio de sesión).

-   La demostración se hace solo contra el laboratorio propio.

-   Antes de grabar: contenedores arriba, agentes activos, Sysmon corriendo, sinkhole del archivo hosts retirado para
    repetir la prueba y script listo.

-   Duración final entre 5 y 8 minutos, con subtítulos y audio sin ruido.

-   El archivo se sube a la carpeta del equipo y se deja el enlace en el repositorio de GitHub.
