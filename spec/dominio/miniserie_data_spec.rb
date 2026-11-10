require 'spec_helper'
require_relative '../../dominio/miniserie_data'

describe MiniserieData do
  let(:datos_validos) do
    {
      imdb_id: 'tt7366338',
      titulo: 'Chernobyl',
      generos: ['Drama'],
      anio: 2019,
      directores: ['Johan Renck']
    }
  end
  let(:miniserie_data) do
    described_class.new(
      **datos_validos
    )
  end

  it 'debería crear un objeto MiniserieData con los atributos correctos' do
    expect(miniserie_data).to have_attributes(
      imdb_id: 'tt7366338',
      titulo: 'Chernobyl',
      generos: ['Drama'],
      anio: 2019,
      directores: ['Johan Renck']
    )
  end

  %i[titulo imdb_id generos anio directores].each do |campo|
    it "rechaza una miniserie sin #{campo}" do
      expect do
        described_class.new(**datos_validos.merge(campo => nil))
      end.to raise_error(DatosFaltantesError)
    end
  end
end
