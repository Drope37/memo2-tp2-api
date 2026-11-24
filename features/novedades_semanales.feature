# language: es
Característica: Novedades Semanales
  Como usuario
  Quiero ver las novedades de la última semana
  Para enterarme de lo que se cargó recientemente

  Antecedentes:
    Dado que hoy es "2026-11-05"
    Y que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"

  Regla: Contenidos cargados en los últimos 7 días
    
    Escenario: NS1 - Contenido cargado hace 3 días
      Dado que "Matrix" con género "Acción" se cargó el "2026-11-02"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" con género "Acción"
    
    Escenario: NS2 - Dos contenidos cargados en la semana
      Dado que "Matrix" se cargó el "2026-11-04"
      Y que "Duro de matar" se cargó el "2026-11-01"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" y "Duro de matar"
    
    Escenario: NS3 - Contenido cargado hoy
      Dado que "Matrix" se cargó el "2026-11-05"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix"
    
    Escenario: NS4 - Contenido cargado hace exactamente 7 días
      Dado que "Matrix" se cargó el "2026-10-29"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix"
    
    Escenario: NS5 - Contenido cargado hace 8 días
      Dado que "Titanic" se cargó el "2026-10-28"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de novedades vacía
    
    Escenario: NS6 - Contenido reciente y contenido viejo
      Dado que "Matrix" se cargó el "2026-11-03"
      Y que "Titanic" se cargó el "2026-10-26"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" pero no "Titanic"
    
    Escenario: NS7 - No hay ningún contenido cargado
      Dado que no hay contenidos cargados
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de novedades vacía

  Regla: Orden de las novedades
    
    Escenario: NS8 - Novedades ordenadas de la más reciente a la más antigua
      Dado que "Duro de matar" se cargó el "2026-10-30"
      Y que "Matrix" se cargó el "2026-11-04"
      Y que "Gladiador" se cargó el "2026-11-01"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix", "Gladiador" y "Duro de matar" en ese orden

  Regla: Mismas novedades para todos los usuarios
    
    Escenario: NS9 - Dos usuarios piden las novedades el mismo día
      Dado que la cuenta de Telegram "2002" está registrada con el mail "ana@mail.com"
      Y que "Matrix" se cargó el "2026-11-02"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Y pido las novedades semanales desde la cuenta de Telegram "2002"
      Entonces las dos cuentas deberían recibir "Matrix"

  Regla: Solo usuarios registrados
    
    Escenario: NS10 - Usuario no registrado pide las novedades
      Dado que la cuenta de Telegram "3003" no está registrada
      Cuando pido las novedades semanales desde la cuenta de Telegram "3003"
      Entonces debería recibir un mensaje de error de usuario no registrado

  Regla: Los capítulos y las temporadas nuevas de contenidos ya cargados también son novedad (US10)
    
    @wip
    Escenario: NS11 - Temporada nueva de una serie
      Dado que la serie "Dark" se cargó el "2026-10-05" con la temporada 1
      Y que la temporada 2 de "Dark" se cargó el "2026-11-03"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir la temporada 2 de "Dark"
    
    @wip
    Escenario: NS12 - Capítulo nuevo de una miniserie
      Dado que la miniserie "Chernobyl" se cargó el "2026-10-05" con los capítulos 1 y 2
      Y que el capítulo 3 de "Chernobyl" se cargó el "2026-11-04"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir los capítulos nuevos de la miniserie "Chernobyl"
    
    @wip
    Escenario: NS13 - Una película y una temporada nueva en la misma semana
      Dado que la serie "Dark" se cargó el "2026-10-05" con la temporada 1
      Y que la temporada 2 de "Dark" se cargó el "2026-11-03"
      Y que "Matrix" se cargó el "2026-11-04"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" y la temporada 2 de "Dark"
    
    @wip
    Escenario: NS14 - La serie es vieja pero la temporada es nueva
      Dado que la serie "Dark" se cargó el "2026-10-05" con la temporada 1
      Y que la temporada 2 de "Dark" se cargó el "2026-11-04"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir la temporada 2 de "Dark" pero no la serie "Dark"

    @wip
    Escenario: NS15 - Temporada cargada hace más de una semana
      Dado que la serie "Dark" se cargó el "2026-10-26" con la temporada 1
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de novedades vacía
    
    @wip
    Escenario: NS16 - Capítulo nuevo de una temporada que ya existía
      Dado que la serie "Dark" se cargó el "2026-10-05" con la temporada 1
      Y que el capítulo 4 de la temporada 1 de "Dark" se cargó el "2026-11-04"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir los capítulos nuevos de la temporada 1 de "Dark"

    @wip
    Escenario: NS17 - Serie nueva con su primera temporada
      Dado que la serie "Dark" se cargó el "2026-11-03" con la temporada 1
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir la serie "Dark" pero no la temporada 1 de "Dark"

    @wip
    Escenario: NS18 - Varios capítulos nuevos de una misma temporada
      Dado que la serie "Dark" se cargó el "2026-10-05" con la temporada 1
      Y que la temporada 2 de "Dark" se cargó el "2026-10-26"
      Y que el capítulo 2 de la temporada 2 de "Dark" se cargó el "2026-11-03"
      Y que el capítulo 3 de la temporada 2 de "Dark" se cargó el "2026-11-04"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir una sola novedad de capítulos nuevos para la temporada 2 de "Dark"
