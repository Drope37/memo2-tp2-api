require 'integration_helper'
require 'date'
require_relative '../../dominio/usuario'
require_relative '../../dominio/calificacion_pendiente'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_calificaciones_pendientes'
require_relative '../../persistencia/repositorio_contenidos'

describe 'RepositorioCalificacionesPendientes', :integration do
  let(:matrix) do
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end

  it 'cuenta las calificaciones pendientes de un usuario sobre un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioCalificacionesPendientes.new
    repositorio.save(CalificacionPendiente.new(usuario: juan, contenido: matrix))

    expect(repositorio.cantidad(usuario_id: juan.id, imdb_id: 'tt0133093')).to eq 1
  end

  it 'borra la calificacion pendiente de un usuario sobre un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioCalificacionesPendientes.new
    repositorio.save(CalificacionPendiente.new(usuario: juan, contenido: matrix))

    repositorio.borrar(usuario_id: juan.id, imdb_id: 'tt0133093')

    expect(repositorio.cantidad(usuario_id: juan.id, imdb_id: 'tt0133093')).to eq 0
  end

  it 'sabe que existe una calificacion pendiente de un usuario sobre un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioCalificacionesPendientes.new
    repositorio.save(CalificacionPendiente.new(usuario: juan, contenido: matrix))

    expect(repositorio.existe?(usuario_id: juan.id, imdb_id: 'tt0133093')).to be true
  end

  it 'sabe que no existe una calificacion pendiente sobre un contenido aunque exista sobre otro' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioCalificacionesPendientes.new
    repositorio.save(CalificacionPendiente.new(usuario: juan, contenido: matrix))

    expect(repositorio.existe?(usuario_id: juan.id, imdb_id: 'tt0095016')).to be false
  end

  it 'sabe que no existe una calificacion pendiente de un usuario aunque exista la de otro' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    pedro = Usuario.new(telegram_id: 1002, email: 'pedro@mail.com')
    RepositorioUsuarios.new.save(juan)
    RepositorioUsuarios.new.save(pedro)
    repositorio = RepositorioCalificacionesPendientes.new
    repositorio.save(CalificacionPendiente.new(usuario: juan, contenido: matrix))

    expect(repositorio.existe?(usuario_id: pedro.id, imdb_id: 'tt0133093')).to be false
  end

  it 'recuerda que una calificacion pendiente fue preguntada' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioCalificacionesPendientes.new
    pendiente = repositorio.save(CalificacionPendiente.new(usuario: juan, contenido: matrix))

    pendiente.marcar_como_preguntada
    repositorio.save(pendiente)

    expect(repositorio.find(pendiente.id).preguntada?).to be true
  end

  it 'devuelve las calificaciones pendientes sin preguntar, con su usuario y su contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    RepositorioContenidos.new.save(matrix)
    data = ContenidoData.new(imdb_id: 'tt0095016', titulo: 'Duro de matar', generos: ['Acción'],
                             anio: 1988, directores: ['John McTiernan'])
    duro_de_matar = Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
    repositorio = RepositorioCalificacionesPendientes.new
    repositorio.save(CalificacionPendiente.new(usuario: juan, contenido: matrix))
    repositorio.save(CalificacionPendiente.new(usuario: juan, contenido: duro_de_matar,
                                               preguntada: true))

    sin_preguntar = repositorio.sin_preguntar.map do |pendiente|
      [pendiente.usuario.telegram_id, pendiente.imdb_id, pendiente.contenido.titulo]
    end

    expect(sin_preguntar).to eq [[1001, 'tt0133093', 'Matrix']]
  end

  it 'busca una calificación pendiente por id, o no devuelve nada si no existe' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioCalificacionesPendientes.new
    pendiente = CalificacionPendiente.new(usuario: juan, contenido: matrix)
    repositorio.save(pendiente)

    expect(repositorio.buscar(pendiente.id).id).to eq pendiente.id
    expect(repositorio.buscar(pendiente.id + 1)).to be_nil
  end
end
