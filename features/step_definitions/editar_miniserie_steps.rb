Dado('que está cargada la miniserie {string} con imdb id {string}, género {string}, año {string} y director {string}') do |titulo, imdb_id, genero, anio, director|
  cargar_miniserie(imdb_id:, titulo:, genero:, anio:, director:)
  expect(last_response.status).to eq 201
  @miniserie_original = JSON.parse(last_response.body)
end

Dado('que esa miniserie tiene el capítulo {int} con imdb id {string}') do |numero, imdb_id|
  capitulo = {
    imdb_id:, numero:, titulo: "Capítulo #{numero}",
    anio: @miniserie_original.fetch('anio'),
    directores: @miniserie_original.fetch('directores')
  }

  post "/miniseries/#{@miniserie_original.fetch('imdb_id')}/capitulos",
       capitulo.to_json, { 'CONTENT_TYPE' => 'application/json' }

  expect(last_response.status).to eq 201
  @capitulo_original = JSON.parse(last_response.body)
end

Cuando('corrijo el título de la miniserie {string} a {string}') do |original, nuevo|
  expect(@miniserie_original.fetch('titulo')).to eq original

  patch "/miniseries/#{@miniserie_original.fetch('imdb_id')}",
        { titulo: nuevo }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la miniserie debería llamarse {string}') do |titulo|
  expect(last_response.status).to eq 200
  respuesta = JSON.parse(last_response.body)

  expect(respuesta.fetch('titulo')).to eq titulo
  %w[id imdb_id anio generos directores fecha_alta].each do |campo|
    expect(respuesta.fetch(campo)).to eq @miniserie_original.fetch(campo)
  end

  guardada = RepositorioContenidos.new.find(@miniserie_original.fetch('id'))
  expect(guardada.titulo).to eq titulo
end

Entonces('debería conservar el capítulo {int}') do |numero|
  respuesta = JSON.parse(last_response.body)
  expect(respuesta.fetch('capitulos')).to eq [@capitulo_original]

  guardada = RepositorioContenidos.new.find(@miniserie_original.fetch('id'))
  expect(guardada.capitulos.size).to eq 1
  expect(guardada.capitulos.first).to have_attributes(
    id: @capitulo_original.fetch('id'),
    imdb_id: @capitulo_original.fetch('imdb_id'),
    numero:,
    titulo: @capitulo_original.fetch('titulo'),
    temporada: 1,
    fecha_alta: Date.parse(@capitulo_original.fetch('fecha_alta'))
  )
end

Cuando('corrijo estos datos de la miniserie {string}:') do |original, tabla|
  expect(@miniserie_original.fetch('titulo')).to eq original
  datos = tabla.rows_hash

  @cambios_miniserie = {
    titulo: datos.fetch('titulo'),
    anio: datos.fetch('anio').to_i,
    generos: datos.fetch('generos').split(';').map(&:strip),
    directores: datos.fetch('directores').split(';').map(&:strip)
  }

  patch "/miniseries/#{@miniserie_original.fetch('imdb_id')}",
        @cambios_miniserie.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la miniserie debería tener los datos corregidos') do
  expect(last_response.status).to eq 200
  respuesta = JSON.parse(last_response.body)

  @cambios_miniserie.each do |campo, valor|
    expect(respuesta.fetch(campo.to_s)).to eq valor
  end
  %w[id imdb_id fecha_alta].each do |campo|
    expect(respuesta.fetch(campo)).to eq @miniserie_original.fetch(campo)
  end

  guardada = RepositorioContenidos.new.find(@miniserie_original.fetch('id'))
  expect(guardada).to have_attributes(
    @cambios_miniserie.merge(
      id: @miniserie_original.fetch('id'),
      imdb_id: @miniserie_original.fetch('imdb_id'),
      fecha_alta: Date.parse(@miniserie_original.fetch('fecha_alta'))
    )
  )
end

def estado_de_miniserie(imdb_id)
  miniserie = RepositorioContenidos.new.buscar_por_imdb_id(imdb_id)
  campos = %i[id imdb_id titulo generos anio directores fecha_alta]
  campos_capitulo = %i[id imdb_id numero temporada titulo anio directores fecha_alta]

  estado = campos.to_h { |campo| [campo, miniserie.public_send(campo)] }
  estado[:capitulos] = miniserie.capitulos.map do |capitulo|
    campos_capitulo.to_h { |campo| [campo, capitulo.public_send(campo)] }
  end
  estado
end

Cuando('cambio los géneros de la miniserie {string} a {string}') do |titulo, genero|
  expect(@miniserie_original.fetch('titulo')).to eq titulo
  imdb_id = @miniserie_original.fetch('imdb_id')
  @estado_miniserie_antes = estado_de_miniserie(imdb_id)

  patch "/miniseries/#{imdb_id}",
        { generos: [genero] }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la miniserie y su capítulo deberían permanecer sin cambios') do
  imdb_id = @miniserie_original.fetch('imdb_id')
  expect(estado_de_miniserie(imdb_id)).to eq @estado_miniserie_antes
end

Cuando('corrijo el título del capítulo {int} de {string} a {string}') do |numero, miniserie, titulo|
  expect(@miniserie_original.fetch('titulo')).to eq miniserie
  expect(@capitulo_original.fetch('numero')).to eq numero

  patch "/miniseries/#{@miniserie_original.fetch('imdb_id')}/capitulos/" \
        "#{@capitulo_original.fetch('imdb_id')}",
        { titulo: titulo }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('el capítulo {int} de {string} debería llamarse {string}') do |numero, miniserie, titulo|
  expect(last_response.status).to eq 200
  @capitulo_editado = JSON.parse(last_response.body)
  expect(@capitulo_editado).to include('numero' => numero, 'titulo' => titulo)

  guardada = RepositorioContenidos.new.buscar_por_imdb_id(
    @miniserie_original.fetch('imdb_id')
  )
  expect(guardada.titulo).to eq miniserie
  capitulo = guardada.capitulos.find { |actual| actual.id == @capitulo_original.fetch('id') }
  expect(capitulo.titulo).to eq titulo
end

Entonces('el capítulo editado debería conservar sus demás datos') do
  %w[id imdb_id numero anio directores fecha_alta].each do |campo|
    expect(@capitulo_editado.fetch(campo)).to eq @capitulo_original.fetch(campo)
  end
  expect(@capitulo_editado).not_to have_key('temporada')

  miniserie = RepositorioContenidos.new.buscar_por_imdb_id(
    @miniserie_original.fetch('imdb_id')
  )
  capitulo = miniserie.capitulos.find { |actual| actual.id == @capitulo_original.fetch('id') }
  expect(capitulo).to have_attributes(
    imdb_id: @capitulo_original.fetch('imdb_id'),
    numero: @capitulo_original.fetch('numero'),
    temporada: 1,
    anio: @capitulo_original.fetch('anio'),
    directores: @capitulo_original.fetch('directores'),
    fecha_alta: Date.parse(@capitulo_original.fetch('fecha_alta'))
  )
end

Cuando('intento cambiar el número del capítulo {int} de {string} a {int}') do |numero, titulo, nuevo|
  expect(@miniserie_original.fetch('titulo')).to eq titulo
  expect(@capitulo_original.fetch('numero')).to eq numero

  imdb_id = @miniserie_original.fetch('imdb_id')
  @estado_miniserie_antes = estado_de_miniserie(imdb_id)

  patch "/miniseries/#{imdb_id}/capitulos/#{@capitulo_original.fetch('imdb_id')}",
        { numero: nuevo }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de dato no editable') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'El número del capítulo no se puede editar')
end

Cuando('corrijo el imdb id de la miniserie {string} a {string}') do |titulo, nuevo|
  expect(@miniserie_original.fetch('titulo')).to eq titulo

  imdb_id = @miniserie_original.fetch('imdb_id')
  @estado_miniserie_antes = estado_de_miniserie(imdb_id)

  patch "/miniseries/#{@miniserie_original.fetch('imdb_id')}",
        { imdb_id: nuevo }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que {string} vio el único capítulo de esa miniserie') do |email|
  informar_visualizacion(email, @capitulo_original.fetch('imdb_id'))
  expect(last_response.status).to eq 201

  usuario = RepositorioUsuarios.new.buscar_por_email(email)
  pendientes = RepositorioCalificacionesPendientes.new
  expect(pendientes.existe?(usuario_id: usuario.id, imdb_id: @miniserie_original.fetch('imdb_id')))
    .to be true
end

Entonces('la miniserie debería tener el imdb id {string}') do |imdb_id|
  expect(last_response.status).to eq 200
  respuesta = JSON.parse(last_response.body)
  expect(respuesta.except('capitulos')).to eq(@miniserie_original.except('capitulos')
                                                              .merge('imdb_id' => imdb_id))

  repositorio = RepositorioContenidos.new
  expect(repositorio.find(@miniserie_original.fetch('id')).imdb_id).to eq imdb_id
  expect(repositorio.buscar_por_imdb_id(@miniserie_original.fetch('imdb_id'))).to be_nil
end

Entonces('la calificación pendiente de {string} debería quedar asociada al nuevo imdb id') do |email|
  usuario = RepositorioUsuarios.new.buscar_por_email(email)
  pendientes = RepositorioCalificacionesPendientes.new
  imdb_id_nuevo = JSON.parse(last_response.body).fetch('imdb_id')
  expect(pendientes.existe?(usuario_id: usuario.id, imdb_id: imdb_id_nuevo)).to be true
  expect(pendientes.existe?(usuario_id: usuario.id, imdb_id: @miniserie_original.fetch('imdb_id')))
    .to be false
end

Cuando('corrijo el título de una miniserie que no existe') do
  imdb_id_inexistente = 'tt9999999'
  repositorio = RepositorioContenidos.new
  expect(repositorio.buscar_por_imdb_id(imdb_id_inexistente)).to be_nil

  @estado_miniserie_antes = estado_de_miniserie(@miniserie_original.fetch('imdb_id'))

  patch "/miniseries/#{imdb_id_inexistente}",
        { titulo: 'Nuevo título' }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end
