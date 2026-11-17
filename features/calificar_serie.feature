# language: es

Característica: Calificar serie vista
  Como usuario
  Quiero que el bot me pregunte qué me pareció una serie cuando terminé una temporada
  Para que mis gustos se tengan en cuenta

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que está cargada la serie "Dark" con los capítulos 1, 2 y 3 de la temporada 1 y los capítulos 1 y 2 de la temporada 2

  Regla: Completar una temporada deja pendiente calificar la serie
    @wip
    Escenario: CS1 - Ver todos los capítulos de la temporada 1
      Dado que Netflix informó que "juan@mail.com" vio los capítulos 1 y 2 de la temporada 1 de "Dark"
      Cuando Netflix informa que "juan@mail.com" vio el capítulo 3 de la temporada 1 de "Dark"
      Entonces la cuenta de Telegram "1001" debería tener pendiente calificar "Dark"
    @wip
    Escenario: CS2 - Ver una parte de la temporada 1
      Cuando Netflix informa que "juan@mail.com" vio los capítulos 1 y 2 de la temporada 1 de "Dark"
      Entonces la cuenta de Telegram "1001" no debería tener pendiente calificar "Dark"
    @wip
    Escenario: CS3 - Ver todos los capítulos de la temporada 2 sin ver la temporada 1
      Cuando Netflix informa que "juan@mail.com" vio los capítulos 1 y 2 de la temporada 2 de "Dark"
      Entonces la cuenta de Telegram "1001" debería tener pendiente calificar "Dark"

  Regla: Se califica la serie entera
    @wip
    Escenario: CS4 - Calificar una serie con una temporada completa
      Dado que Netflix informó que "juan@mail.com" vio los capítulos 1, 2 y 3 de la temporada 1 de "Dark"
      Cuando califico "Dark" con 4 desde la cuenta de Telegram "1001"
      Entonces la calificación de "Dark" para la cuenta de Telegram "1001" debería ser 4
      Y la cuenta de Telegram "1001" no debería tener pendiente calificar "Dark"

  Regla: La calificación no se cambia
    @wip
    Escenario: CS5 - Completar otra temporada de una serie ya calificada
      Dado que Netflix informó que "juan@mail.com" vio los capítulos 1, 2 y 3 de la temporada 1 de "Dark"
      Y que califiqué "Dark" con 4 desde la cuenta de Telegram "1001"
      Cuando Netflix informa que "juan@mail.com" vio los capítulos 1 y 2 de la temporada 2 de "Dark"
      Entonces la cuenta de Telegram "1001" no debería tener pendiente calificar "Dark"
      Y la calificación de "Dark" para la cuenta de Telegram "1001" debería ser 4
