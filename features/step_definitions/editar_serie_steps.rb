require 'date'

Dado('que está cargada la serie {string} con imdb id {string}, género {string}, año {string} y director {string}') do |titulo, imdb_id, genero, anio, director|
  cargar_serie(imdb_id:, titulo:, genero:, anio:, director:)
  expect(last_response.status).to eq 201
  @serie_original = JSON.parse(last_response.body)
end

Dado('que esa serie tiene el capítulo {int} de la temporada {int} con imdb id {string}') do |numero, temporada, imdb_id|
  capitulo = {
    imdb_id:, numero:, temporada:, titulo: "Capítulo #{numero}",
    anio: @serie_original.fetch('anio'),
    directores: @serie_original.fetch('directores')
  }

  post "/series/#{@serie_original.fetch('imdb_id')}/capitulos",
       capitulo.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq 201
  @capitulo_original = JSON.parse(last_response.body)
end

Cuando('corrijo el título de la serie {string} a {string}') do |original, nuevo|
  expect(@serie_original.fetch('titulo')).to eq original

  patch "/series/#{@serie_original.fetch('imdb_id')}",
        { titulo: nuevo }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la serie debería llamarse {string} y conservar sus demás datos') do |titulo|
  expect(last_response.status).to eq 200

  esperado = @serie_original.except('capitulos').merge('titulo' => titulo)
  expect(JSON.parse(last_response.body).except('capitulos')).to eq esperado

  guardada = RepositorioContenidos.new.find(@serie_original.fetch('id'))
  expect(guardada).to have_attributes(atributos_persistidos_de_edicion(esperado))
end

Entonces('debería conservar el capítulo {int} de la temporada {int}') do |numero, temporada|
  expect(JSON.parse(last_response.body).fetch('capitulos')).to eq [@capitulo_original]

  guardada = RepositorioContenidos.new.find(@serie_original.fetch('id'))
  atributos = atributos_persistidos_de_edicion(@capitulo_original).merge(numero:, temporada:)
  expect(guardada.capitulos).to contain_exactly(have_attributes(atributos))
end

def atributos_persistidos_de_edicion(datos)
  datos.transform_keys(&:to_sym).merge(fecha_alta: Date.iso8601(datos.fetch('fecha_alta')))
end

Cuando('corrijo estos datos de la serie {string}:') do |titulo, tabla|
  expect(@serie_original.fetch('titulo')).to eq titulo
  datos = tabla.rows_hash

  @cambios_serie = {
    titulo: datos.fetch('titulo'),
    anio: datos.fetch('anio').to_i,
    generos: datos.fetch('generos').split(';').map(&:strip),
    directores: datos.fetch('directores').split(';').map(&:strip)
  }

  patch "/series/#{@serie_original.fetch('imdb_id')}",
        @cambios_serie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la serie debería tener los datos corregidos') do
  expect(last_response.status).to eq 200

  esperado = @serie_original.except('capitulos').merge(@cambios_serie.transform_keys(&:to_s))
  expect(JSON.parse(last_response.body).except('capitulos')).to eq esperado

  guardada = RepositorioContenidos.new.find(@serie_original.fetch('id'))
  expect(guardada).to have_attributes(atributos_persistidos_de_edicion(esperado))
end

Cuando('corrijo el imdb id de la serie {string} a {string}') do |titulo, nuevo_imdb_id|
  expect(@serie_original.fetch('titulo')).to eq titulo

  patch "/series/#{@serie_original.fetch('imdb_id')}",
        { imdb_id: nuevo_imdb_id }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la serie {string} debería tener el imdb id {string}') do |titulo, imdb_id|
  expect(last_response.status).to eq 200

  esperado = @serie_original.except('capitulos').merge('imdb_id' => imdb_id, 'titulo' => titulo)
  expect(JSON.parse(last_response.body).except('capitulos')).to eq esperado

  repositorio = RepositorioContenidos.new
  expect(repositorio.buscar_por_imdb_id(imdb_id))
    .to have_attributes(atributos_persistidos_de_edicion(esperado))
  expect(repositorio.buscar_por_imdb_id(@serie_original.fetch('imdb_id'))).to be_nil
end

Cuando('cambio los géneros de la serie {string} a {string}') do |titulo, genero|
  expect(@serie_original.fetch('titulo')).to eq titulo

  patch "/series/#{@serie_original.fetch('imdb_id')}",
        { generos: [genero] }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la serie y su capítulo deberían permanecer sin cambios') do
  guardada = RepositorioContenidos.new.find(@serie_original.fetch('id'))

  atributos_serie = atributos_persistidos_de_edicion(@serie_original.except('capitulos'))
  atributos_capitulo = atributos_persistidos_de_edicion(@capitulo_original)

  expect(guardada).to have_attributes(atributos_serie)
  expect(guardada.capitulos).to contain_exactly(have_attributes(atributos_capitulo))
end

Cuando('corrijo el título del capítulo {int} de la temporada {int} de {string} a {string}') do |numero, temporada, serie, titulo|
  expect(@serie_original.fetch('titulo')).to eq serie

  guardada = RepositorioContenidos.new.find(@serie_original.fetch('id'))
  capitulo = guardada.capitulos.find do |actual|
    actual.numero == numero && actual.temporada == temporada
  end
  imdb_id_capitulo = capitulo&.imdb_id || 'tt9999999'

  patch ruta_edicion_capitulo_de_serie(imdb_id_capitulo),
        { titulo: titulo }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('el capítulo {int} de la temporada {int} de {string} debería llamarse {string} y conservar sus demás datos') do |numero, temporada, serie, titulo|
  expect(last_response.status).to eq 200

  esperado = @capitulo_original.merge('titulo' => titulo, 'numero' => numero,
                                      'temporada' => temporada)
  expect(JSON.parse(last_response.body)).to eq esperado

  guardada = RepositorioContenidos.new.find(@serie_original.fetch('id'))
  expect(guardada.titulo).to eq serie
  expect(guardada.capitulos)
    .to contain_exactly(have_attributes(atributos_persistidos_de_edicion(esperado)))
end

def ruta_edicion_capitulo_de_serie(capitulo_imdb_id = @capitulo_original.fetch('imdb_id'))
  serie_imdb_id = @serie_original.fetch('imdb_id')
  "/series/#{serie_imdb_id}/capitulos/#{capitulo_imdb_id}"
end

Cuando('corrijo el imdb id del capítulo {int} de la temporada {int} de {string} a {string}') do |numero, temporada, serie, imdb_id_nuevo|
  expect(@serie_original.fetch('titulo')).to eq serie
  expect(@capitulo_original).to include('numero' => numero, 'temporada' => temporada)

  patch ruta_edicion_capitulo_de_serie,
        { imdb_id: imdb_id_nuevo }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('el capítulo {int} de la temporada {int} de {string} debería tener el imdb id {string}') do |numero, temporada, serie, imdb_id|
  expect(last_response.status).to eq 200

  esperado = @capitulo_original.merge('imdb_id' => imdb_id, 'numero' => numero,
                                      'temporada' => temporada)
  expect(JSON.parse(last_response.body)).to eq esperado

  repositorio = RepositorioContenidos.new
  guardada = repositorio.find(@serie_original.fetch('id'))
  expect(guardada.titulo).to eq serie
  expect(guardada.capitulos)
    .to contain_exactly(have_attributes(atributos_persistidos_de_edicion(esperado)))
  expect(repositorio.buscar_por_imdb_id(@capitulo_original.fetch('imdb_id'))).to be_nil
end

Cuando('intento cambiar el número del capítulo {int} de la temporada {int} de {string} a {int}') do |numero, temporada, serie, nuevo_numero|
  expect(@serie_original.fetch('titulo')).to eq serie
  expect(@capitulo_original).to include('numero' => numero, 'temporada' => temporada)

  patch ruta_edicion_capitulo_de_serie,
        { numero: nuevo_numero }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('intento cambiar la temporada del capítulo {int} de la temporada {int} de {string} a {int}') do |numero, temporada, serie, nueva_temporada|
  expect(@serie_original.fetch('titulo')).to eq serie
  expect(@capitulo_original).to include('numero' => numero, 'temporada' => temporada)

  patch ruta_edicion_capitulo_de_serie,
        { temporada: nueva_temporada }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de temporada no editable') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'La temporada del capítulo no se puede editar')
end

Cuando('corrijo el título de una serie que no existe') do
  imdb_id_inexistente = 'tt0000000'
  expect(RepositorioContenidos.new.buscar_por_imdb_id(imdb_id_inexistente)).to be_nil

  patch "/series/#{imdb_id_inexistente}",
        { titulo: 'Nuevo título' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de capítulo inexistente') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)).to eq('error' => 'El capítulo no existe')
end
