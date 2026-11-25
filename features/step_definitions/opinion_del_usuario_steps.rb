Dado(/^que Juan calificó diez contenidos con (.*)$/) do |puntajes|
  @puntajes = puntajes.scan(/\d+/).map(&:to_i)
  expect(@puntajes.size).to eq(10)

  @contenidos_calificados = @puntajes.each_with_index.map do |puntaje, index|
    imdb_id = format('tt%07d', index + 1)
    titulo = "Contenido #{index + 1}"

    cargar_pelicula(imdb_id:, titulo:)
    expect(last_response.status).to eq(201)

    informar_visualizacion('juan@mail.com', imdb_id)
    expect(last_response.status).to eq(201)

    imdb_ids[titulo] = imdb_id
    calificar(titulo, puntaje, '1001')
    expect(last_response.status).to eq(201)

    {imdb_id:, puntaje:}
  end
end

Cuando('Netflix consulta qué opinión corresponde a cada puntaje de Juan') do
  @respuestas = @contenidos_calificados.map do |contenido|
    get '/opiniones', { email: 'juan@mail.com', imdb_id: contenido[:imdb_id] }

    {imdb_id: contenido[:imdb_id], puntaje: contenido[:puntaje], status: last_response.status,
     body: last_response.body}
  end
end

Entonces(/^(\d+) debería ser (Super Like|Like|Dislike)$/) do |puntaje, opinion|
  respuestas = @respuestas.select { |respuesta| respuesta[:puntaje] == puntaje.to_i }
  expect(respuestas).not_to be_empty

  respuestas.each do |respuesta|
    expect(respuesta[:status]).to eq 200
    expect(JSON.parse(respuesta[:body])).to eq(
      'email' => 'juan@mail.com',
      'imdb_id' => respuesta[:imdb_id],
      'opinion' => opinion
    )
  end
end

Entonces(/^(\d+) y (\d+) deberían ser (Super Like|Like|Dislike)$/) do |primer_puntaje, segundo_puntaje, opinion|
  [primer_puntaje.to_i, segundo_puntaje.to_i].each do |puntaje|
    respuestas = @respuestas.select { |respuesta| respuesta[:puntaje] == puntaje }
    expect(respuestas).not_to be_empty

    respuestas.each do |respuesta|
      expect(respuesta[:status]).to eq 200
      expect(JSON.parse(respuesta[:body])).to eq(
        'email' => 'juan@mail.com',
        'imdb_id' => respuesta[:imdb_id],
        'opinion' => opinion
      )
    end
  end
end

Dado('que Juan calificó {string} con {int}') do |titulo, puntaje|
  imdb_id = 'tt0133093'
  cargar_pelicula(imdb_id:, titulo:)
  expect(last_response.status).to eq(201)

  imdb_ids[titulo] = imdb_id
  informar_visualizacion('juan@mail.com', imdb_id)
  expect(last_response.status).to eq(201)

  calificar(titulo, puntaje, '1001')
  expect(last_response.status).to eq(201)
end

Dado(/^que Juan calificó otros nueve contenidos con (.*)$/) do |calificaciones|
  puntajes = calificaciones.scan(/\d+/).map(&:to_i)
  expect(puntajes.size).to eq(9)

  puntajes.each_with_index do |puntaje, index|
    imdb_id = format('tt%07d', index + 1)
    titulo = "Contenido #{index + 1}"

    cargar_pelicula(imdb_id:, titulo:)
    expect(last_response.status).to eq(201)

    imdb_ids[titulo] = imdb_id
    informar_visualizacion('juan@mail.com', imdb_id)
    expect(last_response.status).to eq(201)

    calificar(titulo, puntaje, '1001')
    expect(last_response.status).to eq(201)
  end
end

Cuando('Netflix consulta la opinión de Juan sobre {string}') do |titulo|
  @imdb_id_consultado = imdb_ids.fetch(titulo)
  get '/opiniones', { email: 'juan@mail.com', imdb_id: @imdb_id_consultado }
end

Entonces(/^la opinión debería ser (Super Like|Like|Dislike|Sin definir)$/) do |opinion|
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq(
    'email' => 'juan@mail.com',
    'imdb_id' => @imdb_id_consultado,
    'opinion' => opinion
  )
end

Dado('que Juan no calificó {string}') do |titulo|
  imdb_id = 'tt0120338'
  cargar_pelicula(imdb_id:, titulo:, genero: 'Romance', anio: '1997',
                  director: 'James Cameron')
  expect(last_response.status).to eq 201
  imdb_ids[titulo] = imdb_id
end

def cargar_pelicula_adicional(numero)
  imdb_id = format('tt%07d', numero)
  titulo = "Contenido #{numero}"

  cargar_pelicula(imdb_id:, titulo:)
  expect(last_response.status).to eq 201
  imdb_ids[titulo] = imdb_id

  [titulo, imdb_id]
end

def calificar_pelicula_adicional(numero, puntaje)
  titulo, imdb_id = cargar_pelicula_adicional(numero)

  informar_visualizacion('juan@mail.com', imdb_id)
  expect(last_response.status).to eq 201

  calificar(titulo, puntaje, '1001')
  expect(last_response.status).to eq 201
end

def verificar_opinion_de(titulo, opinion, email: 'juan@mail.com')
  imdb_id = imdb_ids.fetch(titulo)
  get '/opiniones', { email:, imdb_id: }

  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq(
    'email' => email,
    'imdb_id' => imdb_id,
    'opinion' => opinion
  )
end

Dado(/^que Juan calificó (?:otros cuatro contenidos|cuatro películas) con (.*)$/) do |calificaciones|
  puntajes = calificaciones.scan(/\d+/).map(&:to_i)
  expect(puntajes.size).to eq 4

  puntajes.each_with_index do |puntaje, index|
    calificar_pelicula_adicional(index + 1, puntaje)
  end
end

Dado('que la opinión de Juan sobre {string} es Like') do |titulo|
  verificar_opinion_de(titulo, 'Like')
end

Cuando('Juan califica cinco contenidos más con {int}') do |puntaje|
  (5..9).each do |numero|
    calificar_pelicula_adicional(numero, puntaje)
  end
end

Entonces('la opinión de Juan sobre {string} debería ser Super Like') do |titulo|
  verificar_opinion_de(titulo, 'Super Like')
end

Dado(/^que Juan calificó (tres|cinco) contenidos con (.*)$/) do |cantidad_texto, calificaciones|
  cantidad = { 'tres' => 3, 'cinco' => 5 }.fetch(cantidad_texto)
  puntajes = calificaciones.scan(/\d+/).map(&:to_i)
  puntajes = Array.new(cantidad, puntajes.first) if puntajes.size == 1
  expect(puntajes.size).to eq cantidad

  @contenidos_calificados = puntajes.each_with_index.map do |puntaje, index|
    numero = index + 1
    calificar_pelicula_adicional(numero, puntaje)
    { imdb_id: imdb_ids.fetch("Contenido #{numero}"), puntaje: }
  end
end

Dado(/^que Juan calificó la miniserie "([^"]*)"(?: con (\d+))?$/) do |titulo, puntaje|
  imdb_id = 'tt7366338'
  cargar_miniserie(imdb_id:, titulo:)
  expect(last_response.status).to eq(201)
  imdb_ids[titulo] = imdb_id

  capitulo = datos_de_capitulo(1)
  post "/miniseries/#{imdb_id}/capitulos", capitulo.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq(201)

  informar_visualizacion('juan@mail.com', capitulo.fetch(:imdb_id))
  expect(last_response.status).to eq(201)

  calificar(titulo, (puntaje || 5).to_i, '1001')
  expect(last_response.status).to eq(201)
end

Cuando('Netflix consulta la opinión de {string} sobre {string}') do |email, imdb_id|
  get '/opiniones', { email:, imdb_id: }
end

Cuando('Netflix consulta la opinión sobre {string} sin el mail') do |imdb_id|
  get '/opiniones', { imdb_id: }
end

Cuando('Netflix consulta la opinión de {string} sin el imdb id') do |email|
  get '/opiniones', { email: }
end

Entonces('debería recibir un mensaje de error de imdb id requerido') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq('error' => 'El imdb id es obligatorio')
end
