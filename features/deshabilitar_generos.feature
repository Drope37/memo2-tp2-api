# language: es
Característica: Deshabilitar géneros
  Como Netflix
  Quiero deshabilitar un género
  Para que no se pueda usar más al cargar contenido, por ejemplo si lo habilité por error

  Antecedentes:
    Dado que los géneros habilitados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que habilité el género "Comedia"

  Regla: Un género deshabilitado no aparece entre los habilitados

    @wip
    Escenario: DG1 - Deshabilitar un género sin contenidos
      Cuando deshabilito el género "Comedia"
      Entonces "Comedia" no debería aparecer en los géneros habilitados

  Regla: No se puede usar un género deshabilitado

    @wip
    Escenario: DG2 - Cargar contenido de un género deshabilitado
      Dado que deshabilité el género "Comedia"
      Cuando cargo una película con género: "Comedia"
      Entonces debería recibir un mensaje de error de genero no configurado en el sistema

    @wip
    Escenario: DG3 - Pedir una recomendación de un género deshabilitado
      Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
      Y que deshabilité el género "Comedia"
      Cuando pido una recomendación del género "Comedia" desde la cuenta de Telegram "1001"
      Entonces debería recibir un mensaje de error de género no configurado

  Regla: No se puede deshabilitar un género con contenidos

    @wip
    Escenario: DG4 - Deshabilitar un género con contenidos
      Dado que está cargada la película "Matrix" del género "Drama"
      Cuando deshabilito el género "Drama"
      Entonces debería recibir un mensaje de error de género con contenidos
      Y "Drama" debería aparecer en los géneros habilitados

  Regla: Un género deshabilitado se vuelve a habilitar con la misma operación

    @wip
    Escenario: DG5 - Volver a habilitar un género
      Dado que deshabilité el género "Comedia"
      Cuando vuelvo a habilitar el género "Comedia"
      Entonces "Comedia" debería aparecer en los géneros habilitados

    @wip
    Escenario: DG6 - Cargar contenido de un género habilitado otra vez
      Dado que deshabilité el género "Comedia"
      Y que volví a habilitar el género "Comedia"
      Cuando cargo una película con género: "Comedia"
      Entonces la película debería quedar registrada

  Regla: Solo se puede deshabilitar un género que existe

    @wip
    Escenario: DG7 - Deshabilitar un género que no existe
      Cuando deshabilito el género "Terror"
      Entonces debería recibir un mensaje de error de género inexistente

  Regla: Deshabilitar un género ya deshabilitado no cambia nada (a validar con el PO)

    @wip
    Escenario: DG8 - Deshabilitar un género que ya está deshabilitado
      Dado que deshabilité el género "Comedia"
      Cuando deshabilito el género "Comedia"
      Entonces no debería recibir un error
      Y "Comedia" no debería aparecer en los géneros habilitados
