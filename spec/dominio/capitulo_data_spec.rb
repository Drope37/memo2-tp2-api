require 'spec_helper'
require_relative '../../dominio/capitulo_data'

describe CapituloData do
  it 'conserva los datos descriptivos del capítulo' do
    datos = described_class.new(
      imdb_id: 'tt8162428',
      titulo: '1:23:45',
      anio: 2019,
      directores: ['Johan Renck']
    )

    expect(datos).to have_attributes(
      imdb_id: 'tt8162428',
      titulo: '1:23:45',
      anio: 2019,
      directores: ['Johan Renck']
    )
  end
end
