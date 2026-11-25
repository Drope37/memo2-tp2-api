require 'spec_helper'
require_relative '../../dominio/opiniones_de_la_comunidad'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'

describe OpinionesDeLaComunidad do
  let(:calificaciones) do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com', id: 2)
    matrix = instance_double(Pelicula, imdb_id: 'tt1')
    titanic = instance_double(Pelicula, imdb_id: 'tt9')
    [Calificacion.new(usuario: juan, contenido: matrix, puntaje: 5),
     Calificacion.new(usuario: ana, contenido: titanic, puntaje: 5),
     Calificacion.new(usuario: ana, contenido: matrix, puntaje: 3)]
  end
  let(:comunidad) { described_class.new(calificaciones) }
  it 'calcula la opinión de cada usuario con su propia escala' do
    opiniones = comunidad.opiniones.map { |opinion| [opinion.imdb_id, opinion.opinion] }

    expect(opiniones).to contain_exactly(['tt1', Opinion::SUPER_LIKE],
                                         ['tt9', Opinion::SUPER_LIKE], ['tt1', Opinion::LIKE])
  end

  it 'da la opinión de cada usuario que calificó un contenido' do
    expect(comunidad.de_los_usuarios_sobre('tt1')).to contain_exactly(
      OpinionDeUsuario.new(email: 'juan@mail.com', opinion: Opinion::SUPER_LIKE),
      OpinionDeUsuario.new(email: 'ana@mail.com', opinion: Opinion::LIKE)
    )
  end

  it 'da los puntos de la opinión de cada usuario sobre cada contenido que calificó' do
    expect(comunidad.puntos_por_usuario).to eq(1 => { 'tt1' => 2 }, 2 => { 'tt9' => 2, 'tt1' => 1 })
  end
end
