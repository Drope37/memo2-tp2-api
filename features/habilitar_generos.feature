# language: es
Característica: Habilitar géneros
  Como Netflix
  Quiero habilitar uno o varios géneros nuevos
  Para poder cargar contenido de esos géneros

  Antecedentes:
    Dado que los géneros habilitados son "Acción", "Ciencia ficción", "Drama" y "Romance"

  Regla: Se puede habilitar un género nuevo

    Escenario: HG1 - Habilitar un género nuevo
      Cuando habilito el género "Comedia"
      Entonces "Comedia" debería aparecer en los géneros habilitados

  Regla: El nombre del género es obligatorio

    Escenario: HG2 - Habilitar un género sin nombre
      Cuando habilito un género sin nombre
      Entonces debería recibir un error de nombre de género obligatorio

  Regla: No puede haber dos géneros con el mismo nombre, sin distinguir mayúsculas

    Escenario: HG3 - Habilitar un género que ya existe
      Cuando habilito el género "Drama"
      Entonces debería recibir un error de género repetido

    Escenario: HG4 - Habilitar un género que ya existe, con otras mayúsculas
      Cuando habilito el género "drama"
      Entonces debería recibir un error de género repetido

  Regla: Un género recién habilitado se puede usar al cargar contenido

    Escenario: HG5 - Cargar una película de un género recién habilitado
      Dado que habilité el género "Comedia"
      Cuando cargo una película con género: "Comedia"
      Entonces la película debería quedar registrada

  Regla: Se pueden habilitar varios géneros a la vez: se habilitan los válidos y se informan los que fallan

    Escenario: HG6 - Habilitar varios géneros a la vez
      Cuando habilito a la vez los géneros "Comedia" y "Terror"
      Entonces debería recibir la confirmación de "Comedia" y "Terror" en ese orden
      Y "Comedia" y "Terror" deberían aparecer en los géneros habilitados

    Escenario: HG7 - Habilitar a la vez géneros válidos y uno sin nombre
      Cuando habilito a la vez "Comedia", un género sin nombre y "Terror"
      Entonces debería recibir la confirmación de "Comedia" y "Terror" en las posiciones primera y tercera
      Y debería recibir un error de nombre de género obligatorio para el segundo
      Y "Comedia" y "Terror" deberían aparecer en los géneros habilitados

    Escenario: HG8 - Habilitar a la vez un género nuevo y uno que ya existe
      Cuando habilito a la vez los géneros "Comedia" y "Drama"
      Entonces debería recibir la confirmación de "Comedia" para el primero
      Y debería recibir un error de género repetido para el segundo
      Y solo "Comedia" debería agregarse a los géneros habilitados

  Regla: Dos géneros iguales dentro del mismo lote, sin distinguir mayúsculas, cuentan como repetidos
    
    Escenario: HG9 - Habilitar a la vez el mismo género con otras mayúsculas
      Cuando habilito a la vez los géneros "Comedia" y "comedia"
      Entonces debería recibir la confirmación de "Comedia" para el primero
      Y debería recibir un error de género repetido para el segundo
      Y solo "Comedia" debería agregarse a los géneros habilitados
