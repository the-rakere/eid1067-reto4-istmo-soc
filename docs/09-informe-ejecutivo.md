Informe ejecutivo – Reto 4: “¿Quién instaló eso?”

Para: Rector y Consejo del Instituto Universitario del Pacífico · De: equipo Lightning Wolves (Allan Caballero, Mery
Solis, Daniela González) · 1 de diciembre de 2026 (v3.0)

1. Situación

El instituto tiene tres sedes y no sabía con certeza cuántos equipos tiene ni qué software corre en ellos. La factura
de electricidad del laboratorio subió 40 %, los equipos se calientan de noche y un docente encontró un programa
desconocido usando el 100 % del procesador. Sin inventario, no es posible proteger lo que no se conoce.

2. Qué hicimos

Construimos un inventario único de equipos y software (GLPI), activamos la detección de software no autorizado y de
vulnerabilidades (Wazuh), clasificamos cada activo según su importancia para el negocio, redactamos la política de uso
aceptable y software autorizado (POL-TI-004) y simulamos un caso de criptominería para comprobar que el instituto lo
detecta y lo contiene a tiempo.

3. Resultados principales

  ----------------------------------------------------------------------------------------------------------------------
  Indicador                                     Resultado
  --------------------------------------------- ------------------------------------------------------------------------
  Activos inventariados                         2 servidores (Linux y Windows) y 3 dispositivos móviles personales
                                                simulados, todos en el inventario central.

  Vulnerabilidades encontradas                  151 en total; 82 en el servidor Windows (1 crítica y 48 altas). Se
                                                priorizan por riesgo, no solo por puntaje técnico.

  Software no autorizado                        3 programas prohibidos detectados (Brave, Bonjour y Apple Mobile Device
                                                Support), 1 con excepción temporal para investigación forense y 1
                                                versión antigua de prueba.

  Detección de minería simulada                 Alerta automática en 1.6 segundos (Linux) y 3.3 segundos (Windows).

  Contención                                    47 segundos (Linux) y 178 segundos (Windows) desde la alerta, con
                                                acciones manuales guiadas.

  Postura de seguridad (Wazuh SCA)              Linux: de 20 % a 56 %. Windows: 56 % [resultado tras el segundo ciclo].
                                                Parte de la mejora en Linux corresponde a una corrección de medición.
  ----------------------------------------------------------------------------------------------------------------------

4. Riesgos principales

1) Sin control del software instalado, cualquier equipo puede usarse para minería o fuga de información. 2) Los
servidores tienen vulnerabilidades críticas pendientes de parche. 3) Los dispositivos personales no tienen una
política de uso formal. 4) La respuesta a incidentes todavía depende de acciones manuales.

5. Decisiones que solicitamos

-   Aprobar la política POL-TI-004 y su lista de software autorizado y prohibido.

-   Autorizar el retiro del software no autorizado y la gestión de excepciones mediante tickets en GLPI.

-   Aprobar plazos de parcheo: críticas en 7 días, altas en 30 y medias en 90.

-   Adoptar el inventario de GLPI como fuente única de activos de las tres sedes.

-   Autorizar el estudio de respuesta automática ante alertas de nivel crítico.

6. Próximos pasos

Completar el segundo ciclo de mejora de postura con meta de 71 % o más en ambos servidores, corregir la regla de
detección de paquetes prohibidos, realizar el ejercicio de mesa con la Dirección y extender el inventario a las tres
sedes. Los planes detallados están en el informe técnico, el plan de respuesta a incidentes y el informe forense.


---

Lecciones aprendidas – Reto 4

Equipo Lightning Wolves · 1 de diciembre de 2026 (v3.0)

  ----------------------------------------------------------------------------------------------------------------------
  Lección                      Qué pasó                                       Qué cambiamos
  ---------------------------- ---------------------------------------------- ------------------------------------------
  Medir bien antes de mejorar  El SCA de Ubuntu dio 30 % y, 42 minutos        Fijamos LC_ALL=C.UTF-8 de forma
                               después, 53 % sin tocar ningún control: el     persistente y repetimos las mediciones; la
                               idioma del sistema alteraba los comandos del   línea base se guarda con captura y fecha.
                               benchmark.                                     

  Guardar la línea base        Al revisar la mejora, la comparación válida    Conservamos las capturas del 22/11 y
  original                     resultó menor que la aparente.                 planeamos un segundo ciclo limpio con meta
                                                                              de 71 %.

  Probar cada regla de punta a La regla 100401 existía, pero nunca se disparó Encontramos que el decodificador usa el
  punta                        con una instalación real.                      campo package; corregimos la regla y la
                                                                              probamos con un paquete simulado.

  Preservar antes de erradicar En el primer incidente se limpió sin capturar  El playbook ahora exige instantánea,
                               memoria.                                       evidencia volátil, hashes y custodia antes
                                                                              de contener a fondo.

  Las instantáneas salvan      Se tomaron instantáneas antes de cambiar       Se vuelve norma tomar una instantánea
  tiempo                       configuración y se usaron como punto de        antes de cada fase.
                               retorno.                                       

  Inventario primero           El inventario reveló software fuera de la      La política clasifica el software por
                               línea base (Brave, Bonjour, Apple Mobile       nombre y las listas CDB lo vigilan.
                               Device Support).                               

  Priorizar por riesgo, no por Un hallazgo de alto CVSS en Firefox resultó    Usamos CVSS por criticidad del activo y
  CVSS                         ser falso positivo de CPE.                     revisamos cada hallazgo antes de actuar.

  Consistencia entre           La política mencionaba servicios que ya no     Preparamos la versión 1.1 alineada con las
  documentos                   estaban y una lista distinta a la de Wazuh.    reglas y con el entorno real.

  Cuidar la red del            Una desconexión de VMnet2 dejó sin conexión al Documentamos el diagnóstico y verificamos
  laboratorio                  agente de Windows.                             puertos 1514 y 8088 tras cada cambio de
                                                                              red.

  Reproducibilidad             Servicios de otros retos consumían recursos y  Retiramos lo ajeno al Reto 4 y fijamos
                               desviaban el foco.                             versiones en los contenedores.
  ----------------------------------------------------------------------------------------------------------------------
