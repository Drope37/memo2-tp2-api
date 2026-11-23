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

    @wip
    Escenario: QL1 - Quitar un contenido de la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix" y "Dark"
      Cuando quito "Matrix" de la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería tener solo "Dark"

    @wip
    Escenario: QL2 - Quitar el único contenido de la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Matrix"
      Cuando quito "Matrix" de la lista para ver de la cuenta de Telegram "1001"
      Entonces la lista para ver de la cuenta de Telegram "1001" debería quedar vacía

  Regla: Solo se puede quitar lo que está en la lista

    @wip
    Escenario: QL3 - Quitar un contenido que no está en la lista
      Dado que la lista para ver de la cuenta de Telegram "1001" tiene "Dark"
      Cuando quito "Matrix" de la lista para ver de la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de contenido que no está en la lista
