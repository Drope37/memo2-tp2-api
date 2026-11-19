# language: es
Característica: Recomendación cruzada
  Como usuario
  Quiero pedir una recomendación sin nombrar un género
  Para descubrir lo que les gustó a usuarios con gustos parecidos a los míos

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que la cuenta de Telegram "1002" está registrada con el mail "ana@mail.com"
    Y que la cuenta de Telegram "1003" está registrada con el mail "beto@mail.com"
    Y que la cuenta de Telegram "1004" está registrada con el mail "caro@mail.com"
    Y que la cuenta de Telegram "1005" está registrada con el mail "dani@mail.com"
    Y que está cargada la película "Matrix" del género "Acción" con fecha de alta "2026-11-01"
    Y que está cargada la película "Titanic" del género "Romance" con fecha de alta "2026-11-02"
    Y que está cargada la serie "Breaking Bad" del género "Drama" con fecha de alta "2026-11-03"
    Y que está cargada la miniserie "Chernobyl" del género "Drama" con fecha de alta "2026-11-04"
    Y que está cargada la película "Gladiador" del género "Acción" con fecha de alta "2026-11-05"
    Y que está cargada la película "Interestelar" del género "Ciencia ficción" con fecha de alta "2026-11-06"

  Regla: Se recomienda lo que les gustó a los usuarios con opiniones parecidas

    @wip
    Escenario: RC1 - Recomendación a partir de un usuario parecido
      Dado que las opiniones son:
        |               | Matrix     | Titanic    | Breaking Bad |
        | juan@mail.com | Super Like |            |              |
        | ana@mail.com  | Super Like | Super Like |              |
        | beto@mail.com | Dislike    |            | Super Like   |
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir "Titanic"
      Pero no debería recibir "Breaking Bad"

  Regla: Cada opinión pesa según qué tan parecido es el usuario (opinión x similitud)

    @wip
    Escenario: RC2 - La opinión de un usuario más parecido pesa más
      Dado que las opiniones son:
        |               | Matrix     | Gladiador | Titanic | Breaking Bad |
        | juan@mail.com | Super Like | Like      |         |              |
        | ana@mail.com  | Super Like | Like      | Like    |              |
        | beto@mail.com | Super Like | Dislike   |         | Super Like   |
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir "Titanic" y "Breaking Bad" en ese orden

    @wip
    Escenario: RC3 - Las opiniones de varios usuarios sobre un mismo contenido se suman
      Dado que las opiniones son:
        |               | Matrix     | Chernobyl | Titanic    |
        | juan@mail.com | Super Like |           |            |
        | ana@mail.com  | Super Like | Like      |            |
        | beto@mail.com | Super Like | Like      |            |
        | caro@mail.com | Super Like |           | Super Like |
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir "Chernobyl" y "Titanic" en ese orden

  Regla: Solo cuentan los 3 usuarios más parecidos y se recomiendan como máximo dos contenidos

    @wip
    Escenario: RC4 - Un cuarto usuario menos parecido no cuenta
      Dado que las opiniones son:
        |               | Matrix     | Titanic | Breaking Bad | Chernobyl | Gladiador  | Interestelar |
        | juan@mail.com | Super Like |         |              |           |            |              |
        | ana@mail.com  | Super Like | Like    |              |           |            |              |
        | beto@mail.com | Super Like |         | Like         |           |            |              |
        | caro@mail.com | Super Like |         |              | Like      |            |              |
        | dani@mail.com | Super Like |         |              |           | Super Like | Super Like   |
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir "Chernobyl" y "Breaking Bad" en ese orden
      Pero no debería recibir "Interestelar"

  Regla: No se recomienda lo que el usuario ya vio

    @wip
    Escenario: RC5 - Un contenido visto sin opinar no se recomienda
      Dado que las opiniones son:
        |               | Matrix     | Titanic    | Chernobyl |
        | juan@mail.com | Super Like |            |           |
        | ana@mail.com  | Super Like | Super Like | Like      |
      Y que Netflix informó que "juan@mail.com" vio "Titanic"
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir "Chernobyl"
      Pero no debería recibir "Titanic"

  Regla: No se recomienda lo que no les gustó a los usuarios parecidos

    @wip
    Escenario: RC6 - Un Dislike de un usuario parecido no se recomienda
      Dado que las opiniones son:
        |               | Matrix     | Titanic | Chernobyl |
        | juan@mail.com | Super Like |         |           |
        | ana@mail.com  | Super Like | Dislike | Like      |
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir "Chernobyl"
      Pero no debería recibir "Titanic"

  Regla: Los empates de puntaje se resuelven por fecha de alta más reciente

    @wip
    Escenario: RC7 - Empate en puntaje
      Dado que las opiniones son:
        |               | Matrix     | Titanic | Gladiador |
        | juan@mail.com | Super Like |         |           |
        | ana@mail.com  | Super Like | Like    | Like      |
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir "Gladiador" y "Titanic" en ese orden

  Regla: Si no hay usuarios parecidos, no hay recomendación

    @wip
    Escenario: RC8 - El usuario todavía no opinó sobre nada
      Dado que las opiniones son:
        |               | Matrix     |
        | ana@mail.com  | Super Like |
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de recomendaciones vacía

    @wip
    Escenario: RC9 - Solo hay usuarios con opiniones opuestas
      Dado que las opiniones son:
        |               | Matrix     | Breaking Bad |
        | juan@mail.com | Super Like |              |
        | beto@mail.com | Dislike    | Super Like   |
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de recomendaciones vacía

  Regla: Solo usuarios registrados

    @wip
    Escenario: RC10 - Usuario no registrado pide una recomendación
      Dado que la cuenta de Telegram "3003" no está registrada
      Cuando pido una recomendación desde la cuenta de Telegram "3003"
      Entonces debería recibir un mensaje de error de usuario no registrado
