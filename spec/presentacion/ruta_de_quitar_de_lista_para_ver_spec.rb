require 'integration_helper'
require 'rack/test'
require 'date'
require_relative '../../app'

describe 'DELETE /lista-para-ver' do
  include Rack::Test::Methods

  def app = Sinatra::Application

  before do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
    RepositorioUsuarios.new.save(juan)
    RepositorioContenidos.new.save(matrix)
    RepositorioContenidosEnLista.new.save(ContenidoEnLista.new(usuario: juan, contenido: matrix))
  end

  it 'responde 200 con el contenido quitado de la lista' do
    delete '/lista-para-ver?telegram_id=1001&titulo=Matrix'

    expect(last_response.status).to eq 200
    expect(JSON.parse(last_response.body))
      .to eq('imdb_id' => 'tt0133093', 'tipo' => 'pelicula', 'titulo' => 'Matrix', 'anio' => 1999)
  end

  it 'responde 200 con el contenido elegido que se quitó de la lista' do
    delete '/lista-para-ver/tt0133093?telegram_id=1001'

    expect(last_response.status).to eq 200
    expect(JSON.parse(last_response.body))
      .to eq('imdb_id' => 'tt0133093', 'tipo' => 'pelicula', 'titulo' => 'Matrix', 'anio' => 1999)
  end

  it 'responde 404 si el contenido elegido no está en la lista' do
    delete '/lista-para-ver/tt0054215?telegram_id=1001'

    expect(last_response.status).to eq 404
    expect(JSON.parse(last_response.body))
      .to eq('error' => 'El contenido no está en la lista para ver')
  end
end
