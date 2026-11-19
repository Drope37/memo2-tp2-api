require 'integration_helper'
require 'date'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/calificacion'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_calificaciones'

describe 'RepositorioCalificaciones', :integration do
  it 'devuelve el puntaje que un usuario le dio a un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
    repositorio = RepositorioCalificaciones.new
    repositorio.save(Calificacion.new(usuario_id: juan.id, contenido: matrix, puntaje: 4))

    expect(repositorio.puntaje_de(usuario_id: juan.id, imdb_id: 'tt0133093')).to eq 4
  end
  it 'sabe que un usuario ya calificó un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
    repositorio = RepositorioCalificaciones.new
    repositorio.save(Calificacion.new(usuario_id: juan.id, contenido: matrix, puntaje: 4))

    expect(repositorio.calificada?(usuario_id: juan.id, imdb_id: 'tt0133093')).to be true
  end

  it 'sabe que un usuario no calificó un contenido aunque haya calificado otro' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
    repositorio = RepositorioCalificaciones.new
    repositorio.save(Calificacion.new(usuario_id: juan.id, contenido: matrix, puntaje: 4))

    expect(repositorio.calificada?(usuario_id: juan.id, imdb_id: 'tt0095016')).to be false
  end

  it 'sabe que un usuario no calificó un contenido aunque otro usuario lo haya calificado' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    pedro = Usuario.new(telegram_id: 1002, email: 'pedro@mail.com')
    RepositorioUsuarios.new.save(juan)
    RepositorioUsuarios.new.save(pedro)
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
    repositorio = RepositorioCalificaciones.new
    repositorio.save(Calificacion.new(usuario_id: juan.id, contenido: matrix, puntaje: 4))

    expect(repositorio.calificada?(usuario_id: pedro.id, imdb_id: 'tt0133093')).to be false
  end

  it 'devuelve solamente los puntajes del usuario indicado' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    pedro = Usuario.new(telegram_id: 1002, email: 'pedro@mail.com')
    usuarios = RepositorioUsuarios.new
    usuarios.save(juan)
    usuarios.save(pedro)

    repositorio = RepositorioCalificaciones.new
    [
      [juan.id, 'tt0000001', 5],
      [juan.id, 'tt0000002', 4],
      [pedro.id, 'tt0000003', 1]
    ].each do |usuario_id, imdb_id, puntaje|
      contenido = instance_double(Pelicula, imdb_id:)
      repositorio.save(Calificacion.new(usuario_id:, contenido:, puntaje:))
    end

    expect(repositorio.puntajes_de(usuario_id: juan.id)).to contain_exactly(5, 4)
  end

  it 'agrupa los puntajes por usuario' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com')
    RepositorioUsuarios.new.save(juan)
    RepositorioUsuarios.new.save(ana)
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
    repositorio = RepositorioCalificaciones.new
    repositorio.save(Calificacion.new(usuario_id: juan.id, contenido: matrix, puntaje: 4))
    repositorio.save(Calificacion.new(usuario_id: ana.id, contenido: matrix, puntaje: 5))

    expect(repositorio.puntajes_por_usuario).to eq(juan.id => { 'tt0133093' => 4 },
                                                   ana.id => { 'tt0133093' => 5 })
  end

  it 'trae todos los puntajes solo de quienes calificaron alguno de los contenidos pedidos' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com')
    RepositorioUsuarios.new.save(juan)
    RepositorioUsuarios.new.save(ana)
    matrix = pelicula('tt0133093', 'Matrix')
    titanic = pelicula('tt0120338', 'Titanic')
    repositorio = RepositorioCalificaciones.new
    repositorio.save(Calificacion.new(usuario_id: juan.id, contenido: matrix, puntaje: 4))
    repositorio.save(Calificacion.new(usuario_id: juan.id, contenido: titanic, puntaje: 3))
    repositorio.save(Calificacion.new(usuario_id: ana.id, contenido: titanic, puntaje: 5))

    expect(repositorio.puntajes_de_quienes_calificaron(['tt0133093']))
      .to eq(juan.id => { 'tt0133093' => 4, 'tt0120338' => 3 })
  end

  def pelicula(imdb_id, titulo)
    data = ContenidoData.new(imdb_id:, titulo:, generos: ['Acción'], anio: 1999,
                             directores: ['Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end
end
