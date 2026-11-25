MENSAJES_DE_USUARIO_NO_REGISTRADO = {
  '/novedades/semanales' => 'La cuenta de Telegram no está registrada',
  '/visualizaciones' => 'El mail no está registrado',
  '/recomendaciones' => 'La cuenta de Telegram no está registrada',
  '/contenidos/informacion' => 'La cuenta de Telegram no está registrada',
  '/lista-para-ver' => 'La cuenta de Telegram no está registrada',
  '/opiniones' => 'El mail no está registrado'
}.freeze

def con_la_fecha(fecha)
  hoy = Sinatra::Application.settings.proveedor_de_fecha
  Sinatra::Application.set :proveedor_de_fecha, ProveedorDeFechaFija.new(Date.parse(fecha))
  yield
ensure
  Sinatra::Application.set :proveedor_de_fecha, hoy
end

def cargar_pelicula_el(fecha, **pelicula)
  imdb_id = imdb_ids[pelicula[:titulo]] ||= format('tt7%06d', imdb_ids.size + 1)
  con_la_fecha(fecha) { cargar_pelicula(imdb_id:, **pelicula) }
  expect(last_response.status).to eq 201
end

def titulos_de_las_novedades(respuesta = last_response)
  expect(respuesta.status).to eq 200
  JSON.parse(respuesta.body).map { |novedad| novedad['titulo'] }
end

Dado('que {string} con género {string} se cargó el {string}') do |titulo, genero, fecha|
  cargar_pelicula_el(fecha, titulo:, genero:)
end

Dado('que {string} se cargó el {string}') do |titulo, fecha|
  cargar_pelicula_el(fecha, titulo:)
end

Dado('que no hay contenidos cargados') do
  # Cada escenario arranca sin contenidos: el After de env.rb vacía la tabla.
end

Cuando('pido las novedades semanales desde la cuenta de Telegram {string}') do |telegram_id|
  get '/novedades/semanales', { telegram_id: }
  @respuestas_de_novedades ||= {}
  @respuestas_de_novedades[telegram_id] = last_response
end

Entonces('debería recibir {string} con género {string}') do |titulo, genero|
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq [
    { 'titulo' => titulo, 'generos' => [genero], 'capitulos_nuevos' => false, 'temporada' => nil }
  ]
end

Entonces('debería recibir {string} y {string}') do |un_titulo, otro_titulo|
  expect(titulos_de_las_novedades).to contain_exactly(un_titulo, otro_titulo)
end

Entonces('debería recibir {string}') do |titulo|
  expect(titulos_de_las_novedades).to eq [titulo]
end

Entonces('debería recibir una lista de novedades vacía') do
  expect(titulos_de_las_novedades).to be_empty
end

Entonces('debería recibir {string} pero no {string}') do |titulo_incluido, titulo_excluido|
  titulos = titulos_de_las_novedades
  expect(titulos).to include(titulo_incluido)
  expect(titulos).not_to include(titulo_excluido)
end

Entonces('debería recibir {string}, {string} y {string} en ese orden') do |primero, segundo, tercero|
  expect(titulos_de_las_novedades).to eq [primero, segundo, tercero]
end

Entonces('las dos cuentas deberían recibir {string}') do |titulo|
  expect(@respuestas_de_novedades.size).to eq 2
  @respuestas_de_novedades.each_value do |respuesta|
    expect(titulos_de_las_novedades(respuesta)).to eq [titulo]
  end
end

Entonces('debería recibir un mensaje de error de usuario no registrado') do
  expect(last_response.status).to eq 403
  error = JSON.parse(last_response.body)['error']
  expect(error).to eq MENSAJES_DE_USUARIO_NO_REGISTRADO.fetch(last_request.path)
end

Dado('que la serie {string} se cargó el {string} con la temporada {int}') do |titulo, fecha, numero_temporada|
  con_la_fecha(fecha) do
    preparar_serie_para_capitulos(titulo)
    enviar_capitulos_de_serie(datos_de_capitulo_de_serie(1, numero_temporada))
    expect(last_response.status).to eq 201
  end
end

Dado('que la temporada {int} de {string} se cargó el {string}') do |numero_temporada, titulo, fecha|
  expect(@serie_titulo).to eq titulo

  con_la_fecha(fecha) do
    enviar_capitulos_de_serie(datos_de_capitulo_de_serie(1, numero_temporada))
    expect(last_response.status).to eq 201
  end
end

def esperar_solo_los_capitulos_nuevos_de(temporada, titulo)
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq [
    { 'titulo' => titulo, 'generos' => ['Ciencia ficción'],
      'capitulos_nuevos' => true, 'temporada' => temporada }
  ]
end

Entonces('debería recibir la temporada {int} de {string}') do |temporada, titulo|
  esperar_solo_los_capitulos_nuevos_de(temporada, titulo)
end

Dado('que la miniserie {string} se cargó el {string} con los capítulos {int} y {int}') do |titulo, fecha, primero, segundo|
  con_la_fecha(fecha) do
    preparar_miniserie_para_capitulos(titulo)
    [primero, segundo].each { |numero| cargar_capitulo_para(numero, titulo) }
  end
  expect(@estados_capitulos).to all(eq 201)
end

Dado('que el capítulo {int} de {string} se cargó el {string}') do |numero, titulo, fecha|
  con_la_fecha(fecha) { cargar_capitulo_para(numero, titulo) }
  expect(last_response.status).to eq 201
end

Entonces('debería recibir los capítulos nuevos de la miniserie {string}') do |titulo|
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq [
    { 'titulo' => titulo, 'generos' => ['Drama'], 'capitulos_nuevos' => true, 'temporada' => nil }
  ]
end

Entonces('debería recibir {string} y la temporada {int} de {string}') do |titulo, temporada, serie|
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to contain_exactly(
    include('titulo' => titulo, 'capitulos_nuevos' => false),
    include('titulo' => serie, 'capitulos_nuevos' => true, 'temporada' => temporada)
  )
end

Entonces('debería recibir la temporada {int} de {string} pero no la serie {string}') do |temporada, titulo, serie|
  expect(last_response.status).to eq 200
  novedades = JSON.parse(last_response.body)
  expect(novedades).to include(
    include('titulo' => titulo, 'capitulos_nuevos' => true, 'temporada' => temporada)
  )
  expect(novedades).not_to include(include('titulo' => serie, 'capitulos_nuevos' => false))
end

Dado('que el capítulo {int} de la temporada {int} de {string} se cargó el {string}') do |numero, temporada, titulo, fecha|
  expect(@serie_titulo).to eq titulo

  con_la_fecha(fecha) { enviar_capitulos_de_serie(datos_de_capitulo_de_serie(numero, temporada)) }
  expect(last_response.status).to eq 201
end

Entonces('debería recibir los capítulos nuevos de la temporada {int} de {string}') do |temporada, titulo|
  esperar_solo_los_capitulos_nuevos_de(temporada, titulo)
end

Entonces('debería recibir la serie {string} pero no la temporada {int} de {string}') do |serie, temporada, titulo|
  expect(last_response.status).to eq 200
  novedades = JSON.parse(last_response.body)
  expect(novedades).to include(include('titulo' => serie, 'capitulos_nuevos' => false))
  expect(novedades).not_to include(
    include('titulo' => titulo, 'capitulos_nuevos' => true, 'temporada' => temporada)
  )
end

Entonces('debería recibir una sola novedad de capítulos nuevos para la temporada {int} de {string}') do |temporada, titulo|
  esperar_solo_los_capitulos_nuevos_de(temporada, titulo)
end
