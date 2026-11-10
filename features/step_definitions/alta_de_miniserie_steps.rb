def cargar_miniserie(imdb_id: 'tt7366338', titulo: 'Chernobyl', genero: 'Drama', anio: '2019',
                     director: 'Johan Renck')
  miniserie = {
    imdb_id: imdb_id,
    titulo: titulo,
    generos: [genero],
    anio: anio.to_i,
    directores: [director]
  }

  post '/miniseries', miniserie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una miniserie con imdb id: {string}, título: {string}, género: {string}, año: {string} y director: {string}') do |imdb_id, titulo, genero, anio, director|
  cargar_miniserie(imdb_id: imdb_id, titulo: titulo, genero: genero, anio: anio, director: director)
end

Entonces('la miniserie {string} debería quedar registrada con fecha de alta {string}') do |titulo, fecha_alta|
  expect(last_response.status).to eq 201
  miniserie = JSON.parse(last_response.body)
  expect(miniserie['titulo']).to eq titulo
  expect(miniserie['fecha_alta']).to eq fecha_alta

  miniseries = RepositorioContenidos.new.all
  expect(miniseries.size).to eq 1
  expect(miniseries.first.titulo).to eq titulo
  expect(miniseries.first.fecha_alta).to eq Date.parse(fecha_alta)
end

def cargar_miniserie_sin(campo)
  miniserie = {
    imdb_id: 'tt7366338',
    titulo: 'Chernobyl',
    generos: ['Drama'],
    anio: 2019,
    directores: ['Johan Renck']
  }
  miniserie.delete(campo)

  post '/miniseries', miniserie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una miniserie sin imdb id') do
  cargar_miniserie_sin(:imdb_id)
end

Cuando('cargo una miniserie sin título') do
  cargar_miniserie_sin(:titulo)
end

Cuando('cargo una miniserie sin género') do
  cargar_miniserie_sin(:generos)
end

Cuando('cargo una miniserie sin año') do
  cargar_miniserie_sin(:anio)
end

Cuando('cargo una miniserie sin director') do
  cargar_miniserie_sin(:directores)
end

Entonces('debería recibir un mensaje de error de alta de miniserie') do
  expect(last_response.status).to eq 400

  error = JSON.parse(last_response.body)
  expect(error['error']).to eq(
    'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'
  )
  expect(RepositorioContenidos.new.all).to be_empty
end

Cuando('cargo una miniserie con género: {string}') do |genero|
  cargar_miniserie(genero: genero)
end

Dado('cargo la miniserie {string}') do |titulo|
  cargar_miniserie(titulo: titulo)
  expect(last_response.status).to eq 201
end

Cuando('cargo otra vez la miniserie {string} con los mismos datos') do |titulo|
  cargar_miniserie(titulo: titulo)
end

Entonces('debería recibir un mensaje de error de miniserie duplicada') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq(
    'La miniserie ya se encuentra registrada'
  )
  expect(RepositorioContenidos.new.all.size).to eq 1
end

Cuando('cargo las miniseries {string} y {string} a la vez') do |titulo1, titulo2|
  miniseries = [
    {
      imdb_id: 'tt7366338', titulo: titulo1, generos: ['Drama'],
      anio: 2019, directores: ['Johan Renck']
    },
    {
      imdb_id: 'tt10048342', titulo: titulo2, generos: ['Drama'],
      anio: 2020, directores: ['Scott Frank']
    }
  ]

  post '/miniseries', miniseries.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('las miniseries {string} y {string} deberían quedar registradas') do |titulo1, titulo2|
  expect(last_response.status).to eq 201

  respuesta = JSON.parse(last_response.body)
  expect(respuesta.size).to eq 2
  expect(respuesta.map { |m| m['titulo'] }).to contain_exactly(titulo1, titulo2)
  expect(respuesta.map { |m| m['capitulos'] }).to all(eq([]))

  guardadas = RepositorioContenidos.new.all
  expect(guardadas.size).to eq 2
  expect(guardadas.map(&:titulo)).to contain_exactly(titulo1, titulo2)
end

Cuando('cargo en un mismo lote la miniserie {string}, una miniserie sin título y la miniserie {string}') do |titulo1, titulo3|
  miniseries = [
    {
      imdb_id: 'tt7366338', titulo: titulo1, generos: ['Drama'],
      anio: 2019, directores: ['Johan Renck']
    },
    {
      imdb_id: 'tt0000001', generos: ['Drama'],
      anio: 2020, directores: ['Otro director']
    },
    {
      imdb_id: 'tt10048342', titulo: titulo3, generos: ['Drama'],
      anio: 2020, directores: ['Scott Frank']
    }
  ]

  post '/miniseries', miniseries.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('solo las miniseries {string} y {string} deberían quedar registradas') do |titulo1, titulo3|
  guardadas = RepositorioContenidos.new.all
  expect(guardadas.map(&:titulo)).to contain_exactly(titulo1, titulo3)
end

Entonces('debería informarse un error para la segunda miniserie del lote') do
  expect(last_response.status).to eq 200

  respuesta = JSON.parse(last_response.body)
  expect(respuesta).to be_an(Array)
  expect(respuesta.size).to eq 3

  expect(respuesta[0]['titulo']).to eq 'Chernobyl'
  expect(respuesta[0]['error']).to be_nil

  expect(respuesta[1]).to eq(
    'error' => 'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'
  )

  expect(respuesta[2]['titulo']).to eq 'Gambito de dama'
  expect(respuesta[2]['error']).to be_nil
end

def preparar_miniserie_para_capitulos(titulo)
  cargar_miniserie(titulo: titulo)
  expect(last_response.status).to eq 201

  respuesta = JSON.parse(last_response.body)
  @miniserie_id = respuesta.fetch('id')
  @miniserie_data = respuesta.slice(
    'imdb_id', 'titulo', 'generos', 'anio', 'directores'
  )
  @estados_capitulos = []
end

Dado('que cargué la miniserie {string}') do |titulo|
  preparar_miniserie_para_capitulos(titulo)
end

def datos_de_capitulo(numero)
  datos = {
    1 => { imdb_id: 'tt8162428', titulo: '1:23:45' },
    2 => { imdb_id: 'tt8162429', titulo: 'Capítulo 2' },
    3 => { imdb_id: 'tt8162430', titulo: 'Capítulo 3' }
  }.fetch(numero)

  datos.merge(numero:, anio: 2019, directores: ['Johan Renck'])
end

def cargar_capitulo_para(numero, titulo)
  expect(@miniserie_data['titulo']).to eq titulo

  @capitulo_enviado = datos_de_capitulo(numero)

  pedido = {
    miniserie: @miniserie_data,
    capitulos: @capitulo_enviado
  }

  post '/miniseries/capitulos', pedido.to_json, { 'CONTENT_TYPE' => 'application/json' }
  @estados_capitulos << last_response.status
end

Cuando('cargo el capítulo {int} de {string}') do |numero, miniserie|
  cargar_capitulo_para(numero, miniserie)
end

Entonces('{string} debería tener el capítulo {int} con fecha de alta {string}') do |titulo, numero, fecha_alta|
  expect(last_response.status).to eq 201

  respuesta = JSON.parse(last_response.body)
  expect(respuesta).to include(
    'imdb_id' => @capitulo_enviado[:imdb_id],
    'numero' => numero,
    'titulo' => @capitulo_enviado[:titulo],
    'anio' => @capitulo_enviado[:anio],
    'directores' => @capitulo_enviado[:directores],
    'fecha_alta' => fecha_alta
  )
  expect(respuesta['id']).not_to be_nil
  expect(respuesta).not_to have_key('temporada')

  miniserie = RepositorioContenidos.new.find(@miniserie_id)
  expect(miniserie.titulo).to eq titulo
  expect(miniserie.capitulos.size).to eq 1

  capitulo = miniserie.capitulos.first
  expect(capitulo.numero).to eq numero
  expect(capitulo.imdb_id).to eq @capitulo_enviado[:imdb_id]
  expect(capitulo.fecha_alta).to eq Date.parse(fecha_alta)
  expect(capitulo.temporada).to eq 1
end

Dado('que cargué la miniserie {string} con el capítulo {int}') do |titulo, numero|
  preparar_miniserie_para_capitulos(titulo)
  cargar_capitulo_para(numero, titulo)
  expect(last_response.status).to eq 201
  @imdb_id_inicial = @capitulo_enviado[:imdb_id]
end

Entonces('{string} debería tener los capítulos 1, 2 y 3') do |titulo|
  if @capitulos_enviados
    expect(last_response.status).to eq 201

    respuesta = JSON.parse(last_response.body)
    expect(respuesta).to be_an(Array)
    expect(respuesta.map { |capitulo| capitulo['numero'] }).to eq [1, 2, 3]

    ids_recibidos = respuesta.map { |capitulo| capitulo['imdb_id'] }
    ids_enviados = @capitulos_enviados.map { |capitulo| capitulo[:imdb_id] }
    expect(ids_recibidos).to eq ids_enviados
    expect(respuesta.map { |capitulo| capitulo['id'] }).to all(be_a(Integer))
  else
    expect(@estados_capitulos).to eq [201, 201, 201]
  end

  miniserie = RepositorioContenidos.new.find(@miniserie_id)
  expect(miniserie.titulo).to eq titulo
  expect(miniserie.capitulos.size).to eq 3
  expect(miniserie.capitulos.map(&:numero)).to contain_exactly(1, 2, 3)
  expect(miniserie.capitulos.map(&:titulo)).to contain_exactly('1:23:45', 'Capítulo 2',
                                                               'Capítulo 3')
  expect(miniserie.capitulos.map(&:temporada)).to all(eq(1))
  expect(miniserie.capitulos.map(&:fecha_alta)).to all(eq(Date.new(2026, 11, 10)))
end

Cuando('cargo los capítulos 1, 2 y 3 de {string} a la vez') do |titulo|
  expect(@miniserie_data['titulo']).to eq titulo

  @capitulos_enviados = (1..3).map { |numero| datos_de_capitulo(numero) }
  pedido = {
    miniserie: @miniserie_data,
    capitulos: @capitulos_enviados
  }

  post '/miniseries/capitulos', pedido.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

def cargar_capitulo_sin(numero, campo)
  capitulo = datos_de_capitulo(numero)
  capitulo.delete(campo)

  pedido = { miniserie: @miniserie_data, capitulos: capitulo }
  post '/miniseries/capitulos', pedido.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo el capítulo {int} de {string} sin título') do |numero, titulo|
  expect(@miniserie_data['titulo']).to eq titulo
  cargar_capitulo_sin(numero, :titulo)
end

Cuando('cargo el capítulo {int} de {string} sin director') do |numero, titulo|
  expect(@miniserie_data['titulo']).to eq titulo
  cargar_capitulo_sin(numero, :directores)
end

Cuando('cargo el capítulo {int} de {string} sin imdb id') do |numero, titulo|
  expect(@miniserie_data['titulo']).to eq titulo
  cargar_capitulo_sin(numero, :imdb_id)
end

Entonces('debería recibir un mensaje de error de alta de capítulo') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq(
    'error' => 'Los campos imdb_id, titulo, anio y directores son obligatorios'
  )

  miniserie = RepositorioContenidos.new.find(@miniserie_id)
  expect(miniserie.capitulos).to be_empty
end

def cargar_capitulo_con_imdb_id(numero, titulo, imdb_id)
  expect(@miniserie_data['titulo']).to eq titulo
  capitulo = datos_de_capitulo(numero).merge(imdb_id:)
  pedido = { miniserie: @miniserie_data, capitulos: capitulo }

  post '/miniseries/capitulos', pedido.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que cargué la miniserie {string} con el capítulo {int} de imdb id {string}') do |titulo, numero, imdb_id|
  preparar_miniserie_para_capitulos(titulo)
  cargar_capitulo_con_imdb_id(numero, titulo, imdb_id)
  expect(last_response.status).to eq 201
  @imdb_id_inicial = imdb_id
end

Cuando('cargo el capítulo {int} de {string} con imdb id {string}') do |numero, titulo, imdb_id|
  cargar_capitulo_con_imdb_id(numero, titulo, imdb_id)
end

Entonces('debería recibir un mensaje de error de capítulo duplicado') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq(
    'error' => 'El capítulo ya se encuentra registrado'
  )

  miniserie = RepositorioContenidos.new.find(@miniserie_id)
  expect(miniserie.capitulos.map(&:numero)).to eq [1]
  expect(miniserie.capitulos.map(&:imdb_id)).to eq [@imdb_id_inicial]
end

Cuando('cargo el capítulo {int} de una miniserie con imdb id {string}') do |numero, imdb_id|
  miniserie = {
    imdb_id:,
    titulo: 'Chernobyl',
    generos: ['Drama'],
    anio: 2019,
    directores: ['Johan Renck']
  }
  pedido = { miniserie:, capitulos: datos_de_capitulo(numero) }

  post '/miniseries/capitulos', pedido.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de contenido inexistente') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)).to eq(
    'error' => 'El contenido no existe'
  )
  expect(RepositorioContenidos.new.all).to be_empty
end

Entonces('debería recibir un mensaje de error de capítulo fuera de orden') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq(
    'error' => 'El capítulo está fuera de orden'
  )
end

Entonces('{string} debería tener solo el capítulo {int}') do |titulo, numero|
  miniserie = RepositorioContenidos.new.find(@miniserie_id)

  expect(miniserie.titulo).to eq titulo
  expect(miniserie.capitulos.map(&:numero)).to eq [numero]
end

Cuando('cargo los capítulos 1 y 3 de {string} a la vez') do |titulo|
  expect(@miniserie_data['titulo']).to eq titulo

  @capitulos_enviados = [1, 3].map { |numero| datos_de_capitulo(numero) }
  pedido = { miniserie: @miniserie_data, capitulos: @capitulos_enviados }

  post '/miniseries/capitulos', pedido.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería informarse un error de capítulo fuera de orden para el capítulo {int}') do |numero|
  expect(last_response.status).to eq 200

  resultados = JSON.parse(last_response.body)
  expect(resultados.size).to eq 2
  expect(@capitulos_enviados.map { |capitulo| capitulo[:numero] }).to eq [1, numero]

  expect(resultados[0]).to include(
    'numero' => 1,
    'imdb_id' => @capitulos_enviados[0][:imdb_id]
  )
  expect(resultados[0]['id']).to be_a(Integer)
  expect(resultados[1]).to eq('error' => 'El capítulo está fuera de orden')
end
