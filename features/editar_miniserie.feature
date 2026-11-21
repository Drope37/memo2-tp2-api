# language: es
Característica: Edición de miniserie
  Como Netflix
  Quiero corregir los datos de una miniserie y de sus capítulos ya cargados
  Para que la información del catálogo sea correcta

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que está cargada la miniserie "Chernobil" con imdb id "tt7366338", género "Drama", año "2018" y director "Johan Renk"
    Y que esa miniserie tiene el capítulo 1 con imdb id "tt8162428"

  Regla: Se pueden corregir los datos de la miniserie, sin perder sus capítulos

    Escenario: EM1 - Corregir el título de la miniserie
      Cuando corrijo el título de la miniserie "Chernobil" a "Chernobyl"
      Entonces la miniserie debería llamarse "Chernobyl"
      Y debería conservar el capítulo 1

    Escenario: EM2 - Corregir todos los datos de la miniserie a la vez
        Cuando corrijo estos datos de la miniserie "Chernobil":
            | titulo     | Chernobyl                      |
            | anio       | 2019                           |
            | generos    | Drama; Ciencia ficción         |
            | directores | Johan Renck; Craig Mazin       |
        Entonces la miniserie debería tener los datos corregidos
        Y debería conservar el capítulo 1

    Escenario: EM3 - Usar un género no habilitado
      Cuando cambio los géneros de la miniserie "Chernobil" a "Comedia"
      Entonces debería recibir un mensaje de error de género no configurado
      Y la miniserie y su capítulo deberían permanecer sin cambios

  Regla: De un capítulo se pueden corregir el título, el año, los directores y el imdb id

    Escenario: EM4 - Corregir el título de un capítulo
      Cuando corrijo el título del capítulo 1 de "Chernobil" a "1:23:45"
      Entonces el capítulo 1 de "Chernobil" debería llamarse "1:23:45"
      Y el capítulo editado debería conservar sus demás datos

  Regla: El número de un capítulo no se edita

    Escenario: EM5 - Cambiar el número de un capítulo
      Cuando intento cambiar el número del capítulo 1 de "Chernobil" a 2
      Entonces debería recibir un mensaje de error de dato no editable
      Y la miniserie y su capítulo deberían permanecer sin cambios

  Regla: Los imdb ids no pueden estar usados por otro contenido o capítulo

    Escenario: EM6 - Usar el imdb id de otro contenido
      Dado que está cargada la película "Duro de matar" con imdb id "tt0095016"
      Cuando corrijo el imdb id de la miniserie "Chernobil" a "tt0095016"
      Entonces debería recibir un mensaje de error de imdb id ya registrado
      Y la miniserie y su capítulo deberían permanecer sin cambios

  Regla: Solo se pueden editar miniseries cargadas

    Escenario: EM7 - Editar una miniserie que no existe
      Cuando corrijo el título de una miniserie que no existe
      Entonces debería recibir un mensaje de error de contenido inexistente
      Y la miniserie y su capítulo deberían permanecer sin cambios

  Regla: Corregir el imdb id de una miniserie conserva su historial

    @wip
    Escenario: EM8 - Corregir el imdb id y conservar la calificación pendiente
      Dado que la cuenta de Telegram "1001" está registrada con el mail "ana@ejemplo.com"
      Y que "ana@ejemplo.com" vio el único capítulo de esa miniserie
      Cuando corrijo el imdb id de la miniserie "Chernobil" a "tt9999999"
      Entonces la miniserie debería tener el imdb id "tt9999999"
      Y debería conservar el capítulo 1
      Y la calificación pendiente de "ana@ejemplo.com" debería quedar asociada al nuevo imdb id
