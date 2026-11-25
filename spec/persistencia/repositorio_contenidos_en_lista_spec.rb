require 'integration_helper'
require 'date'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/contenido_en_lista'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_contenidos_en_lista'

describe 'RepositorioContenidosEnLista', :integration do
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com') }
  let(:matrix) do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
  end

  it 'devuelve los contenidos de la lista de un usuario' do
    RepositorioUsuarios.new.save(juan)
    RepositorioContenidos.new.save(matrix)
    repositorio = RepositorioContenidosEnLista.new

    repositorio.save(ContenidoEnLista.new(usuario: juan, contenido: matrix))

    expect(repositorio.contenidos_de(usuario_id: juan.id).map(&:imdb_id)).to eq ['tt0133093']
  end

  it 'sabe si un contenido ya está en la lista de un usuario' do
    RepositorioUsuarios.new.save(juan)
    RepositorioContenidos.new.save(matrix)
    repositorio = RepositorioContenidosEnLista.new
    repositorio.save(ContenidoEnLista.new(usuario: juan, contenido: matrix))

    expect(repositorio.en_lista?(usuario_id: juan.id, imdb_id: 'tt0133093')).to be true
    expect(repositorio.en_lista?(usuario_id: juan.id, imdb_id: 'tt5753856')).to be false
  end

  it 'borra el contenido de la lista del usuario sin tocar el resto de las listas' do
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com')
    datos = ContenidoData.new(imdb_id: 'tt0172495', titulo: 'Gladiator', generos: ['Acción'],
                              anio: 2000, directores: ['Ridley Scott'])
    gladiator = Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
    [juan, ana].each { |usuario| RepositorioUsuarios.new.save(usuario) }
    [matrix, gladiator].each { |contenido| RepositorioContenidos.new.save(contenido) }
    repositorio = RepositorioContenidosEnLista.new
    [[juan, matrix], [juan, gladiator], [ana, matrix]].each do |usuario, contenido|
      repositorio.save(ContenidoEnLista.new(usuario:, contenido:))
    end

    repositorio.borrar(usuario_id: juan.id, imdb_id: 'tt0133093')

    expect(repositorio.contenidos_de(usuario_id: juan.id).map(&:imdb_id)).to eq ['tt0172495']
    expect(repositorio.contenidos_de(usuario_id: ana.id).map(&:imdb_id)).to eq ['tt0133093']
  end
end
