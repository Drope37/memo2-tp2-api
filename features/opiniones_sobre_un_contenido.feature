# language: es
Característica: Netflix consulta las opiniones de los usuarios
  Como Netflix
  Quiero consultar la opinión de los usuarios sobre un contenido
  Para conocer sus preferencias

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que está cargada la película "Matrix" con imdb id "tt0133093"
    Y que está cargada la película "Titanic" con imdb id "tt0120338"

  Regla: Se informa la opinión de cada usuario que calificó el contenido, no la calificación

    @wip
    Escenario: CO1 - Un usuario calificó el contenido
      Dado que Juan calificó "Matrix" y para él es Super Like
      Cuando Netflix consulta las opiniones sobre "Matrix"
      Entonces debería ver "juan@mail.com: Super Like"

    @wip
    Escenario: CO2 - Varios usuarios calificaron el contenido
      Dado que la cuenta de Telegram "1002" está registrada con el mail "ana@mail.com"
      Y que Juan calificó "Matrix" y para él es Super Like
      Y que Ana calificó "Matrix" y para ella es Dislike
      Cuando Netflix consulta las opiniones sobre "Matrix"
      Entonces debería ver "juan@mail.com: Super Like" y "ana@mail.com: Dislike"

    @wip
    Escenario: CO3 - Nadie calificó el contenido
      Dado que nadie calificó "Titanic"
      Cuando Netflix consulta las opiniones sobre "Titanic"
      Entonces debería recibir una lista vacía

  Regla: Contenido inexistente

    @wip
    Escenario: CO4 - Consultar un contenido que no existe
      Cuando Netflix consulta las opiniones sobre un contenido que no existe
      Entonces debería recibir un error de contenido inexistente

  Regla: Vale para películas, series y miniseries

    @wip
    Escenario: CO5 - Opiniones sobre una miniserie
      Dado que Juan calificó la miniserie "Chernobyl"
      Cuando Netflix consulta las opiniones sobre "Chernobyl"
      Entonces debería ver la opinión de "juan@mail.com" sobre la miniserie
