require 'spec_helper'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/miniserie'

describe Miniserie do
  let(:contenido_data) do
    ContenidoData.new(
      imdb_id: 'tt1234567',
      titulo: 'Chernobyl',
      generos: ['Drama'],
      anio: 2019,
      directores: ['Johan Renck']
    )
  end
  let(:una_fecha) { Date.new(2026, 11, 10) }
  let(:miniserie) { described_class.new(contenido_data: contenido_data, fecha_alta: una_fecha) }

  it 'debería crear una miniserie con los atributos correctos' do
    expect(miniserie).to have_attributes(
      imdb_id: 'tt1234567',
      titulo: 'Chernobyl',
      generos: ['Drama'],
      anio: 2019,
      directores: ['Johan Renck'],
      fecha_alta: una_fecha,
      capitulos: []
    )
  end
end
