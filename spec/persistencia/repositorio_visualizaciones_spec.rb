require 'integration_helper'
require 'date'
require_relative '../../dominio/usuario'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_visualizaciones'

describe 'RepositorioVisualizaciones', :integration do
  it 'cuenta las visualizaciones de un usuario sobre un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(visualizacion_de(juan, 'tt0133093'))
    repositorio.save(visualizacion_de(juan, 'tt0133093'))
    repositorio.save(visualizacion_de(juan, 'tt0120338'))

    expect(repositorio.cantidad(usuario_id: juan.id, imdb_id: 'tt0133093')).to eq 2
  end

  it 'sabe que un usuario vio un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(visualizacion_de(juan, 'tt0133093'))

    expect(repositorio.vio?(usuario_id: juan.id, imdb_id: 'tt0133093')).to be true
  end

  it 'sabe que un usuario no vio un contenido aunque haya visto otro' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(visualizacion_de(juan, 'tt0133093'))

    expect(repositorio.vio?(usuario_id: juan.id, imdb_id: 'tt0095016')).to be false
  end

  it 'sabe que un usuario no vio un contenido aunque otro usuario lo haya visto' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    pedro = Usuario.new(telegram_id: 1002, email: 'pedro@mail.com')
    RepositorioUsuarios.new.save(juan)
    RepositorioUsuarios.new.save(pedro)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(visualizacion_de(juan, 'tt0133093'))

    expect(repositorio.vio?(usuario_id: pedro.id, imdb_id: 'tt0133093')).to be false
  end

  it 'devuelve los imdb ids que vío un usuario, sin repetir' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioVisualizaciones.new
    2.times { repositorio.save(visualizacion_de(juan, 'tt0133093')) }

    expect(repositorio.imdb_ids_vistos(usuario_id: juan.id)).to eq ['tt0133093']
  end

  it 'recupera una visualización con su usuario y su contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    visualizacion = visualizacion_de(juan, 'tt0133093')
    RepositorioContenidos.new.save(visualizacion.contenido)
    repositorio = RepositorioVisualizaciones.new
    repositorio.save(visualizacion)

    recuperada = repositorio.find(visualizacion.id)

    expect(recuperada.usuario.email).to eq 'juan@mail.com'
    expect(recuperada.contenido.titulo).to eq 'Película'
  end

  def visualizacion_de(usuario, imdb_id)
    data = ContenidoData.new(imdb_id:, titulo: 'Película', generos: ['Acción'], anio: 1999,
                             directores: ['Wachowski'])
    pelicula = Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
    Visualizacion.new(usuario:, contenido: pelicula)
  end
end
