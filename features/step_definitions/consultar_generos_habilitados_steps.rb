Cuando('consulto los géneros habilitados') do
  get('/generos')
end

Entonces('debería recibir {string}, {string}, {string} y {string}') do |*generos|
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to contain_exactly(*generos)
end
