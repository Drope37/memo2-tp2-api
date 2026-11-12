# language: es
@wip
Característica: Calificar película vista
  Como usuario
  Quiero calificar del 1 al 5 una película que vi
  Para que mis gustos se tengan en cuenta

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que está cargada la película "Matrix" con imdb id "tt0133093"
    Y que está cargada la película "Duro de matar" con imdb id "tt0095016"

  Regla: Una película vista queda pendiente de calificar

    Escenario: CP1 - Ver una película deja pendiente su calificación
      Cuando Netflix informa que "juan@mail.com" vio "Matrix"
      Entonces la cuenta de Telegram "1001" debería tener pendiente calificar "Matrix"

    Escenario: CP2 - Calificar una película vista
      Dado que Netflix informó que "juan@mail.com" vio "Matrix"
      Cuando califico "Matrix" con 4 desde la cuenta de Telegram "1001"
      Entonces la calificación de "Matrix" para la cuenta de Telegram "1001" debería ser 4
      Y la cuenta de Telegram "1001" no debería tener pendiente calificar "Matrix"

  Regla: El puntaje va del 1 al 5

    Escenario: CP4 - Calificar con un puntaje fuera de rango
      Dado que Netflix informó que "juan@mail.com" vio "Matrix"
      Cuando califico "Matrix" con 6 desde la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de puntaje inválido
      Y la cuenta de Telegram "1001" debería tener pendiente calificar "Matrix"

  Regla: Volver a ver una película

    Escenario: CP6 - Volver a ver una película ya calificada
      Dado que Netflix informó que "juan@mail.com" vio "Matrix"
      Y que califiqué "Matrix" con 4 desde la cuenta de Telegram "1001"
      Cuando Netflix informa que "juan@mail.com" vio "Matrix"
      Entonces la cuenta de Telegram "1001" no debería tener pendiente calificar "Matrix"

    Escenario: CP7 - Volver a ver una película sin calificarla
      Dado que Netflix informó que "juan@mail.com" vio "Matrix"
      Cuando Netflix informa que "juan@mail.com" vio "Matrix"
      Entonces la cuenta de Telegram "1001" debería tener pendiente calificar "Matrix" una sola vez

  Regla: Varias películas pendientes

    Escenario: CP8 - Calificar una de dos películas pendientes
      Dado que Netflix informó que "juan@mail.com" vio "Matrix"
      Y que Netflix informó que "juan@mail.com" vio "Duro de matar"
      Cuando califico "Duro de matar" con 3 desde la cuenta de Telegram "1001"
      Entonces la calificación de "Duro de matar" para la cuenta de Telegram "1001" debería ser 3
      Y la cuenta de Telegram "1001" debería tener pendiente calificar "Matrix"