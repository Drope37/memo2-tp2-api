# language: es
Característica: Alta de Película
  Como Netflix
  Quiero cargar una película con su título, género y director
  Para que esté disponible para los usuarios del bot

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que hoy es "2026-11-05"

  Regla: Fecha de alta
    @wip
    Escenario: AP1 - Cargar una película válida
      Cuando cargo una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Wachowski"
      Entonces la película "Matrix" debería quedar registrada con fecha de alta "2026-11-05"
    
    @wip
    Escenario: AP2 - Cargar dos películas en distintos momentos
      Dado que cargué la película "Matrix"
      Cuando cargo una película con imdb id: "tt0120338", título: "Titanic", género: "Romance", año: "1997" y director: "James Cameron"
      Entonces las películas "Matrix" y "Titanic" deberían quedar registradas

  Regla: Campos obligatorios
    @wip
    Escenario: AP3 - Cargar una película sin imdb id
      Cuando cargo una película sin imdb id
      Entonces debería recibir un mensaje de error de alta de película
    @wip
    Escenario: AP4 - Cargar una película sin título
      Cuando cargo una película sin título
      Entonces debería recibir un mensaje de error de alta de película
    @wip
    Escenario: AP5 - Cargar una película sin género
      Cuando cargo una película sin género
      Entonces debería recibir un mensaje de error de alta de película
    @wip
    Escenario: AP6 - Cargar una película sin año
      Cuando cargo una película sin año
      Entonces debería recibir un mensaje de error de alta de película
    @wip
    Escenario: AP7 - Cargar una película sin director
      Cuando cargo una película sin director
      Entonces debería recibir un mensaje de error de alta de película
    @wip
    Escenario: AP8 - Cargar una película con título vacío
      Cuando cargo una película con título: ""
      Entonces debería recibir un mensaje de error de alta de película
    @wip
    Escenario: AP9 - Cargar una película con título en blanco
      Cuando cargo una película con título: " "
      Entonces debería recibir un mensaje de error de alta de película

  Regla: Varios directores y géneros
    @wip
    Escenario: AP10 - Cargar una película con dos directores y dos géneros
      Cuando cargo una película con género: "Acción, Ciencia ficción" y director: "Lana Wachowski, Lilly Wachowski"
      Entonces la película debería quedar registrada con los géneros "Acción" y "Ciencia ficción" y los directores "Lana Wachowski" y "Lilly Wachowski"

  Regla: Películas duplicadas
    @wip
    Escenario: AP11 - Cargar la misma película dos veces
      Dado que cargué una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Wachowski"
      Cuando intento cargar una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Wachowski"
      Entonces debería recibir un mensaje de error de película duplicada
    @wip
    Escenario: AP12 - Cargar dos películas distintas con el mismo título
      Dado que cargué una película con imdb id: "tt0054215", título: "Psicosis", género: "Drama", año: "1960" y director: "Alfred Hitchcock"
      Cuando cargo una película con imdb id: "tt0155975", título: "Psicosis", género: "Drama", año: "1998" y director: "Gus Van Sant"
      Entonces deberían quedar registradas dos películas con el título "Psicosis"

  Regla: Géneros predefinidos
    @wip
    Escenario: AP13 - Cargar una película con un género no configurado
      Cuando cargo una película con género: "Comedia"
      Entonces debería recibir un mensaje de error de alta de película

  Regla: Carga en lote

    @wip
    Escenario: AP14 - Cargar varias películas a la vez
      Cuando cargo las películas "Matrix" y "Titanic" a la vez
      Entonces las películas "Matrix" y "Titanic" deberían quedar registradas
