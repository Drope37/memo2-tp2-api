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
end
