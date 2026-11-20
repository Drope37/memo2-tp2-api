require 'spec_helper'
require 'date'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'

describe Visualizacion do
  it 'conoce al usuario y al contenido visto' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))

    visualizacion = described_class.new(usuario: juan, contenido: matrix)

    expect(visualizacion).to have_attributes(usuario: juan, contenido: matrix, imdb_id: 'tt0133093')
  end
end
