# language: es
Característica: Pedido de información sobre un contenido
  Como usuario
  Quiero pedirle al bot información sobre una película, serie o miniserie
  Para saber de qué se trata antes de verla

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
    Y que está cargada la película "Matrix" con imdb id "tt0133093"
    Y que está cargada la serie "Breaking Bad" con imdb id "tt0903747"
    Y que está cargada la miniserie "Chernobyl" con imdb id "tt7366338"

  Regla: Se informa sobre películas, series y miniseries con los datos de OMDb

    Escenario: IC1 - Pedir información de una película
      Dado que OMDb tiene información de "tt0133093"
      Cuando pido información de "Matrix" desde la cuenta de Telegram "1001"
      Entonces debería recibir el título, el año, el director, los actores, la sinopsis y el puntaje de IMDb que OMDb tiene de "tt0133093"

    Escenario: IC2 - Pedir información de una miniserie
      Dado que OMDb tiene información de "tt7366338"
      Cuando pido información de "Chernobyl" desde la cuenta de Telegram "1001"
      Entonces debería recibir el título, el año, el director, los actores, la sinopsis y el puntaje de IMDb que OMDb tiene de "tt7366338"

  Regla: El título se reconoce completo y sin importar mayúsculas

    Escenario: IC3 - Pedir información de una serie en minúsculas
      Dado que OMDb tiene información de "tt0903747"
      Cuando pido información de "breaking bad" desde la cuenta de Telegram "1001"
      Entonces debería recibir el título, el año, el director, los actores, la sinopsis y el puntaje de IMDb que OMDb tiene de "tt0903747"

    Escenario: IC4 - Pedir información con un título incompleto
      Cuando pido información de "Matri" desde la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de contenido inexistente

  Regla: Solo se informa sobre contenidos cargados

    Escenario: IC5 - Pedir información de un contenido que no está cargado
      Cuando pido información de "Gladiator" desde la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de contenido inexistente

  Regla: Errores de OMDb

    @wip
    Escenario: IC6 - OMDb no tiene información del contenido
      Dado que OMDb no tiene información de "tt0133093"
      Cuando pido información de "Matrix" desde la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de información no encontrada

    @wip
    Escenario: IC7 - OMDb no responde
      Dado que OMDb no responde
      Cuando pido información de "Matrix" desde la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de servicio externo no disponible

  Regla: Títulos repetidos

    @wip
    Escenario: IC8 - Pedir información de un título con dos contenidos
      Dado que está cargada la película "Psicosis" del año "1960" con imdb id "tt0054215"
      Y que está cargada la película "Psicosis" del año "1998" con imdb id "tt0155975"
      Cuando pido información de "Psicosis" desde la cuenta de Telegram "1001"
      Entonces debería recibir para elegir la película "Psicosis" de "1960" y la película "Psicosis" de "1998"

    @wip
    Escenario: IC9 - Pedir información del contenido elegido
      Dado que está cargada la película "Psicosis" del año "1960" con imdb id "tt0054215"
      Y que está cargada la película "Psicosis" del año "1998" con imdb id "tt0155975"
      Y que OMDb tiene información de "tt0054215"
      Cuando pido información del contenido con imdb id "tt0054215" desde la cuenta de Telegram "1001"
      Entonces debería recibir el título, el año, el director, los actores, la sinopsis y el puntaje de IMDb que OMDb tiene de "tt0054215"

  Regla: Solo usuarios registrados

    Escenario: IC10 - Usuario no registrado pide información
      Dado que la cuenta de Telegram "3003" no está registrada
      Cuando pido información de "Matrix" desde la cuenta de Telegram "3003"
      Entonces debería recibir un mensaje de error de usuario no registrado

  Regla: La información incluye el póster que tiene OMDb

    @wip
    Escenario: IC11 - Pedir información de un contenido con póster
      Dado que OMDb tiene información de "tt0133093" con póster
      Cuando pido información de "Matrix" desde la cuenta de Telegram "1001"
      Entonces debería recibir el póster que OMDb tiene de "tt0133093"
      Y debería recibir el título, el año, el director, los actores, la sinopsis y el puntaje de IMDb que OMDb tiene de "tt0133093"

    @wip
    Escenario: IC12 - Pedir información de un contenido sin póster
      Dado que OMDb tiene información de "tt0133093" sin póster
      Cuando pido información de "Matrix" desde la cuenta de Telegram "1001"
      Entonces debería recibir el título, el año, el director, los actores, la sinopsis y el puntaje de IMDb que OMDb tiene de "tt0133093"
      Y no debería recibir un póster

  Regla: La sinopsis se muestra en español

    @wip
    Escenario: IC13 - La sinopsis se muestra traducida
      Dado que OMDb tiene información de "tt0133093" con la sinopsis en inglés
      Cuando pido información de "Matrix" desde la cuenta de Telegram "1001"
      Entonces debería recibir la sinopsis traducida al español

    @wip
    Escenario: IC14 - Si la traducción falla, la sinopsis se muestra en inglés
      Dado que OMDb tiene información de "tt0133093" con la sinopsis en inglés
      Y que el servicio de traducción no responde
      Cuando pido información de "Matrix" desde la cuenta de Telegram "1001"
      Entonces debería recibir la sinopsis en inglés, como la tiene OMDb