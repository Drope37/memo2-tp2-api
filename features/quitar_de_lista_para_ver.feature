# language: es
Característica: Quitar de la lista para ver
  Como usuario
  Quiero quitar contenidos de mi lista para ver
  Para mantenerla al día

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que está cargada la película "Matrix" con imdb id "tt0133093"
    Y que está cargada la serie "Dark" con imdb id "tt5753856"

  Regla: Se puede quitar cualquier contenido de la lista

    Escenario: QL1 - Quitar un contenido de la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix" y "Dark"
      Cuando quito "Matrix" de la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería tener solo "Dark"

    Escenario: QL2 - Quitar el único contenido de la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix"
      Cuando quito "Matrix" de la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería quedar vacía

  Regla: Solo se puede quitar lo que está en la lista

    Escenario: QL3 - Quitar un contenido que no está en la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Dark"
      Cuando quito "Matrix" de la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de contenido que no está en la lista

  Regla: Ver un contenido lo saca de la lista

    Escenario: QL4 - Ver una película que está en la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix" y "Dark"
      Cuando informo que "juan@mail.com" vio "Matrix"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería tener solo "Dark"

  Regla: Si hay varios contenidos con el título en la lista, se elige cuál quitar

    Antecedentes:
      Dado que está cargada la película "Psicosis" del año "1960" con imdb id "tt0054215"
      Y que está cargada la película "Psicosis" del año "1998" con imdb id "tt0155975"
      Y que la lista para ver de la cuenta de Telegram "1001" tiene "Psicosis (1960)" y "Psicosis (1998)"

    Escenario: QL5 - Quitar por título con dos contenidos en la lista
      Cuando quito "Psicosis" de la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir para elegir la película "Psicosis" de "1960" y la película "Psicosis" de "1998"

    Escenario: QL6 - Quitar el contenido elegido entre los de mismo título
      Cuando elijo quitar la película "Psicosis" de "1960" de la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería tener la película "Psicosis" de "1998"

  Regla: Terminar de ver una serie o miniserie la saca de la lista

    @wip
    Escenario: QL7 - Terminar de ver una miniserie que está en la lista
      Dado que está cargada la miniserie "Chernobyl" con los capítulos 1, 2, 3, 4 y 5
      Y que la lista para ver de la cuenta de Telegram "1001" tiene "Chernobyl"
      Y que Netflix informó que "juan@mail.com" vio los capítulos 1, 2, 3 y 4 de "Chernobyl"
      Cuando Netflix informa que "juan@mail.com" vio el capítulo 5 de "Chernobyl"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería quedar vacía

    @wip
    Escenario: QL8 - Terminar de ver una serie que está en la lista
      Dado que está cargada la serie "Breaking Bad" del género "Drama" con el capítulo 1 de la temporada 1
      Y que la lista para ver de la cuenta de Telegram "1001" tiene "Breaking Bad"
      Cuando Netflix informa que "juan@mail.com" vio el capítulo 1 de la temporada 1 de "Breaking Bad"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería quedar vacía
