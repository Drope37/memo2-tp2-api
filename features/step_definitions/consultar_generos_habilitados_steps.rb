Cuando('consulto los géneros habilitados') do
  get ('/generos')
end

Entonces('debería recibir {string}, {string}, {string} y {string}') do |genero1, genero2, genero3, genero4|
  expect(last_response.status).to eq(200)
  generos = JSON.parse(last_response.body)
  expect(generos).to include(genero1, genero2, genero3, genero4)
end