# language: es
Característica: Lista para ver
  Como usuario
  Quiero agregar contenidos a mi lista para ver y consultarla
  Para acordarme de lo que quiero mirar

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que la cuenta de Telegram "1002" está registrada con el mail "ana@mail.com"
    Y que está cargada la película "Matrix" con imdb id "tt0133093"
    Y que está cargada la serie "Dark" con imdb id "tt5753856"

  Regla: Se agrega el contenido elegido, de a uno o varios a la vez

    Escenario: LV1 - Agregar un contenido elegido
      Cuando elijo agregar "Matrix" a la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería tener "Matrix"

    Escenario: LV2 - Agregar varios contenidos a la vez
      Cuando elijo agregar "Matrix" y "Dark" a la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería tener "Matrix" y "Dark"

  Regla: También se agrega nombrando el título

    Escenario: LV3 - Agregar por título
      Cuando pido agregar "Dark" a la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería tener "Dark"

  Regla: Si hay varios contenidos con el título, se elige uno

    Escenario: LV4 - Agregar por título con dos contenidos
      Dado que está cargada la película "Psicosis" del año "1960" con imdb id "tt0054215"
      Y que está cargada la película "Psicosis" del año "1998" con imdb id "tt0155975"
      Cuando pido agregar "Psicosis" a la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir para elegir la película "Psicosis" de "1960" y la película "Psicosis" de "1998"

    Escenario: LV5 - Agregar el contenido elegido entre los de mismo título
      Dado que está cargada la película "Psicosis" del año "1960" con imdb id "tt0054215"
      Y que está cargada la película "Psicosis" del año "1998" con imdb id "tt0155975"
      Cuando elijo agregar la película "Psicosis" de "1960" a la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería tener la película "Psicosis" de "1960"

  Regla: Solo se agregan contenidos del catálogo

    Escenario: LV6 - Agregar un título que no está en el catálogo
      Cuando pido agregar "Gladiator" a la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de contenido inexistente

  Regla: Un contenido está una sola vez en la lista

    Escenario: LV7 - Agregar un contenido que ya está en la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix"
      Cuando elijo agregar "Matrix" a la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de contenido ya agregado a la lista

  Regla: Cada usuario ve su propia lista

    Escenario: LV8 - Ver la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix" y "Dark"
      Cuando consulto la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" y "Dark"

    Escenario: LV9 - Ver la lista vacía
      Cuando consulto la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir una lista para ver vacía

    Escenario: LV10 - Cada usuario ve solo su lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix"
      Y que la lista para ver de la cuenta de Telegram "1002" tiene "Dark"
      Cuando consulto la lista para ver de la cuenta de Telegram "1002"
      Entonces debería recibir "Dark"
      Pero no debería recibir "Matrix"

  Regla: Solo usuarios registrados

    Escenario: LV11 - Usuario no registrado consulta su lista
      Dado que la cuenta de Telegram "3003" no está registrada
      Cuando consulto la lista para ver de la cuenta de Telegram "3003"
      Entonces debería recibir un mensaje de error de usuario no registrado

  Regla: Al agregar varios, se agregan los que faltan y se avisa cuáles ya estaban

    Escenario: LV12 - Agregar varios cuando alguno ya está en la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix"
      Cuando elijo agregar "Matrix" y "Dark" a la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir que se agregó "Dark" y que "Matrix" ya estaba en la lista
      Y la lista para ver de la cuenta de Telegram "1001" debería tener "Matrix" y "Dark"

  Regla: La recomendación no incluye lo que ya está en la lista

    Escenario: LV13 - La recomendación no incluye lo que ya está en la lista
      Dado que está cargada la película "Titanic" del género "Romance"
      Y que está cargada la película "Diario de una pasión" del género "Romance"
      Y que la lista para ver de la cuenta de Telegram "1001" tiene "Titanic"
      Cuando pido una recomendación del género "Romance" desde la cuenta de Telegram "1001"
      Entonces debería recibir "Diario de una pasión"

    @wip
    Escenario: LV14 - La recomendación sin género no incluye lo que ya está en la lista
      Dado que las opiniones son:
        |               | Matrix     | Dark       |
        | juan@mail.com | Super Like |            |
        | ana@mail.com  | Super Like | Super Like |
      Y que la lista para ver de la cuenta de Telegram "1001" tiene "Dark"
      Cuando pido una recomendación desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de recomendaciones vacía
