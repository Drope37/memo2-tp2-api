# language: es
Característica: Consultar los géneros habilitados
  Como Netflix
  Quiero ver qué géneros están habilitados
  Para saber con cuáles puedo cargar contenido

  Regla: Se pueden consultar los géneros habilitados, que al empezar son los iniciales
    @wip
    Escenario: GH1 - Consultar los géneros iniciales
      Cuando consulto los géneros habilitados
      Entonces debería recibir "Acción", "Ciencia ficción", "Drama" y "Romance"

  Regla: Solo se puede cargar contenido con géneros habilitados
    @wip
    Escenario: GH2 - Cargar una película con un género habilitado
      Cuando cargo una película con género: "Drama"
      Entonces la película debería quedar registrada
    @wip
    Escenario: GH3 - Cargar una película con un género no habilitado
      Cuando cargo una película con género: "Comedia"
      Entonces debería recibir un mensaje de error de genero no configurado en el sistema
