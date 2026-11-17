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
