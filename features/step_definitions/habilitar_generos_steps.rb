Dado('que los géneros habilitados son {string}, {string}, {string} y {string}') do |*generos|
  DB[:generos].delete
  repositorio = RepositorioGeneros.new
  generos.each { |nombre| repositorio.save(nombre) }
end

Cuando('habilito el género {string}') do |nombre|
  post '/generos', { nombre: nombre }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('{string} debería aparecer en los géneros habilitados') do |nombre|
  expect(last_response.status).to eq 201
  expect(JSON.parse(last_response.body)).to eq('nombre' => nombre)

  get '/generos'
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to include(nombre)
end
