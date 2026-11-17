require 'spec_helper'
require 'date'
require_relative '../../dominio/calificacion_pendiente'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'

describe CalificacionPendiente do
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1) }
  let(:matrix) do
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end

  it 'queda preguntada al marcarla como preguntada' do
    pendiente = described_class.new(usuario: juan, contenido: matrix)

    expect { pendiente.marcar_como_preguntada }
      .to change(pendiente, :preguntada?).from(false).to(true)
  end
end
