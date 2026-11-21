Dado('que está cargada la película {string} con imdb id {string}, género {string}, año {string} y director {string}') do |titulo, imdb_id, genero, anio, director|
  cargar_pelicula(imdb_id:, titulo:, genero:, anio:, director:)
  expect(last_response.status).to eq 201
  @pelicula_original = JSON.parse(last_response.body)
end

Cuando('corrijo el título de {string} a {string}') do |titulo_original, titulo_nuevo|
  expect(@pelicula_original.fetch('titulo')).to eq titulo_original

  patch "/peliculas/#{@pelicula_original.fetch('imdb_id')}",
        { titulo: titulo_nuevo }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la película con imdb id {string} debería llamarse {string}') do |imdb_id, titulo|
  expect(last_response.status).to eq 200

  respuesta = JSON.parse(last_response.body)
  expect(respuesta['imdb_id']).to eq imdb_id
  expect(respuesta['titulo']).to eq titulo

  guardada = RepositorioContenidos.new.buscar_por_imdb_id(imdb_id)
  expect(guardada.titulo).to eq titulo
end

Entonces('debería conservar su año, sus géneros, sus directores y su fecha de alta') do
  respuesta = JSON.parse(last_response.body)

  %w[id imdb_id anio generos directores fecha_alta].each do |campo|
    expect(respuesta.fetch(campo)).to eq @pelicula_original.fetch(campo)
  end

  guardada = RepositorioContenidos.new.buscar_por_imdb_id(respuesta.fetch('imdb_id'))
  expect(guardada).to have_attributes(
    id: @pelicula_original.fetch('id'),
    anio: @pelicula_original.fetch('anio'),
    generos: @pelicula_original.fetch('generos'),
    directores: @pelicula_original.fetch('directores'),
    fecha_alta: Date.parse(@pelicula_original.fetch('fecha_alta'))
  )
end

Cuando('corrijo los datos de {string} con título {string}, año {string}, género {string}, y director {string}') do |titulo_original, titulo_nuevo, anio, genero, director|
  expect(@pelicula_original.fetch('titulo')).to eq titulo_original

  cambios = {
    titulo: titulo_nuevo,
    anio: anio.to_i,
    generos: [genero],
    directores: [director]
  }
  patch "/peliculas/#{@pelicula_original.fetch('imdb_id')}",
        cambios.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la película con imdb id {string} debería quedar con título {string}, año {string}, género {string}, y director {string}') do |imdb_id, titulo, anio, genero, director|
  expect(last_response.status).to eq 200

  respuesta = JSON.parse(last_response.body)
  expect(respuesta).to include(
    'id' => @pelicula_original.fetch('id'),
    'imdb_id' => imdb_id,
    'titulo' => titulo,
    'anio' => anio.to_i,
    'generos' => [genero],
    'directores' => [director],
    'fecha_alta' => @pelicula_original.fetch('fecha_alta')
  )

  guardada = RepositorioContenidos.new.buscar_por_imdb_id(imdb_id)
  expect(guardada).to have_attributes(
    id: @pelicula_original.fetch('id'),
    titulo: titulo,
    anio: anio.to_i,
    generos: [genero],
    directores: [director],
    fecha_alta: Date.parse(@pelicula_original.fetch('fecha_alta'))
  )
end

Cuando('corrijo el imdb id de {string} a {string}') do |titulo_original, imdb_id_nuevo|
  expect(@pelicula_original.fetch('titulo')).to eq titulo_original
  @contenidos_antes = DB[:contenidos].order(:id).all

  patch "/peliculas/#{@pelicula_original.fetch('imdb_id')}",
        { imdb_id: imdb_id_nuevo }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la película {string} debería tener el imdb id {string}') do |titulo, imdb_id|
  expect(last_response.status).to eq 200
  expect(@pelicula_original.fetch('titulo')).to eq titulo

  respuesta = JSON.parse(last_response.body)
  %w[id titulo anio generos directores fecha_alta].each do |campo|
    expect(respuesta.fetch(campo)).to eq @pelicula_original.fetch(campo)
  end
  expect(respuesta.fetch('imdb_id')).to eq imdb_id

  repositorio = RepositorioContenidos.new
  guardada = repositorio.buscar_por_imdb_id(imdb_id)
  expect(guardada).to have_attributes(
    id: @pelicula_original.fetch('id'),
    imdb_id:,
    titulo:,
    anio: @pelicula_original.fetch('anio'),
    generos: @pelicula_original.fetch('generos'),
    directores: @pelicula_original.fetch('directores'),
    fecha_alta: Date.parse(@pelicula_original.fetch('fecha_alta'))
  )
  expect(repositorio.buscar_por_imdb_id(@pelicula_original.fetch('imdb_id'))).to be_nil
end

Entonces('el catálogo debería quedar igual que antes de editar') do
  expect(DB[:contenidos].order(:id).all).to eq @contenidos_antes
end

Cuando('cambio los géneros de {string} a {string} y {string}') do |titulo, genero1, genero2|
  expect(@pelicula_original.fetch('titulo')).to eq titulo

  patch "/peliculas/#{@pelicula_original.fetch('imdb_id')}",
        { generos: [genero1, genero2] }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la película {string} debería tener los géneros {string} y {string}') do |titulo, genero1, genero2|
  expect(last_response.status).to eq 200

  respuesta = JSON.parse(last_response.body)
  expect(respuesta.fetch('generos')).to eq [genero1, genero2]
  %w[id imdb_id titulo anio directores fecha_alta].each do |campo|
    expect(respuesta.fetch(campo)).to eq @pelicula_original.fetch(campo)
  end

  guardada = RepositorioContenidos.new.buscar_por_imdb_id(respuesta.fetch('imdb_id'))
  expect(guardada).to have_attributes(
    id: @pelicula_original.fetch('id'),
    imdb_id: @pelicula_original.fetch('imdb_id'),
    titulo:,
    anio: @pelicula_original.fetch('anio'),
    generos: [genero1, genero2],
    directores: @pelicula_original.fetch('directores'),
    fecha_alta: Date.parse(@pelicula_original.fetch('fecha_alta'))
  )
end

Cuando('cambio los géneros de {string} a {string}') do |titulo, genero|
  expect(@pelicula_original.fetch('titulo')).to eq titulo
  @contenidos_antes = DB[:contenidos].order(:id).all

  patch "/peliculas/#{@pelicula_original.fetch('imdb_id')}",
        { generos: [genero] }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('dejo vacío el título de {string}') do |titulo|
  expect(@pelicula_original.fetch('titulo')).to eq titulo
  @contenidos_antes = DB[:contenidos].order(:id).all

  patch "/peliculas/#{@pelicula_original.fetch('imdb_id')}",
        { titulo: '' }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de campo vacío') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to include(
    'error' => 'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'
  )
end

Cuando('corrijo el título de una película que no existe') do
  imdb_id_inexistente = 'tt9999999'
  expect(RepositorioContenidos.new.buscar_por_imdb_id(imdb_id_inexistente)).to be_nil
  @contenidos_antes = DB[:contenidos].order(:id).all

  patch "/peliculas/#{imdb_id_inexistente}",
        { titulo: 'Nuevo título' }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end
