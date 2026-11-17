# language: es
Característica: Calificar miniserie vista
  Como usuario
  Quiero que el bot me pregunte qué me pareció una miniserie que terminé de ver
  Para que mis gustos se tengan en cuenta

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que está cargada la miniserie "Chernobyl" con los capítulos 1, 2, 3, 4 y 5

  Regla: Ver todos los capítulos deja pendiente calificar la miniserie

    Escenario: CM1 - Ver todos los capítulos
      Dado que Netflix informó que "juan@mail.com" vio los capítulos 1, 2, 3 y 4 de "Chernobyl"
      Cuando Netflix informa que "juan@mail.com" vio el capítulo 5 de "Chernobyl"
      Entonces la cuenta de Telegram "1001" debería tener pendiente calificar "Chernobyl"
    @wip
    Escenario: CM2 - Ver una parte de los capítulos
      Cuando Netflix informa que "juan@mail.com" vio los capítulos 1, 2, 3 y 4 de "Chernobyl"
      Entonces la cuenta de Telegram "1001" no debería tener pendiente calificar "Chernobyl"
    @wip
    Escenario: CM3 - Ver un capítulo dos veces sin ver todos
      Dado que Netflix informó que "juan@mail.com" vio el capítulo 1 de "Chernobyl"
      Cuando Netflix informa que "juan@mail.com" vio los capítulos 1, 2, 3 y 4 de "Chernobyl"
      Entonces la cuenta de Telegram "1001" no debería tener pendiente calificar "Chernobyl"

  Regla: Se califica la miniserie entera
    @wip
    Escenario: CM4 - Calificar una miniserie vista completa
      Dado que Netflix informó que "juan@mail.com" vio los capítulos 1, 2, 3, 4 y 5 de "Chernobyl"
      Cuando califico "Chernobyl" con 5 desde la cuenta de Telegram "1001"
      Entonces la calificación de "Chernobyl" para la cuenta de Telegram "1001" debería ser 5
      Y la cuenta de Telegram "1001" no debería tener pendiente calificar "Chernobyl"

  Regla: La calificación no se cambia
    @wip
    Escenario: CM5 - Volver a ver un capítulo de una miniserie ya calificada
      Dado que Netflix informó que "juan@mail.com" vio los capítulos 1, 2, 3, 4 y 5 de "Chernobyl"
      Y que califiqué "Chernobyl" con 5 desde la cuenta de Telegram "1001"
      Cuando Netflix informa que "juan@mail.com" vio el capítulo 3 de "Chernobyl"
      Entonces la cuenta de Telegram "1001" no debería tener pendiente calificar "Chernobyl"
    @wip
    Escenario: CM6 - Cargar un capítulo nuevo de una miniserie ya calificada
      Dado que Netflix informó que "juan@mail.com" vio los capítulos 1, 2, 3, 4 y 5 de "Chernobyl"
      Y que califiqué "Chernobyl" con 5 desde la cuenta de Telegram "1001"
      Cuando Netflix carga el capítulo 6 de "Chernobyl"
      Entonces la cuenta de Telegram "1001" no debería tener pendiente calificar "Chernobyl"
      Y la calificación de "Chernobyl" para la cuenta de Telegram "1001" debería ser 5
