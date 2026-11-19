# language: es
Característica: Infraestructura

Escenario: infra-1: endpoint /version incluye la version
  Cuando pido get version
  Entonces obtengo la version de la api
  Y la respuesta es de tipo json

@wip
Escenario: infra-2: endpoint /health consulta la base
  Cuando pido get health
  Entonces obtengo que la api está sana
  Y la respuesta es de tipo json
