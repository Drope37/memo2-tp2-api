PUNTAJES_POR_OPINION = { 'Super Like' => [5], 'Like' => [5, 3], 'Dislike' => [5, 5, 1] }.freeze

def fijar_fecha_de_alta(fecha)
  Sinatra::Application.set :proveedor_de_fecha, ProveedorDeFechaFija.new(Date.parse(fecha))
end

def cargar_contenido(tipo, imdb_id, titulo, genero)
  case tipo
  when 'película' then cargar_pelicula(imdb_id:, titulo:, genero:)
  when 'serie' then cargar_serie(imdb_id:, titulo:, genero:, anio: '2008', director: 'Alguien')
  when 'miniserie' then cargar_miniserie(imdb_id:, titulo:, genero:)
  else raise ArgumentError, "Tipo de contenido desconocido: #{tipo}"
  end
end

def cargar_del_genero(tipo, titulo, genero, fecha)
  fijar_fecha_de_alta(fecha)
  imdb_id = format('tt8%06d', imdb_ids.size + 1)
  cargar_contenido(tipo, imdb_id, titulo, genero)
  expect(last_response.status).to eq 201
  imdb_ids[titulo] = imdb_id
end

def votante_nuevo
  @votantes = (@votantes || 0) + 1
  telegram_id = 5000 + @votantes
  usuario = { telegram_id:, email: "votante#{@votantes}@mail.com" }
  post '/usuarios', usuario.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq 201
  RepositorioUsuarios.new.buscar_por_telegram_id(telegram_id)
end

def calificar_como_votante(votante, titulo, puntaje)
  contenido = RepositorioContenidos.new.buscar_por_imdb_id(imdb_ids.fetch(titulo))
  calificacion = Calificacion.new(usuario_id: votante.id, contenido:, puntaje:)
  RepositorioCalificaciones.new.save(calificacion)
end

def relleno(numero = 1)
  titulo = "Relleno #{numero}"
  cargar_del_genero('película', titulo, 'Romance', '2026-11-01') unless imdb_ids.key?(titulo)
  titulo
end

def dar_super_like(titulo)
  calificar_como_votante(votante_nuevo, titulo, 5)
end

def dar_like(titulo)
  votante = votante_nuevo
  calificar_como_votante(votante, relleno, 5)
  calificar_como_votante(votante, titulo, 3)
end

def dar_dislike(titulo)
  votante = votante_nuevo
  calificar_como_votante(votante, relleno(1), 5)
  calificar_como_votante(votante, relleno(2), 5)
  calificar_como_votante(votante, titulo, 1)
end

Dado('que está cargada la {word} {string} del género {string} con fecha de alta {string}') do |tipo, titulo, genero, fecha|
  cargar_del_genero(tipo, titulo, genero, fecha)
end

Dado('que {string} tiene {int} Super Like(s)') do |titulo, cantidad|
  cantidad.times { dar_super_like(titulo) }
end

Dado('que {string} tiene {int} Super Like(s) y {int} Like(s)') do |titulo, super_likes, likes|
  super_likes.times { dar_super_like(titulo) }
  likes.times { dar_like(titulo) }
end

Dado('que {string} tiene {int} Like(s)') do |titulo, cantidad|
  cantidad.times { dar_like(titulo) }
end

Dado('que {string} tiene {int} Super Like(s) y {int} Dislike(s)') do |titulo, super_likes, dislikes|
  super_likes.times { dar_super_like(titulo) }
  dislikes.times { dar_dislike(titulo) }
end

Dado('que {string} no tiene opiniones') do |_titulo|
  # No se guarda ninguna calificación de ese contenido
end

Dado('que está cargada la serie {string} del género {string} con el capítulo {int} de la temporada {int}') do |titulo, genero, numero, temporada|
  cargar_del_genero('serie', titulo, genero, '2026-11-01')
  @serie_imdb_id = imdb_ids[titulo]
  capitulo = datos_de_capitulo_de_serie(numero, temporada)
  enviar_capitulos_de_serie(capitulo)
  expect(last_response.status).to eq 201
  imdb_ids[[titulo, temporada, numero]] = capitulo[:imdb_id]
end

Dado('que está cargada la película {string} del género {string}') do |titulo, genero|
  cargar_del_genero('película', titulo, genero, '2026-11-01')
end

Dado('que Netflix informó que {string} vio el capítulo {int} de la temporada {int} de {string}') do |email, numero, temporada, titulo|
  informar_capitulos_de_serie(email, titulo, temporada, [numero])
end

Cuando('pido una recomendación del género {string} desde la cuenta de Telegram {string}') do |genero, telegram_id|
  get '/recomendaciones', { telegram_id:, genero: }
end

Entonces('debería recibir {string} y {string} en ese orden') do |primero, segundo|
  expect(last_response.status).to eq 200
  titulos = JSON.parse(last_response.body).map { |contenido| contenido['titulo'] }
  expect(titulos).to eq [primero, segundo]
end

Entonces('no debería recibir {string}') do |titulo|
  titulos = JSON.parse(last_response.body).map { |contenido| contenido['titulo'] }
  expect(titulos).not_to include titulo
end

Entonces('debería recibir una lista de recomendaciones vacía') do
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to be_empty
end
