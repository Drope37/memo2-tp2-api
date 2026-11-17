Dado('que está cargada la serie {string} con los capítulos 1, 2 y 3 de la temporada 1 y los capítulos 1 y 2 de la temporada 2') do |titulo|
  preparar_serie_para_capitulos(titulo)
  imdb_ids[titulo] = @serie_imdb_id

  { 1 => 3, 2 => 2 }.each do |temporada, cantidad_de_capitulos|
    (1..cantidad_de_capitulos).each do |numero|
      capitulo = datos_de_capitulo_de_serie(numero, temporada)
      enviar_capitulos_de_serie(capitulo)
      expect(last_response.status).to eq(201)
      imdb_ids[[titulo, temporada, numero]] = capitulo[:imdb_id]
    end
  end
end

def informar_capitulos_de_serie(email, titulo, temporada, numeros)
  numeros.each do |numero|
    informar_visualizacion(email, imdb_ids.fetch([titulo, temporada, numero]))
    expect(last_response.status).to eq(201)
  end
end

Dado('que Netflix informó que {string} vio los capítulos 1 y 2 de la temporada 1 de {string}') do |email, titulo|
  informar_capitulos_de_serie(email, titulo, 1, 1..2)
end

Cuando('Netflix informa que {string} vio el capítulo {int} de la temporada {int} de {string}') do |email, numero, temporada, titulo|
  informar_visualizacion(email, imdb_ids.fetch([titulo, temporada, numero]))
  expect(last_response.status).to eq(201)
end

Cuando('Netflix informa que {string} vio los capítulos 1 y 2 de la temporada {int} de {string}') do |email, temporada, titulo|
  informar_capitulos_de_serie(email, titulo, temporada, 1..2)
end

Dado('que Netflix informó que {string} vio los capítulos 1, 2 y 3 de la temporada 1 de {string}') do |email, titulo|
  informar_capitulos_de_serie(email, titulo, 1, 1..3)
end
