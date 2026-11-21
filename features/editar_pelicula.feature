# language: es
Característica: Edición de película
  Como Netflix
  Quiero corregir los datos de una película ya cargada
  Para que la información del catálogo sea correcta

  Antecedentes:
    Dado que los géneros configurados son "Acción", "Ciencia ficción", "Drama" y "Romance"
    Y que está cargada la película "Matrx" con imdb id "tt0133093", género "Acción", año "1998" y director "Wachowsky"

  Regla: Solo se modifican los campos que se envían, y la fecha de alta no cambia


    Escenario: EP1 - Corregir el título
      Cuando corrijo el título de "Matrx" a "Matrix"
      Entonces la película con imdb id "tt0133093" debería llamarse "Matrix"
      Y debería conservar su año, sus géneros, sus directores y su fecha de alta

    Escenario: EP2 - Corregir todos los datos a la vez
      Cuando corrijo los datos de "Matrx" con título "Matrix", año "1999", género "Ciencia ficción", y director "Lana Wachowski"
      Entonces la película con imdb id "tt0133093" debería quedar con título "Matrix", año "1999", género "Ciencia ficción", y director "Lana Wachowski"

  Regla: El imdb id se puede corregir, pero no puede estar usado por otro contenido o capítulo

    Escenario: EP3 - Corregir el imdb id
      Cuando corrijo el imdb id de "Matrx" a "tt9999999"
      Entonces la película "Matrx" debería tener el imdb id "tt9999999"
    
    Escenario: EP4 - Usar el imdb id de otro contenido
      Dado que está cargada la película "Duro de matar" con imdb id "tt0095016"
      Cuando corrijo el imdb id de "Matrx" a "tt0095016"
      Entonces debería recibir un mensaje de error de imdb id ya registrado
      Y el catálogo debería quedar igual que antes de editar

  Regla: Los géneros tienen que estar habilitados

    Escenario: EP5 - Cambiar los géneros
      Cuando cambio los géneros de "Matrx" a "Acción" y "Ciencia ficción"
      Entonces la película "Matrx" debería tener los géneros "Acción" y "Ciencia ficción"

    Escenario: EP6 - Usar un género no habilitado
      Cuando cambio los géneros de "Matrx" a "Comedia"
      Entonces debería recibir un mensaje de error de género no configurado

  Regla: Los campos que se envían no pueden quedar vacíos

    Escenario: EP7 - Dejar el título vacío
      Cuando dejo vacío el título de "Matrx"
      Entonces debería recibir un mensaje de error de campo vacío
      Y el catálogo debería quedar igual que antes de editar

  Regla: Solo se pueden editar películas cargadas

    @wip
    Escenario: EP8 - Editar una película que no existe
      Cuando corrijo el título de una película que no existe
      Entonces debería recibir un mensaje de error de contenido inexistente