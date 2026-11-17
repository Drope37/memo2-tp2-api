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

  it 'sabe que un usuario vio un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(Visualizacion.new(usuario_id: juan.id, imdb_id: 'tt0133093'))

    expect(repositorio.vio?(usuario_id: juan.id, imdb_id: 'tt0133093')).to be true
  end

  it 'sabe que un usuario no vio un contenido aunque haya visto otro' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(Visualizacion.new(usuario_id: juan.id, imdb_id: 'tt0133093'))

    expect(repositorio.vio?(usuario_id: juan.id, imdb_id: 'tt0095016')).to be false
  end

  it 'sabe que un usuario no vio un contenido aunque otro usuario lo haya visto' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    pedro = Usuario.new(telegram_id: 1002, email: 'pedro@mail.com')
    RepositorioUsuarios.new.save(juan)
    RepositorioUsuarios.new.save(pedro)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(Visualizacion.new(usuario_id: juan.id, imdb_id: 'tt0133093'))

    expect(repositorio.vio?(usuario_id: pedro.id, imdb_id: 'tt0133093')).to be false
  end

  it 'devuelve los imdb ids que vío un usuario, sin repetir' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioVisualizaciones.new
    2.times { repositorio.save(Visualizacion.new(usuario_id: juan.id, imdb_id: 'tt0133093')) }

    expect(repositorio.imdb_ids_vistos(usuario_id: juan.id)).to eq ['tt0133093']
  end
end
