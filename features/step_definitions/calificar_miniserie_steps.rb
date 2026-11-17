Dado('que está cargada la miniserie {string} con los capítulos 1, 2, 3, 4 y 5') do |titulo|
  imdb_id = 'tt7366338'
  cargar_miniserie(imdb_id:, titulo:)
  expect(last_response.status).to eq(201)
  imdb_ids[titulo] = imdb_id

  (1..5).each do |numero|
    capitulo_imdb_id = format('tt%07d', 8_162_427 + numero)
    capitulo = {
      imdb_id: capitulo_imdb_id,
      titulo: "Capítulo #{numero}",
      numero: numero,
      anio: 2019,
      directores: ['Johan Renck']
    }

    post "/miniseries/#{imdb_id}/capitulos", capitulo.to_json, { 'CONTENT_TYPE' => 'application/json' }
    expect(last_response.status).to eq(201)
    imdb_ids["capítulo #{numero} de #{titulo}"] = capitulo_imdb_id
  end
end

Dado('que Netflix informó que {string} vio los capítulos 1, 2, 3 y 4 de {string}') do |email, titulo|
  (1..4).each do |numero|
    informar_visualizacion(email, imdb_id_del_capitulo(numero, titulo))
    expect(last_response.status).to eq(201)
  end
end

Cuando('Netflix informa que {string} vio el capítulo {int} de {string}') do |email, numero, titulo|
  informar_visualizacion(email, imdb_id_del_capitulo(numero, titulo))
  expect(last_response.status).to eq(201)
end

Cuando('Netflix informa que {string} vio los capítulos 1, 2, 3 y 4 de {string}') do |email, titulo|
  (1..4).each do |numero|
    informar_visualizacion(email, imdb_id_del_capitulo(numero, titulo))
    expect(last_response.status).to eq 201
  end
end

Dado('que Netflix informó que {string} vio el capítulo {int} de {string}') do |email, numero, titulo|
  informar_visualizacion(email, imdb_id_del_capitulo(numero, titulo))
  expect(last_response.status).to eq 201
end

Dado('que Netflix informó que {string} vio los capítulos 1, 2, 3, 4 y 5 de {string}') do |email, titulo|
  (1..5).each do |numero|
    informar_visualizacion(email, imdb_id_del_capitulo(numero, titulo))
    expect(last_response.status).to eq 201
  end
end

Cuando('Netflix carga el capítulo {int} de {string}') do |numero, titulo|
  capitulo = {
    imdb_id: format('tt%07d', 8_162_427 + numero),
    titulo: "Capítulo #{numero}",
    numero: numero,
    anio: 2019,
    directores: ['Johan Renck']
  }

  post "/miniseries/#{imdb_ids.fetch(titulo)}/capitulos",
       capitulo.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq 201
end
