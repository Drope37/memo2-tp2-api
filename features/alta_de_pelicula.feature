# language: es
Característica: Alta de Película
  Como Netflix
  Quiero cargar una película con su título, género y director
  Para que esté disponible para los usuarios del bot

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que hoy es "2026-11-05"

  Regla: Fecha de alta

    Escenario: AP1 - Cargar una película válida
      Cuando cargo una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Wachowski"
      Entonces la película "Matrix" debería quedar registrada con fecha de alta "2026-11-05"
    
    Escenario: AP2 - Cargar dos películas en distintos momentos
      Dado que cargo la película "Matrix"
      Cuando cargo una película con imdb id: "tt0120338", título: "Titanic", género: "Romance", año: "1997" y director: "James Cameron"
      Entonces las películas "Matrix" y "Titanic" deberían quedar registradas

  Regla: Campos obligatorios

    Escenario: AP3 - Cargar una película sin imdb id
      Cuando cargo una película sin imdb id
      Entonces debería recibir un mensaje de error de alta de película

    Escenario: AP4 - Cargar una película sin título
      Cuando cargo una película sin título
      Entonces debería recibir un mensaje de error de alta de película

    Escenario: AP5 - Cargar una película sin género
      Cuando cargo una película sin género
      Entonces debería recibir un mensaje de error de alta de película

    Escenario: AP6 - Cargar una película sin año
      Cuando cargo una película sin año
      Entonces debería recibir un mensaje de error de alta de película

    Escenario: AP7 - Cargar una película sin director
      Cuando cargo una película sin director
      Entonces debería recibir un mensaje de error de alta de película

    Escenario: AP8 - Cargar una película con título vacío
      Cuando cargo una película con título: ""
      Entonces debería recibir un mensaje de error de alta de película

    Escenario: AP9 - Cargar una película con título en blanco
      Cuando cargo una película con título: " "
      Entonces debería recibir un mensaje de error de alta de película
    
    Escenario: AP15 - Cargar una película con imdb id vacío
      Cuando cargo una película con imdb id: ""
      Entonces debería recibir un mensaje de error de alta de película

    Escenario: AP16 - Cargar una película sin ningún género
      Cuando cargo una película con la lista de géneros vacía
      Entonces debería recibir un mensaje de error de alta de película

    Escenario: AP17 - Cargar una película sin ningún director
      Cuando cargo una película con la lista de directores vacía
      Entonces debería recibir un mensaje de error de alta de película

  Regla: Varios directores y géneros

    Escenario: AP10 - Cargar una película con dos directores y dos géneros
      Cuando cargo una película con género: "Acción" y "Ciencia ficción" y directores "Lana Wachowski" y "Lilly Wachowski"
      Entonces la película debería quedar registrada con los géneros "Acción" y "Ciencia ficción" y los directores "Lana Wachowski" y "Lilly Wachowski"

  Regla: Películas duplicadas
    
    Escenario: AP11 - Cargar la misma película dos veces
      Dado cargo una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Wachowski"
      Cuando cargo una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Wachowski"
      Entonces debería recibir un mensaje de error de película duplicada

    Escenario: AP12 - Cargar dos películas distintas con el mismo título
      Dado cargo una película con imdb id: "tt0054215", título: "Psicosis", género: "Drama", año: "1960" y director: "Alfred Hitchcock"
      Cuando cargo una película con imdb id: "tt0155975", título: "Psicosis", género: "Drama", año: "1998" y director: "Gus Van Sant"
      Entonces deberian quedar registradas dos películas con el título "Psicosis"

    Escenario: AP19 - Cargar una película con el imdb id ya registrado
      Dado cargo una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Wachowski"
      Cuando cargo una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Lana Wachowski"
      Entonces debería recibir un mensaje de error de imdb id ya registrado

  Regla: Géneros predefinidos

    Escenario: AP13 - Cargar una película con un género no configurado
      Cuando cargo una película con género: "Comedia"
      Entonces debería recibir un mensaje de error de genero no configurado en el sistema

  Regla: Carga en lote

    Escenario: AP14 - Cargar varias películas a la vez
      Cuando cargo las películas "Matrix" y "Titanic" a la vez
      Entonces las películas "Matrix" y "Titanic" deberían quedar registradas a la vez

    Escenario: AP18 - Continuar la carga en lote si una película es inválida
      Cuando cargo en un mismo lote la película "Matrix", una película sin título y la película "Titanic"
      Entonces solo las películas "Matrix" y "Titanic" deberían quedar registradas
      Y debería informarse un error para la segunda película del lote

  Regla: Tipos de los campos

    @wip
    Escenario: AP19 - Cargar una película con el año en texto
      Cuando cargo una película con el año en texto "mil novecientos noventa y nueve"
      Entonces debería recibir un mensaje de error de año que no es un número

    @wip
    Escenario: AP20 - Cargar una película con los géneros como texto
      Cuando cargo una película con los géneros como texto "Acción"
      Entonces debería recibir un mensaje de error de géneros que no son una lista

    @wip
    Escenario: AP21 - Cargar una película con los directores como texto
      Cuando cargo una película con los directores como texto "Wachowski"
      Entonces debería recibir un mensaje de error de directores que no son una lista