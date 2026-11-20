require 'spec_helper'
require 'date'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/usuario'

describe Calificacion do
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com') }
  let(:matrix) do
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end

  it 'no se puede crear con un puntaje mayor a 5' do
    expect { described_class.new(usuario: juan, contenido: matrix, puntaje: 6) }
      .to raise_error(PuntajeInvalidoError)
  end

  it 'no se puede crear con un puntaje menor a 1' do
    expect { described_class.new(usuario: juan, contenido: matrix, puntaje: 0) }
      .to raise_error(PuntajeInvalidoError)
  end

  it 'se puede crear con los puntajes de los extremos, 1 y 5' do
    puntajes = [1, 5].map do |puntaje|
      described_class.new(usuario: juan, contenido: matrix, puntaje:).puntaje
    end

    expect(puntajes).to eq [1, 5]
  end

  it 'conoce al usuario que calificó' do
    calificacion = described_class.new(usuario: juan, contenido: matrix, puntaje: 4)

    expect(calificacion).to have_attributes(usuario: juan, contenido: matrix, puntaje: 4)
  end
end
