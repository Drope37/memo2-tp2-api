require 'integration_helper'
require 'date'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/calificacion'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_calificaciones'
require_relative '../../persistencia/repositorio_contenidos'

describe 'RepositorioCalificaciones', :integration do
  let(:repositorio) { RepositorioCalificaciones.new }
  let(:juan) { usuario(1001, 'juan@mail.com') }
  let(:pedro) { usuario(1002, 'pedro@mail.com') }
  let(:matrix) { pelicula('tt0133093', 'Matrix') }
  let(:titanic) { pelicula('tt0120338', 'Titanic') }

  def usuario(telegram_id, email)
    RepositorioUsuarios.new.save(Usuario.new(telegram_id:, email:))
  end

  def pelicula(imdb_id, titulo)
    data = ContenidoData.new(imdb_id:, titulo:, generos: ['Acción'], anio: 1999,
                             directores: ['Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end

  it 'devuelve el puntaje que un usuario le dio a un contenido' do
    repositorio.save(Calificacion.new(usuario: juan, contenido: matrix, puntaje: 4))

    expect(repositorio.puntaje_de(usuario_id: juan.id, imdb_id: 'tt0133093')).to eq 4
  end
  it 'sabe que un usuario ya calificó un contenido' do
    repositorio.save(Calificacion.new(usuario: juan, contenido: matrix, puntaje: 4))

    expect(repositorio.calificada?(usuario_id: juan.id, imdb_id: 'tt0133093')).to be true
  end

  it 'sabe que un usuario no calificó un contenido aunque haya calificado otro' do
    repositorio.save(Calificacion.new(usuario: juan, contenido: matrix, puntaje: 4))

    expect(repositorio.calificada?(usuario_id: juan.id, imdb_id: 'tt0095016')).to be false
  end

  it 'sabe que un usuario no calificó un contenido aunque otro usuario lo haya calificado' do
    repositorio.save(Calificacion.new(usuario: juan, contenido: matrix, puntaje: 4))

    expect(repositorio.calificada?(usuario_id: pedro.id, imdb_id: 'tt0133093')).to be false
  end

  it 'devuelve solamente los puntajes del usuario indicado' do
    repositorio.save(Calificacion.new(usuario: juan, contenido: matrix, puntaje: 5))
    repositorio.save(Calificacion.new(usuario: juan, contenido: titanic, puntaje: 4))
    repositorio.save(Calificacion.new(usuario: pedro, contenido: matrix, puntaje: 1))

    expect(repositorio.puntajes_de(usuario_id: juan.id)).to contain_exactly(5, 4)
  end

  it 'trae todos los puntajes solo de quienes calificaron alguno de los contenidos pedidos' do
    repositorio.save(Calificacion.new(usuario: juan, contenido: matrix, puntaje: 4))
    repositorio.save(Calificacion.new(usuario: juan, contenido: titanic, puntaje: 3))
    repositorio.save(Calificacion.new(usuario: pedro, contenido: titanic, puntaje: 5))

    expect(repositorio.puntajes_de_quienes_calificaron(['tt0133093']))
      .to eq(juan.id => { 'tt0133093' => 4, 'tt0120338' => 3 })
  end

  it 'trae las calificaciones completas de quienes calificaron alguno de los contenidos pedidos' do
    [matrix, titanic].each { |pelicula| RepositorioContenidos.new.save(pelicula) }
    repositorio.save(Calificacion.new(usuario: juan, contenido: matrix, puntaje: 4))
    repositorio.save(Calificacion.new(usuario: juan, contenido: titanic, puntaje: 3))
    repositorio.save(Calificacion.new(usuario: pedro, contenido: titanic, puntaje: 5))

    calificaciones = repositorio.de_quienes_calificaron(['tt0133093'])

    resumen = calificaciones.map do |calificacion|
      [calificacion.usuario.email, calificacion.titulo, calificacion.puntaje]
    end

    expect(resumen).to contain_exactly(['juan@mail.com', 'Matrix', 4],
                                       ['juan@mail.com', 'Titanic', 3])
  end

  it 'trae las calificaciones completas de un usuario' do
    [matrix, titanic].each { |pelicula| RepositorioContenidos.new.save(pelicula) }
    repositorio.save(Calificacion.new(usuario: juan, contenido: matrix, puntaje: 4))
    repositorio.save(Calificacion.new(usuario: pedro, contenido: titanic, puntaje: 5))

    expect(repositorio.de_usuario(juan).map(&:titulo)).to eq ['Matrix']
  end

  it 'recupera una calificación con su usuario y su contenido' do
    RepositorioContenidos.new.save(matrix)
    calificacion = Calificacion.new(usuario: juan, contenido: matrix, puntaje: 4)
    repositorio.save(calificacion)

    recuperada = repositorio.find(calificacion.id)

    expect(recuperada.usuario.email).to eq 'juan@mail.com'
    expect(recuperada).to have_attributes(titulo: 'Matrix', puntaje: 4)
  end
end
