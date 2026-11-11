# language: es
Característica: Alta de Serie
  Como Netflix
  Quiero cargar una serie con sus temporadas y capítulos
  Para que esté disponible para los usuarios del bot

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que hoy es "2026-11-10"

  Regla: Alta de la serie

    Escenario: AS1 - Cargar una serie válida
      Cuando cargo una serie con imdb id: "tt5753856", título: "Dark", género: "Ciencia ficción", año: "2017" y director: "Baran bo Odar"
      Entonces la serie "Dark" debería quedar registrada con fecha de alta "2026-11-10"

    Escenario: AS2 - Cargar una serie sin título
      Cuando cargo una serie sin título
      Entonces debería recibir un mensaje de error de alta de serie

    Escenario: AS2.1 - Cargar una serie sin imdb id
      Cuando cargo una serie sin imdb id
      Entonces debería recibir un mensaje de error de alta de serie

    Escenario: AS2.2 - Cargar una serie sin género
      Cuando cargo una serie sin género
      Entonces debería recibir un mensaje de error de alta de serie

    Escenario: AS2.3 - Cargar una serie sin año
      Cuando cargo una serie sin año
      Entonces debería recibir un mensaje de error de alta de serie

    Escenario: AS2.4 - Cargar una serie sin director
      Cuando cargo una serie sin director
      Entonces debería recibir un mensaje de error de alta de serie

    @wip
    Escenario: AS3 - Cargar una serie con un género no configurado
      Cuando cargo una serie con género: "Comedia"
      Entonces debería recibir un mensaje de error de género no configurado
    @wip
    Escenario: AS4 - Cargar la misma serie dos veces
      Dado que cargué la serie "Dark"
      Cuando cargo otra vez la serie "Dark" con los mismos datos
      Entonces debería recibir un mensaje de error de serie duplicada
    @wip
    Escenario: AS17 - Cargar varias series a la vez
      Cuando cargo las series "Dark" y "The Crown" a la vez
      Entonces las series "Dark" y "The Crown" deberían quedar registradas
    @wip
    Escenario: AS18 - Continuar la carga en lote si una serie es inválida
      Cuando cargo en un mismo lote la serie "Dark", una serie sin título y la serie "The Crown"
      Entonces solo las series "Dark" y "The Crown" deberían quedar registradas
      Y debería informarse un error para la segunda serie del lote

  Regla: Capítulos y temporadas
    @wip
    Escenario: AS5 - Cargar el primer capítulo de la temporada 1
      Dado que cargué la serie "Dark"
      Cuando cargo el capítulo 1 de la temporada 1 de "Dark" con imdb id: "tt6305578", título: "Secretos", año: "2017" y director: "Baran bo Odar"
      Entonces "Dark" debería tener el capítulo 1 de la temporada 1 con fecha de alta "2026-11-10"
    @wip
    Escenario: AS6 - Cargar una temporada completa a la vez
      Dado que cargué la serie "Dark"
      Cuando cargo los capítulos 1, 2 y 3 de la temporada 1 de "Dark" a la vez
      Entonces "Dark" debería tener los capítulos 1, 2 y 3 de la temporada 1
    @wip
    Escenario: AS19 - Cargar en lote capítulos con un salto dentro de la temporada
      Dado que cargué la serie "Dark"
      Cuando cargo los capítulos 1 y 3 de la temporada 1 de "Dark" a la vez
      Entonces "Dark" debería tener solo el capítulo 1 de la temporada 1
      Y debería informarse un error de capítulo fuera de orden para el capítulo 3 de la temporada 1
    @wip
    Escenario: AS7 - Cargar una temporada nueva más tarde
      Dado que cargué la serie "Dark" con los capítulos 1, 2 y 3 de la temporada 1
      Cuando cargo el capítulo 1 de la temporada 2 de "Dark"
      Entonces "Dark" debería tener las temporadas 1 y 2
    @wip
    Escenario: AS8 - Cargar una temporada salteando la anterior
      Dado que cargué la serie "Dark" con el capítulo 1 de la temporada 1
      Cuando cargo el capítulo 1 de la temporada 3 de "Dark"
      Entonces "Dark" debería tener las temporadas 1 y 3
    @wip
    Escenario: AS9 - Cargar un capítulo sin título
      Dado que cargué la serie "Dark"
      Cuando cargo el capítulo 1 de la temporada 1 de "Dark" sin título
      Entonces debería recibir un mensaje de error de alta de capítulo
    @wip
    Escenario: AS10 - Cargar un capítulo sin temporada
      Dado que cargué la serie "Dark"
      Cuando cargo el capítulo 1 de "Dark" sin temporada
      Entonces debería recibir un mensaje de error de alta de capítulo
    @wip
    Escenario: AS11 - Cargar un capítulo sin imdb id
      Dado que cargué la serie "Dark"
      Cuando cargo el capítulo 1 de la temporada 1 de "Dark" sin imdb id
      Entonces debería recibir un mensaje de error de alta de capítulo
    @wip
    Escenario: AS12 - Cargar un capítulo de una serie que no existe
      Cuando cargo el capítulo 1 de la temporada 1 de una serie con imdb id "tt0000000"
      Entonces debería recibir un mensaje de error de contenido inexistente

  Regla: Orden de los capítulos dentro de la temporada
    @wip
    Escenario: AS13 - Cargar el mismo capítulo dos veces
      Dado que cargué la serie "Dark" con el capítulo 1 de la temporada 1
      Cuando cargo el capítulo 1 de la temporada 1 de "Dark"
      Entonces debería recibir un mensaje de error de capítulo duplicado
    @wip
    Escenario: AS14 - Cargar un capítulo salteando el anterior en la misma temporada
      Dado que cargué la serie "Dark" con el capítulo 1 de la temporada 1
      Cuando cargo el capítulo 3 de la temporada 1 de "Dark"
      Entonces debería recibir un mensaje de error de capítulo fuera de orden
    @wip
    Escenario: AS15 - Empezar una temporada por un capítulo que no es el 1
      Dado que cargué la serie "Dark" con el capítulo 1 de la temporada 1
      Cuando cargo el capítulo 2 de la temporada 2 de "Dark"
      Entonces debería recibir un mensaje de error de capítulo fuera de orden
    @wip
    Escenario: AS16 - El mismo número de capítulo en temporadas distintas
      Dado que cargué la serie "Dark" con el capítulo 1 de la temporada 1
      Cuando cargo el capítulo 1 de la temporada 2 de "Dark"
      Entonces "Dark" debería tener el capítulo 1 en las temporadas 1 y 2
