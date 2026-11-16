require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../dominio/calificacion_pendiente'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_calificaciones_pendientes'

describe 'RepositorioCalificacionesPendientes', :integration do
  it 'cuenta las calificaciones pendientes de un usuario sobre un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioCalificacionesPendientes.new
    repositorio.save(CalificacionPendiente.new(usuario_id: juan.id, imdb_id: 'tt0133093'))

    expect(repositorio.cantidad(usuario_id: juan.id, imdb_id: 'tt0133093')).to eq 1
  end

  it 'borra la calificacion pendiente de un usuario sobre un contenido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    RepositorioUsuarios.new.save(juan)
    repositorio = RepositorioCalificacionesPendientes.new
    repositorio.save(CalificacionPendiente.new(usuario_id: juan.id, imdb_id: 'tt0133093'))

    repositorio.borrar(usuario_id: juan.id, imdb_id: 'tt0133093')

    expect(repositorio.cantidad(usuario_id: juan.id, imdb_id: 'tt0133093')).to eq 0
  end
end
