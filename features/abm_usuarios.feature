# language: es
Característica: ABM de usuarios

  Escenario: user-1: Alta de usuario
    Cuando creo un usuario
    Entonces se le asigna un id
    
  Escenario: user-2: Consulta de usuarios
    Dado que no existen usuario
    Cuando consulto los usuarios
    Entonces tengo un listado vacio

  Escenario: user-3: Consulta de un usuario recién creado tiene el mail correcto
    Dado que existe un usuario con email "pedro@test.com"
    Cuando realizo la consulta de usuarios
    Entonces el usuario con email "pedro@test.com" está en la lista
