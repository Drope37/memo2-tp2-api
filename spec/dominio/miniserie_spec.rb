require 'spec_helper'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/capitulo'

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

  describe '#agregar_capitulo' do
    it 'agrega el primer capítulo a la miniserie' do
      capitulo_data = CapituloData.new(
        imdb_id: 'tt8162428',
        titulo: '1:23:45',
        anio: 2019,
        directores: ['Johan Renck']
      )
      capitulo = Capitulo.new(capitulo_data: capitulo_data, numero: 1, fecha_alta: una_fecha)

      miniserie.agregar_capitulo(capitulo)

      expect(miniserie.capitulos).to eq [capitulo]
    end
  end
end
