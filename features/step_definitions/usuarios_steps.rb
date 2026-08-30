Cuando(/^creo un usuario$/) do
  request_body = { email: 'juan@test.com' }.to_json
  @response = Faraday.post('/usuarios', request_body, { 'Content-Type' => 'application/json' })
end

Entonces(/^se le asigna un id$/) do
  parsed_response = JSON.parse(@response.body)
  id = parsed_response['id']
  expect(id.to_i).to be_positive
end

Cuando(/^que no existen usuario$/) do
  # nada que hacer aqui
end

Cuando(/^consulto los usuarios$/) do
  @response = Faraday.get('/usuarios')
end

Entonces(/^tengo un listado vacio$/) do
  parsed_response = JSON.parse(@response.body)
  expect(parsed_response)
end

Dado('que existe un usuario con email {string}') do |email|
  request_body = { email: }.to_json
  Faraday.post('/usuarios', request_body, { 'Content-Type' => 'application/json' })
end

Cuando('realizo la consulta de usuarios') do
  @response = Faraday.get('/usuarios')
end

Entonces('el usuario con email {string} está en la lista') do |email|
  parsed_response = JSON.parse(@response.body)
  expect(parsed_response).to include(a_hash_including('email' => email))
end
