# language: es
Característica: Recomendación por género
  Como usuario
  Quiero pedir una recomendación de un género
  Para descubrir algo que probablemente me guste

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que está cargada la película "Matrix" del género "Acción" con fecha de alta "2026-11-01"
    Y que está cargada la película "Duro de matar" del género "Acción" con fecha de alta "2026-11-02"
    Y que está cargada la película "Gladiador" del género "Acción" con fecha de alta "2026-11-03"
    Y que está cargada la serie "Breaking Bad" del género "Drama" con fecha de alta "2026-11-01"
    Y que está cargada la miniserie "Chernobyl" del género "Drama" con fecha de alta "2026-11-01"

  Regla: Se recomiendan los dos contenidos del género con mayor puntaje (Super Like 2, Like 1, Dislike -1)

    Escenario: RG1 - Pedir una recomendación de acción
      Dado que "Matrix" tiene 3 Super Likes
      Y que "Duro de matar" tiene 1 Super Like
      Y que "Gladiador" no tiene opiniones
      Cuando pido una recomendación del género "Acción" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" y "Duro de matar" en ese orden
    @wip
    Escenario: RG2 - Pedir una recomendación de drama
      Dado que "Matrix" tiene 3 Super Likes
      Y que "Chernobyl" tiene 2 Super Likes
      Y que "Breaking Bad" tiene 1 Super Like
      Cuando pido una recomendación del género "Drama" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Chernobyl" y "Breaking Bad" en ese orden
      Pero no debería recibir "Matrix"
    @wip
    Escenario: RG6 - Los Likes también suman puntaje
      Dado que "Matrix" tiene 2 Super Likes y 1 Like
      Y que "Duro de matar" tiene 2 Super Likes y 3 Likes
      Y que "Gladiador" no tiene opiniones
      Cuando pido una recomendación del género "Acción" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Duro de matar" y "Matrix" en ese orden
    @wip
    Escenario: RG10 - Muchos Likes superan a pocos Super Likes
      Dado que "Matrix" tiene 4 Super Likes
      Y que "Duro de matar" tiene 9 Likes
      Y que "Gladiador" no tiene opiniones
      Cuando pido una recomendación del género "Acción" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Duro de matar" y "Matrix" en ese orden
    @wip
    Escenario: RG11 - Los Dislikes restan puntaje
      Dado que "Matrix" tiene 1 Super Like y 3 Dislikes
      Y que "Duro de matar" tiene 1 Like
      Y que "Gladiador" no tiene opiniones
      Cuando pido una recomendación del género "Acción" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Duro de matar" y "Gladiador" en ese orden

  Regla: No se recomienda lo que el usuario ya vio
    @wip
    Escenario: RG3 - Pedir una recomendación habiendo visto una película del género
      Dado que "Matrix" tiene 3 Super Likes
      Y que "Duro de matar" tiene 1 Super Like
      Y que "Gladiador" no tiene opiniones
      Y que Netflix informó que "juan@mail.com" vio "Matrix"
      Cuando pido una recomendación del género "Acción" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Duro de matar" y "Gladiador" en ese orden
    @wip
    Escenario: RG4 - Pedir una recomendación habiendo visto todo el género
      Dado que Netflix informó que "juan@mail.com" vio "Matrix"
      Y que Netflix informó que "juan@mail.com" vio "Duro de matar"
      Y que Netflix informó que "juan@mail.com" vio "Gladiador"
      Cuando pido una recomendación del género "Acción" desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de recomendaciones vacía
    @wip
    Escenario: RG5 - Pedir una recomendación habiendo visto un capítulo de una serie del género
      Dado que está cargada la serie "Dark" del género "Ciencia ficción" con el capítulo 1 de la temporada 1
      Y que está cargada la película "Interestelar" del género "Ciencia ficción"
      Y que Netflix informó que "juan@mail.com" vio el capítulo 1 de la temporada 1 de "Dark"
      Cuando pido una recomendación del género "Ciencia ficción" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Interestelar"
      Pero no debería recibir "Dark"

  Regla: Los empates de puntaje se resuelven por fecha de alta más reciente
    @wip
    Escenario: RG7 - Empate en puntaje
      Dado que "Matrix" tiene 1 Super Like
      Y que "Duro de matar" tiene 2 Likes
      Y que "Gladiador" no tiene opiniones
      Cuando pido una recomendación del género "Acción" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Duro de matar" y "Matrix" en ese orden

  Regla: El género tiene que estar configurado
    @wip
    Escenario: RG8 - Pedir una recomendación de un género no configurado
      Cuando pido una recomendación del género "Comedia" desde la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de género no configurado

  Regla: Solo usuarios registrados
    @wip
    Escenario: RG9 - Usuario no registrado pide una recomendación
      Dado que la cuenta de Telegram "3003" no está registrada
      Cuando pido una recomendación del género "Acción" desde la cuenta de Telegram "3003"
      Entonces debería recibir un mensaje de error de usuario no registrado
      