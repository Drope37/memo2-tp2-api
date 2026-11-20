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

Cuando('corrijo los datos de {string} con título {string}, año {string}, géneros {string} y {string}, y directores {string} y {string}') do |titulo_original, titulo_nuevo, anio, genero1, genero2, director1, director2|
  expect(@pelicula_original.fetch('titulo')).to eq titulo_original

  cambios = {
    titulo: titulo_nuevo,
    anio: anio.to_i,
    generos: [genero1, genero2],
    directores: [director1, director2]
  }
  patch "/peliculas/#{@pelicula_original.fetch('imdb_id')}",
        cambios.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la película con imdb id {string} debería quedar con título {string}, año {string}, géneros {string} y {string}, y directores {string} y {string}') do |imdb_id, titulo, anio, genero1, genero2, director1, director2|
  expect(last_response.status).to eq 200

  respuesta = JSON.parse(last_response.body)
  expect(respuesta).to include(
    'id' => @pelicula_original.fetch('id'),
    'imdb_id' => imdb_id,
    'titulo' => titulo,
    'anio' => anio.to_i,
    'generos' => [genero1, genero2],
    'directores' => [director1, director2],
    'fecha_alta' => @pelicula_original.fetch('fecha_alta')
  )

  guardada = RepositorioContenidos.new.buscar_por_imdb_id(imdb_id)
  expect(guardada).to have_attributes(
    id: @pelicula_original.fetch('id'),
    titulo:,
    anio: anio.to_i,
    generos: [genero1, genero2],
    directores: [director1, director2],
    fecha_alta: Date.parse(@pelicula_original.fetch('fecha_alta'))
  )
end
