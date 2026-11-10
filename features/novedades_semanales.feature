# language: es
Característica: Novedades Semanales
  Como usuario
  Quiero ver las novedades de la última semana
  Para enterarme de lo que se cargó recientemente

  Antecedentes:
    Dado que hoy es "2026-11-05"
    Y que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"

  Regla: Contenidos cargados en los últimos 7 días
    
    @wip
    Escenario: NS1 - Contenido cargado hace 3 días
      Dado que "Matrix" con género "Acción" se cargó el "2026-11-02"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" con género "Acción"
    
    @wip
    Escenario: NS2 - Dos contenidos cargados en la semana
      Dado que "Matrix" se cargó el "2026-11-04"
      Y que "Duro de matar" se cargó el "2026-11-01"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" y "Duro de matar"
    
    @wip
    Escenario: NS3 - Contenido cargado hoy
      Dado que "Matrix" se cargó el "2026-11-05"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix"
    
    @wip
    Escenario: NS4 - Contenido cargado hace exactamente 7 días
      Dado que "Matrix" se cargó el "2026-10-29"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix"
    
    @wip
    Escenario: NS5 - Contenido cargado hace 8 días
      Dado que "Titanic" se cargó el "2026-10-28"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de novedades vacía
    
    @wip
    Escenario: NS6 - Contenido reciente y contenido viejo
      Dado que "Matrix" se cargó el "2026-11-03"
      Y que "Titanic" se cargó el "2026-10-26"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix" pero no "Titanic"
    
    @wip
    Escenario: NS7 - No hay ningún contenido cargado
      Dado que no hay contenidos cargados
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir una lista de novedades vacía

  Regla: Orden de las novedades
    
    @wip
    Escenario: NS8 - Novedades ordenadas de la más reciente a la más antigua
      Dado que "Duro de matar" se cargó el "2026-10-30"
      Y que "Matrix" se cargó el "2026-11-04"
      Y que "Gladiador" se cargó el "2026-11-01"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Entonces debería recibir "Matrix", "Gladiador" y "Duro de matar" en ese orden

  Regla: Mismas novedades para todos los usuarios
    
    @wip
    Escenario: NS9 - Dos usuarios piden las novedades el mismo día
      Dado que la cuenta de Telegram "2002" está registrada con el mail "ana@mail.com"
      Y que "Matrix" se cargó el "2026-11-02"
      Cuando pido las novedades semanales desde la cuenta de Telegram "1001"
      Y pido las novedades semanales desde la cuenta de Telegram "2002"
      Entonces las dos cuentas deberían recibir "Matrix"

  Regla: Solo usuarios registrados
    
    @wip
    Escenario: NS10 - Usuario no registrado pide las novedades
      Dado que la cuenta de Telegram "3003" no está registrada
      Cuando pido las novedades semanales desde la cuenta de Telegram "3003"
      Entonces debería recibir un mensaje de error de usuario no registrado
