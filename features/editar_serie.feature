# language: es
Característica: Edición de serie
  Como Netflix
  Quiero corregir los datos de una serie y de sus capítulos ya cargados
  Para que la información del catálogo sea correcta

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que está cargada la serie "Drak" con imdb id "tt5753855", género "Ciencia ficción", año "2016" y director "Baran Odar"
    Y que esa serie tiene el capítulo 1 de la temporada 1 con imdb id "tt5753903"

  Regla: Se pueden corregir los datos de la serie, sin perder sus capítulos

    Escenario: ES1 - Corregir el título de la serie
      Cuando corrijo el título de la serie "Drak" a "Dark"
      Entonces la serie debería llamarse "Dark" y conservar sus demás datos
      Y debería conservar el capítulo 1 de la temporada 1

    Escenario: ES2 - Corregir varios datos de la serie a la vez
      Cuando corrijo estos datos de la serie "Drak":
        | titulo     | Dark                        |
        | anio       | 2017                        |
        | generos    | Ciencia ficción; Drama      |
        | directores | Baran bo Odar; Jantje Friese |
      Entonces la serie debería tener los datos corregidos
      Y debería conservar el capítulo 1 de la temporada 1

    Escenario: ES3 - Corregir el imdb id de la serie
      Cuando corrijo el imdb id de la serie "Drak" a "tt5753856"
      Entonces la serie "Drak" debería tener el imdb id "tt5753856"
      Y debería conservar el capítulo 1 de la temporada 1

  Regla: Los géneros tienen que estar habilitados

    Escenario: ES4 - Usar un género no habilitado
      Cuando cambio los géneros de la serie "Drak" a "Comedia"
      Entonces debería recibir un mensaje de error de género no configurado
      Y la serie y su capítulo deberían permanecer sin cambios

  Regla: De un capítulo se pueden corregir el título, el año, los directores y el imdb id

    Escenario: ES5 - Corregir el título de un capítulo
      Cuando corrijo el título del capítulo 1 de la temporada 1 de "Drak" a "Secretos"
      Entonces el capítulo 1 de la temporada 1 de "Drak" debería llamarse "Secretos" y conservar sus demás datos

    Escenario: ES6 - Corregir el imdb id de un capítulo
      Cuando corrijo el imdb id del capítulo 1 de la temporada 1 de "Drak" a "tt5753904"
      Entonces el capítulo 1 de la temporada 1 de "Drak" debería tener el imdb id "tt5753904"

  Regla: El número y la temporada de un capítulo no se editan

    Escenario: ES7 - Cambiar el número de un capítulo
      Cuando intento cambiar el número del capítulo 1 de la temporada 1 de "Drak" a 2
      Entonces debería recibir un mensaje de error de dato no editable
      Y la serie y su capítulo deberían permanecer sin cambios

    Escenario: ES8 - Cambiar la temporada de un capítulo
      Cuando intento cambiar la temporada del capítulo 1 de la temporada 1 de "Drak" a 2
      Entonces debería recibir un mensaje de error de temporada no editable
      Y la serie y su capítulo deberían permanecer sin cambios

  Regla: Los imdb ids no pueden estar usados por otro contenido o capítulo

    Escenario: ES9 - Usar en un capítulo el imdb id de otro contenido
      Dado que está cargada la película "Duro de matar" con imdb id "tt0095016"
      Cuando corrijo el imdb id del capítulo 1 de la temporada 1 de "Drak" a "tt0095016"
      Entonces debería recibir un mensaje de error de imdb id ya registrado

  Regla: Solo se pueden editar series y capítulos cargados

    Escenario: ES10 - Editar una serie que no existe
      Cuando corrijo el título de una serie que no existe
      Entonces debería recibir un mensaje de error de contenido inexistente
      Y la serie y su capítulo deberían permanecer sin cambios

    Escenario: ES11 - Editar un capítulo que no existe
      Cuando corrijo el título del capítulo 5 de la temporada 1 de "Drak" a "Otro"
      Entonces debería recibir un mensaje de error de capítulo inexistente
      Y la serie y su capítulo deberían permanecer sin cambios
