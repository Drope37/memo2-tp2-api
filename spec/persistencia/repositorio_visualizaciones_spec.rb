require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../dominio/visualizacion'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_visualizaciones'

describe 'RepositorioVisualizaciones', :integration do
  it 'cuenta las visualizaciones de un usuario sobre un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(Visualizacion.new(usuario_id: juan.id, imdb_id: 'tt0133093'))
    repositorio.save(Visualizacion.new(usuario_id: juan.id, imdb_id: 'tt0133093'))
    repositorio.save(Visualizacion.new(usuario_id: juan.id, imdb_id: 'tt0120338'))

    expect(repositorio.cantidad(usuario_id: juan.id, imdb_id: 'tt0133093')).to eq 2
  end
end
