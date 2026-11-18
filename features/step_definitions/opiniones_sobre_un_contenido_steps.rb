Dado(/^que Juan calificó "([^"]*)" y para él es (Super Like)$/) do |titulo, opinion|
  informar_visualizacion('juan@mail.com', imdb_ids.fetch(titulo))
  expect(last_response.status).to eq 201
  calificar(titulo, 5, '1001')
  expect(last_response.status).to eq 201
  verificar_opinion_de(titulo, opinion)
end

Cuando('Netflix consulta las opiniones sobre {string}') do |titulo|
  get "/contenidos/#{imdb_ids.fetch(titulo)}/opiniones"
end

Entonces('debería ver {string}') do |opinion|
  expect(last_response.status).to eq 200
  expect(opiniones_recibidas).to eq [opinion]
end

def opiniones_recibidas
  JSON.parse(last_response.body).map { |opinion| "#{opinion['email']}: #{opinion['opinion']}" }
end
