# language: es
Característica: Fijar la fecha en el ambiente de test
  Como equipo
  Quiero fijar la fecha que la API toma como hoy
  Para probar a mano las reglas que dependen de la fecha

  Regla: Fijar, consultar y volver a la fecha real
    @wip
    Escenario: FE1 - Fijar la fecha
      Dado que hoy es "2026-11-12"
      Cuando fijo la fecha en "2026-12-01"
      Entonces la fecha de la API debería ser "2026-12-01"
    @wip
    Escenario: FE2 - Consultar la fecha sin haberla fijado
      Dado que hoy es "2026-11-12"
      Cuando consulto la fecha de la API
      Entonces la fecha de la API debería ser "2026-11-12"
    @wip
    Escenario: FE3 - Volver a la fecha real
      Dado que hoy es "2026-11-12"
      Y que fijé la fecha en "2026-12-01"
      Cuando vuelvo a la fecha real
      Entonces la fecha de la API debería ser "2026-11-12"

  Regla: La fecha fijada vale para todo lo que depende de la fecha
    @wip
    Escenario: FE4 - Cargar una película con la fecha fijada
      Dado que fijé la fecha en "2026-11-20"
      Cuando cargo una película con imdb id: "tt0133093", título: "Matrix", género: "Acción", año: "1999" y director: "Wachowski"
      Entonces la película "Matrix" debería quedar registrada con fecha de alta "2026-11-20"
    @wip
    Escenario: FE5 - Novedades con la fecha fijada 7 días después de la carga
      Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
      Y que "Matrix" se cargó el "2026-11-20"
      Y que fijé la fecha en "2026-11-27"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix"
    @wip
    Escenario: FE6 - Novedades con la fecha fijada 8 días después de la carga
      Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
      Y que "Matrix" se cargó el "2026-11-20"
      Y que fijé la fecha en "2026-11-28"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de novedades vacía

  Regla: La fecha tiene que ser válida
    @wip
    Escenario: FE7 - Fijar una fecha inválida
      Dado que fijé la fecha en "2026-12-01"
      Cuando fijo la fecha en "2026-13-45"
      Entonces debería recibir un mensaje de error de fecha inválida
      Y la fecha de la API debería ser "2026-12-01"