Dado('que {string} con género {string} se cargó el {string}') do |titulo, genero, fecha|
  hoy = Sinatra::Application.settings.proveedor_de_fecha
  Sinatra::Application.set :proveedor_de_fecha, ProveedorDeFechaFija.new(Date.parse(fecha))
  cargar_pelicula(titulo:, genero:)
  expect(last_response.status).to eq 201
  Sinatra::Application.set :proveedor_de_fecha, hoy
end

Cuando('pido las novedades semanales desde la cuenta de Telegram {string}') do |telegram_id|
  get '/novedades/semanales', { telegram_id: }
end

Entonces('debería recibir {string} con género {string}') do |titulo, genero|
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq [{ 'titulo' => titulo, 'generos' => [genero] }]
end
