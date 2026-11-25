require 'integration_helper'
require 'rack/test'
require_relative '../../app'

describe 'GET /contenidos/:imdb_id/informacion' do
  include Rack::Test::Methods

  let(:proveedor_de_informacion) { instance_double(ProveedorDeInformacionOmdb) }

  def app = Sinatra::Application

  before do
    @proveedor_original = app.settings.proveedor_de_informacion
    app.set :proveedor_de_informacion, proveedor_de_informacion
    datos = ContenidoData.new(imdb_id: 'tt0054215', titulo: 'Psicosis', generos: ['Drama'],
                              anio: 1960, directores: ['Alfred Hitchcock'])
    psicosis = Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
    RepositorioContenidos.new.save(psicosis)
    post '/usuarios', { telegram_id: 1001, email: 'juan@mail.com' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  end

  after { app.set :proveedor_de_informacion, @proveedor_original }

  it 'responde 404 si OMDb no tiene información del contenido elegido' do
    allow(proveedor_de_informacion).to receive(:informacion_de)
      .with('tt0054215').and_raise(InformacionNoEncontradaError)

    get '/contenidos/tt0054215/informacion', { telegram_id: '1001' }

    expect(last_response.status).to eq 404
    expect(JSON.parse(last_response.body)).to eq('error' => 'No hay información del contenido')
  end
end
