require 'date'

def cargar_serie(imdb_id:, titulo:, genero:, anio:, director:)
  serie = {
    imdb_id: imdb_id,
    titulo: titulo,
    generos: [genero],
    anio: anio.to_i,
    directores: [director]
  }

  post '/series', serie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una serie con imdb id: {string}, título: {string}, género: {string}, año: {string} y director: {string}') do |imdb_id, titulo, genero, anio, director|
  cargar_serie(imdb_id:, titulo:, genero:, anio:, director:)
end

Entonces('la serie {string} debería quedar registrada con fecha de alta {string}') do |titulo, fecha_alta|
  expect(last_response.status).to eq 201

  serie = JSON.parse(last_response.body)
  expect(serie['titulo']).to eq titulo
  expect(serie['fecha_alta']).to eq fecha_alta

  guardadas = RepositorioContenidos.new.all
  expect(guardadas.size).to eq 1
  expect(guardadas.first.titulo).to eq titulo
  expect(guardadas.first.fecha_alta).to eq Date.parse(fecha_alta)
end

def cargar_serie_sin(campo)
  serie = {
    imdb_id: 'tt5753856',
    titulo: 'Dark',
    generos: ['Ciencia ficción'],
    anio: 2017,
    directores: ['Baran bo Odar']
  }
  serie.delete(campo)

  post '/series', serie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una serie sin título') { cargar_serie_sin(:titulo) }
Cuando('cargo una serie sin imdb id') { cargar_serie_sin(:imdb_id) }
Cuando('cargo una serie sin género') { cargar_serie_sin(:generos) }
Cuando('cargo una serie sin año') { cargar_serie_sin(:anio) }
Cuando('cargo una serie sin director') { cargar_serie_sin(:directores) }

Entonces('debería recibir un mensaje de error de alta de serie') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq(
    'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'
  )
  expect(RepositorioContenidos.new.all).to be_empty
end

Cuando('cargo una serie con género: {string}') do |genero|
  cargar_serie(
    imdb_id: 'tt5753856', titulo: 'Dark', genero:,
    anio: '2017', director: 'Baran bo Odar'
  )
end

Entonces('debería recibir un mensaje de error de género no configurado') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq(
    'Uno o más géneros no están configurados en el sistema'
  )
  expect(RepositorioContenidos.new.all).to be_empty if last_request.post?
end

def preparar_serie_para_capitulos(titulo)
  cargar_serie(imdb_id: 'tt5753856', titulo:, genero: 'Ciencia ficción',
               anio: '2017', director: 'Baran bo Odar')
  expect(last_response.status).to eq 201

  respuesta = JSON.parse(last_response.body)
  @serie_id = respuesta.fetch('id')
  @serie_imdb_id = respuesta.fetch('imdb_id')
  @serie_titulo = titulo
end

Dado('que cargué la serie {string}') do |titulo|
  preparar_serie_para_capitulos(titulo)
end

Cuando('cargo otra vez la serie {string} con los mismos datos') do |titulo|
  cargar_serie(imdb_id: 'tt5753856', titulo:, genero: 'Ciencia ficción',
               anio: '2017', director: 'Baran bo Odar')
end

Entonces('debería recibir un mensaje de error de serie duplicada') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq(
    'La serie ya se encuentra registrada'
  )
  expect(RepositorioContenidos.new.all.size).to eq 1
end

Cuando('cargo las series {string} y {string} a la vez') do |titulo1, titulo2|
  series = [
    {
      imdb_id: 'tt5753856', titulo: titulo1, generos: ['Ciencia ficción'],
      anio: 2017, directores: ['Baran bo Odar']
    },
    {
      imdb_id: 'tt4786824', titulo: titulo2, generos: ['Drama'],
      anio: 2016, directores: ['Peter Morgan']
    }
  ]

  post '/series', series.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('las series {string} y {string} deberían quedar registradas') do |titulo1, titulo2|
  expect(last_response.status).to eq 201

  respuesta = JSON.parse(last_response.body)
  expect(respuesta.map { |serie| serie['titulo'] }).to eq [titulo1, titulo2]
  expect(respuesta.map { |serie| serie['capitulos'] }).to all(eq([]))

  guardadas = RepositorioContenidos.new.all
  expect(guardadas.map(&:titulo)).to contain_exactly(titulo1, titulo2)
end

Cuando('cargo en un mismo lote la serie {string}, una serie sin título y la serie {string}') do |titulo1, titulo3|
  series = [
    {
      imdb_id: 'tt5753856', titulo: titulo1, generos: ['Ciencia ficción'],
      anio: 2017, directores: ['Baran bo Odar']
    },
    {
      imdb_id: 'tt0000001', generos: ['Drama'],
      anio: 2020, directores: ['Otro director']
    },
    {
      imdb_id: 'tt4786824', titulo: titulo3, generos: ['Drama'],
      anio: 2016, directores: ['Peter Morgan']
    }
  ]

  post '/series', series.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('solo las series {string} y {string} deberían quedar registradas') do |titulo1, titulo3|
  expect(RepositorioContenidos.new.all.map(&:titulo)).to contain_exactly(titulo1, titulo3)
end

Entonces('debería informarse un error para la segunda serie del lote') do
  expect(last_response.status).to eq 200

  respuesta = JSON.parse(last_response.body)
  expect(respuesta.size).to eq 3
  expect(respuesta[0]['titulo']).to eq 'Dark'
  expect(respuesta[1]).to eq(
    'error' => 'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'
  )
  expect(respuesta[2]['titulo']).to eq 'The Crown'
end

Cuando(
  'cargo el capítulo {int} de la temporada {int} de {string} ' \
  'con imdb id: {string}, título: {string}, año: {string} y director: {string}'
) do |numero, temporada, serie_titulo, imdb_id, titulo, anio, director| # rubocop:disable Metrics/ParameterLists
  expect(serie_titulo).to eq @serie_titulo

  @capitulo_enviado = {
    imdb_id:, titulo:, anio: anio.to_i, directores: [director],
    numero:, temporada:
  }

  post "/series/#{@serie_imdb_id}/capitulos", @capitulo_enviado.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('{string} debería tener el capítulo {int} de la temporada {int} con fecha de alta {string}') do |titulo, numero, temporada, fecha_alta|
  expect(last_response.status).to eq 201

  respuesta = JSON.parse(last_response.body)
  expect(respuesta).to include(
    'imdb_id' => @capitulo_enviado[:imdb_id],
    'numero' => numero,
    'temporada' => temporada,
    'titulo' => @capitulo_enviado[:titulo],
    'anio' => @capitulo_enviado[:anio],
    'directores' => @capitulo_enviado[:directores],
    'fecha_alta' => fecha_alta
  )
  expect(respuesta['id']).to be_a(Integer)

  serie = RepositorioContenidos.new.find(@serie_id)
  expect(serie).to be_a(Serie)
  expect(serie.titulo).to eq titulo
  expect(serie.capitulos.size).to eq 1
  expect(serie.capitulos.first).to have_attributes(
    imdb_id: @capitulo_enviado[:imdb_id],
    numero:,
    temporada:,
    fecha_alta: Date.parse(fecha_alta)
  )
end

Cuando('cargo los capítulos 1, 2 y 3 de la temporada {int} de {string} a la vez') do |temporada, _titulo|
  @capitulos_enviados = [
    { imdb_id: 'tt6305578', titulo: 'Secretos', numero: 1, temporada:, anio: 2017,
      directores: ['Baran bo Odar'] },
    { imdb_id: 'tt6305579', titulo: 'Mentiras', numero: 2, temporada:, anio: 2017,
      directores: ['Baran bo Odar'] },
    { imdb_id: 'tt6305580', titulo: 'Pasado y presente', numero: 3, temporada:, anio: 2017,
      directores: ['Baran bo Odar'] }
  ]

  post "/series/#{@serie_imdb_id}/capitulos", @capitulos_enviados.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('{string} debería tener los capítulos 1, 2 y 3 de la temporada {int}') do |titulo, temporada|
  expect(last_response.status).to eq 201

  respuesta = JSON.parse(last_response.body)
  expect(respuesta).to be_a(Array)
  expect(respuesta.size).to eq 3
  expect(respuesta.map { |capitulo| capitulo['numero'] }).to eq [1, 2, 3]
  expect(respuesta.map { |capitulo| capitulo['temporada'] }).to eq [temporada] * 3
  expect(respuesta.map { |capitulo| capitulo['imdb_id'] })
    .to eq(@capitulos_enviados.map { |capitulo| capitulo[:imdb_id] })

  serie = RepositorioContenidos.new.find(@serie_id)
  expect(serie.titulo).to eq titulo
  expect(serie.capitulos.map(&:numero)).to eq [1, 2, 3]
  expect(serie.capitulos.map(&:temporada)).to eq [temporada] * 3
  expect(serie.capitulos.map(&:imdb_id))
    .to eq(@capitulos_enviados.map { |capitulo| capitulo[:imdb_id] })
end

def datos_de_capitulo_de_serie(numero, temporada)
  {
    imdb_id: format('tt%07d', temporada * 100 + numero),
    titulo: "Capítulo #{numero}",
    anio: 2017,
    directores: ['Baran bo Odar'],
    numero:,
    temporada:
  }
end

def enviar_capitulos_de_serie(capitulos)
  post "/series/#{@serie_imdb_id}/capitulos", capitulos.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que cargué la serie {string} con los capítulos 1, 2 y 3 de la temporada 1') do |titulo|
  preparar_serie_para_capitulos(titulo)
  capitulos = (1..3).map { |numero| datos_de_capitulo_de_serie(numero, 1) }
  enviar_capitulos_de_serie(capitulos)
  expect(last_response.status).to eq 201
end

Dado('que cargué la serie {string} con el capítulo 1 de la temporada 1') do |titulo|
  preparar_serie_para_capitulos(titulo)
  capitulo = datos_de_capitulo_de_serie(1, 1)
  enviar_capitulos_de_serie([capitulo])
  expect(last_response.status).to eq 201
  @imdb_id_inicial = capitulo[:imdb_id]
end

Cuando('cargo el capítulo {int} de la temporada {int} de {string}') do |numero, temporada, _titulo|
  enviar_capitulos_de_serie(datos_de_capitulo_de_serie(numero, temporada))
end

Entonces('{string} debería tener las temporadas {int} y {int}') do |titulo, primera, nueva|
  expect(last_response.status).to eq 201
  expect(JSON.parse(last_response.body)).to include('numero' => 1, 'temporada' => nueva)

  serie = RepositorioContenidos.new.find(@serie_id)
  expect(serie.titulo).to eq titulo
  expect(serie.capitulos.map(&:temporada).uniq).to eq [primera, nueva]
  expect(serie.capitulos.select { |capitulo| capitulo.temporada == nueva }.map(&:numero))
    .to eq [1]
end

def enviar_capitulo_de_serie_sin(numero, temporada, campo)
  capitulo = datos_de_capitulo_de_serie(numero, temporada)
  capitulo.delete(campo)
  enviar_capitulos_de_serie(capitulo)
end

Cuando('cargo el capítulo {int} de la temporada {int} de {string} sin título') do |numero, temporada, _titulo|
  enviar_capitulo_de_serie_sin(numero, temporada, :titulo)
end

Cuando('cargo el capítulo {int} de la temporada {int} de {string} sin imdb id') do |numero, temporada, _titulo|
  enviar_capitulo_de_serie_sin(numero, temporada, :imdb_id)
end

Cuando('cargo el capítulo {int} de {string} sin temporada') do |numero, _titulo|
  enviar_capitulo_de_serie_sin(numero, 1, :temporada)
end

Cuando('cargo el capítulo {int} de la temporada {int} de una serie con imdb id {string}') do |numero, temporada, imdb_id|
  post "/series/#{imdb_id}/capitulos",
       datos_de_capitulo_de_serie(numero, temporada).to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de alta de capítulo por falta de temporada') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq(
    'error' => 'El capítulo debe tener una temporada asociada'
  )
  expect(RepositorioContenidos.new.find(@serie_id).capitulos).to be_empty
end

Entonces('{string} debería tener el capítulo {int} en las temporadas {int} y {int}') do |titulo, numero, primera, segunda|
  expect(last_response.status).to eq 201
  expect(JSON.parse(last_response.body)).to include(
    'numero' => numero, 'temporada' => segunda
  )

  serie = RepositorioContenidos.new.find(@serie_id)
  expect(serie.titulo).to eq titulo
  expect(serie.capitulos.map { |capitulo| [capitulo.temporada, capitulo.numero] })
    .to eq [[primera, numero], [segunda, numero]]
end

Cuando('cargo los capítulos 1 y 3 de la temporada {int} de {string} a la vez') do |temporada, titulo|
  expect(titulo).to eq @serie_titulo
  @capitulos_enviados = [1, 3].map do |numero|
    datos_de_capitulo_de_serie(numero, temporada)
  end
  enviar_capitulos_de_serie(@capitulos_enviados)
end

Entonces('{string} debería tener solo el capítulo {int} de la temporada {int}') do |titulo, numero, temporada|
  serie = RepositorioContenidos.new.find(@serie_id)
  expect(serie.titulo).to eq titulo
  expect(serie.capitulos.map { |capitulo| [capitulo.temporada, capitulo.numero] })
    .to eq [[temporada, numero]]
end

Entonces('debería informarse un error de capítulo fuera de orden para el capítulo {int} de la temporada {int}') do |numero, temporada|
  expect(last_response.status).to eq 200

  resultados = JSON.parse(last_response.body)
  expect(resultados.size).to eq 2
  expect(resultados[0]).to include(
    'imdb_id' => @capitulos_enviados[0][:imdb_id],
    'numero' => 1,
    'temporada' => temporada
  )
  expect(resultados[0]['id']).to be_a(Integer)
  expect(@capitulos_enviados[1]).to include(numero:, temporada:)
  expect(resultados[1]).to eq('error' => 'El capítulo está fuera de orden')
end

Cuando('cargo una serie con el año en texto {string}') do |anio|
  serie = { imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'], anio:,
            directores: ['Baran bo Odar'] }
  post '/series', serie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end
