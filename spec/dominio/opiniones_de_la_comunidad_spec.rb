require 'spec_helper'
require_relative '../../dominio/opiniones_de_la_comunidad'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'

describe OpinionesDeLaComunidad do
  it 'calcula la opinión de cada usuario con su propia escala' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com')
    matrix = instance_double(Pelicula, imdb_id: 'tt1')
    titanic = instance_double(Pelicula, imdb_id: 'tt9')
    calificaciones = [Calificacion.new(usuario: juan, contenido: matrix, puntaje: 5),
                      Calificacion.new(usuario: ana, contenido: titanic, puntaje: 5),
                      Calificacion.new(usuario: ana, contenido: matrix, puntaje: 3)]

    opiniones = described_class.new(calificaciones).opiniones.map { |o| [o.imdb_id, o.opinion] }

    expect(opiniones).to contain_exactly(['tt1', Opinion::SUPER_LIKE],
                                         ['tt9', Opinion::SUPER_LIKE], ['tt1', Opinion::LIKE])
  end
end
