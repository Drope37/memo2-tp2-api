require 'spec_helper'
require_relative '../../dominio/miniserie_data'

describe MiniserieData do
  let(:miniserie_data) do
    described_class.new(
      imdb_id: 'tt1234567',
      titulo: 'Chernobyl',
      generos: ['Drama'],
      anio: 2019,
      directores: ['Johan Renck']
    )
  end

  it 'debería crear un objeto MiniserieData con los atributos correctos' do
    expect(miniserie_data).to have_attributes(
      imdb_id: 'tt1234567',
      titulo: 'Chernobyl',
      generos: ['Drama'],
      anio: 2019,
      directores: ['Johan Renck']
    )
  end
end
