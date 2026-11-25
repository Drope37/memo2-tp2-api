# language: es
Característica: Alta de Miniserie
  Como Netflix
  Quiero cargar una miniserie y sus capítulos
  Para que esté disponible para los usuarios del bot

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que hoy es "2026-11-10"

  Regla: Alta de la miniserie

    Escenario: AM1 - Cargar una miniserie válida
      Cuando cargo una miniserie con imdb id: "tt7366338", título: "Chernobyl", género: "Drama", año: "2019" y director: "Johan Renck"
      Entonces la miniserie "Chernobyl" debería quedar registrada con fecha de alta "2026-11-10"

    Escenario: AM2 - Cargar una miniserie sin título
      Cuando cargo una miniserie sin título
      Entonces debería recibir un mensaje de error de alta de miniserie

    Escenario: AM3 - Cargar una miniserie sin imdb id
      Cuando cargo una miniserie sin imdb id
      Entonces debería recibir un mensaje de error de alta de miniserie

    Escenario: AM4 - Cargar una miniserie sin género
      Cuando cargo una miniserie sin género
      Entonces debería recibir un mensaje de error de alta de miniserie

    Escenario: AM5 - Cargar una miniserie sin año
      Cuando cargo una miniserie sin año
      Entonces debería recibir un mensaje de error de alta de miniserie

    Escenario: AM6 - Cargar una miniserie sin director
      Cuando cargo una miniserie sin director
      Entonces debería recibir un mensaje de error de alta de miniserie

    Escenario: AM7 - Cargar una miniserie con un género no configurado
      Cuando cargo una miniserie con género: "Comedia"
      Entonces debería recibir un mensaje de error de genero no configurado en el sistema

    Escenario: AM8 - Cargar la misma miniserie dos veces
      Dado cargo la miniserie "Chernobyl"
      Cuando cargo otra vez la miniserie "Chernobyl" con los mismos datos
      Entonces debería recibir un mensaje de error de miniserie duplicada

    Escenario: AM9 - Cargar varias miniseries a la vez
      Cuando cargo las miniseries "Chernobyl" y "Gambito de dama" a la vez
      Entonces las miniseries "Chernobyl" y "Gambito de dama" deberían quedar registradas

    Escenario: AM21 - Continuar la carga en lote si una miniserie es inválida
      Cuando cargo en un mismo lote la miniserie "Chernobyl", una miniserie sin título y la miniserie "Gambito de dama"
      Entonces solo las miniseries "Chernobyl" y "Gambito de dama" deberían quedar registradas
      Y debería informarse un error para la segunda miniserie del lote

  Regla: Capítulos de la miniserie

    Escenario: AM10 - Cargar el primer capítulo
      Dado que cargué la miniserie "Chernobyl"
      Cuando cargo el capítulo 1 de "Chernobyl"
      Entonces "Chernobyl" debería tener el capítulo 1 con fecha de alta "2026-11-10"

    Escenario: AM11 - Cargar capítulos en distintos momentos
      Dado que cargué la miniserie "Chernobyl" con el capítulo 1
      Cuando cargo el capítulo 2 de "Chernobyl"
      Y cargo el capítulo 3 de "Chernobyl"
      Entonces "Chernobyl" debería tener los capítulos 1, 2 y 3

    Escenario: AM12 - Cargar varios capítulos a la vez
      Dado que cargué la miniserie "Chernobyl"
      Cuando cargo los capítulos 1, 2 y 3 de "Chernobyl" a la vez
      Entonces "Chernobyl" debería tener los capítulos 1, 2 y 3

    Escenario: AM22 - Cargar en lote capítulos con un salto en la numeración
      Dado que cargué la miniserie "Chernobyl"
      Cuando cargo los capítulos 1 y 3 de "Chernobyl" a la vez
      Entonces "Chernobyl" debería tener solo el capítulo 1
      Y debería informarse un error de capítulo fuera de orden para el capítulo 3

    Escenario: AM13 - Cargar un capítulo sin título
      Dado que cargué la miniserie "Chernobyl"
      Cuando cargo el capítulo 1 de "Chernobyl" sin título
      Entonces debería recibir un mensaje de error de alta de capítulo

    Escenario: AM14 - Cargar un capítulo sin director
      Dado que cargué la miniserie "Chernobyl"
      Cuando cargo el capítulo 1 de "Chernobyl" sin director
      Entonces debería recibir un mensaje de error de alta de capítulo

    Escenario: AM15 - Cargar un capítulo sin imdb id
      Dado que cargué la miniserie "Chernobyl"
      Cuando cargo el capítulo 1 de "Chernobyl" sin imdb id
      Entonces debería recibir un mensaje de error de alta de capítulo

    Escenario: AM16 - Cargar un capítulo con el imdb id de otro capítulo
      Dado que cargué la miniserie "Chernobyl" con el capítulo 1 de imdb id "tt8162428"
      Cuando cargo el capítulo 2 de "Chernobyl" con imdb id "tt8162428"
      Entonces debería recibir un mensaje de error de capítulo duplicado

    Escenario: AM17 - Cargar un capítulo de una miniserie que no existe
      Cuando cargo el capítulo 1 de una miniserie con imdb id "tt0000000"
      Entonces debería recibir un mensaje de error de contenido inexistente

  Regla: Orden de los capítulos

    Escenario: AM18 - Cargar el mismo numero de capítulo dos veces
      Dado que cargué la miniserie "Chernobyl" con el capítulo 1
      Cuando cargo el capítulo 1 de "Chernobyl" con imdb id "tt8162429"
      Entonces debería recibir un mensaje de error de capítulo duplicado

    Escenario: AM19 - Cargar un capítulo salteando el anterior
      Dado que cargué la miniserie "Chernobyl" con el capítulo 1
      Cuando cargo el capítulo 3 de "Chernobyl"
      Entonces debería recibir un mensaje de error de capítulo fuera de orden
      Y "Chernobyl" debería tener solo el capítulo 1

    Escenario: AM20 - Cargar como primer capítulo uno que no es el 1
      Dado que cargué la miniserie "Chernobyl"
      Cuando cargo el capítulo 2 de "Chernobyl"
      Entonces debería recibir un mensaje de error de capítulo fuera de orden

  Regla: Tipos de los campos

    @wip
    Escenario: AM21 - Cargar una miniserie con el año en texto
      Cuando cargo una miniserie con el año en texto "dos mil diecinueve"
      Entonces debería recibir un mensaje de error de año que no es un número