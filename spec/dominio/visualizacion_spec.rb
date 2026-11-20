require 'spec_helper'
require 'date'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'

describe Visualizacion do
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com') }
  let(:matrix) do
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end

  it 'conoce al usuario y al contenido visto' do
    visualizacion = described_class.new(usuario: juan, contenido: matrix)

    expect(visualizacion).to have_attributes(usuario: juan, contenido: matrix, imdb_id: 'tt0133093')
  end

  it 'no se puede crear sin usuario' do
    expect do
      described_class.new(usuario: nil,
                          contenido: matrix)
    end.to raise_error(DatosFaltantesVisualizacionError)
  end

  it 'no se puede crear sin contenido' do
    expect do
      described_class.new(usuario: juan,
                          contenido: nil)
    end.to raise_error(DatosFaltantesVisualizacionError)
  end
end
