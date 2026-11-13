# language: es
Característica: Aviso de visualización de contenido
  Como Netflix
  Quiero informar que un usuario vio una película o un capítulo
  Para que el bot le pida su calificación cuando corresponda

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que está cargada la película "Matrix" con imdb id "tt0133093"
    Y que está cargada la película "Titanic" con imdb id "tt0120338"
    Y que está cargada la miniserie "Chernobyl" con imdb id "tt7366338" y su capítulo 1 con imdb id "tt8162428"
    Y que está cargada la serie "Breaking Bad" con imdb id "tt0903747"

  Regla: Se ven películas y capítulos

    @wip @indev
    Escenario: VI1 - Ver una película
      Cuando informo que "juan@mail.com" vio "Matrix"
      Entonces "juan@mail.com" debería tener 1 visualización de "Matrix"

    @wip
    Escenario: VI2 - Ver un capítulo
      Cuando informo que "juan@mail.com" vio el capítulo 1 de "Chernobyl"
      Entonces "juan@mail.com" debería tener 1 visualización del capítulo 1 de "Chernobyl"

    @wip
    Escenario: VI3 - Informar una miniserie entera
      Cuando informo que "juan@mail.com" vio "Chernobyl"
      Entonces debería recibir un mensaje de error de contenido no visualizable

    @wip
    Escenario: VI4 - Informar una serie entera
      Cuando informo que "juan@mail.com" vio "Breaking Bad"
      Entonces debería recibir un mensaje de error de contenido no visualizable

  Regla: Ver dos veces lo mismo son dos visualizaciones

    @wip
    Escenario: VI5 - Ver dos veces la misma película
      Dado que informé que "juan@mail.com" vio "Matrix"
      Cuando informo que "juan@mail.com" vio "Matrix"
      Entonces "juan@mail.com" debería tener 2 visualizaciones de "Matrix"

  Regla: El usuario y el contenido tienen que existir

    @wip
    Escenario: VI6 - Informar una visualización de un mail no registrado
      Cuando informo que "pedro@mail.com" vio "Matrix"
      Entonces debería recibir un mensaje de error de usuario no registrado

    @wip
    Escenario: VI7 - Informar una visualización de un contenido inexistente
      Cuando informo que "juan@mail.com" vio el contenido con imdb id "tt9999999"
      Entonces debería recibir un mensaje de error de contenido inexistente

  Regla: Varias visualizaciones a la vez

    @wip
    Escenario: VI8 - Informar varias visualizaciones con una inválida
      Cuando informo a la vez que "juan@mail.com" vio "Matrix", el contenido con imdb id "tt9999999" y "Titanic"
      Entonces "juan@mail.com" debería tener 1 visualización de "Matrix"
      Y "juan@mail.com" debería tener 1 visualización de "Titanic"
      Y debería recibir un mensaje de error de contenido inexistente para la segunda visualización