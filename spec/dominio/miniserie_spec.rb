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

    it 'rechaza un capítulo con el imdb id de otro aunque tenga distinto número' do
      datos1 = CapituloData.new(
        imdb_id: 'tt8162428', titulo: '1:23:45',
        anio: 2019, directores: ['Johan Renck']
      )
      datos2 = CapituloData.new(
        imdb_id: 'tt8162428', titulo: 'Capítulo 2',
        anio: 2019, directores: ['Johan Renck']
      )
      capitulo1 = Capitulo.new(capitulo_data: datos1, numero: 1, fecha_alta: una_fecha)
      capitulo2 = Capitulo.new(capitulo_data: datos2, numero: 2, fecha_alta: una_fecha)

      miniserie.agregar_capitulo(capitulo1)

      expect { miniserie.agregar_capitulo(capitulo2) }
        .to raise_error(CapituloYaRegistradoError)
      expect(miniserie.capitulos).to eq [capitulo1]
    end

    it 'rechaza un capítulo con el mismo número y distinto imdb id' do
      datos1 = CapituloData.new(
        imdb_id: 'tt8162428', titulo: '1:23:45',
        anio: 2019, directores: ['Johan Renck']
      )
      datos2 = CapituloData.new(
        imdb_id: 'tt9999999', titulo: 'Capítulo 2',
        anio: 2019, directores: ['Johan Renck']
      )
      capitulo1 = Capitulo.new(capitulo_data: datos1, numero: 1, fecha_alta: una_fecha)
      capitulo2 = Capitulo.new(capitulo_data: datos2, numero: 1, fecha_alta: una_fecha)

      miniserie.agregar_capitulo(capitulo1)

      expect { miniserie.agregar_capitulo(capitulo2) }
        .to raise_error(CapituloYaRegistradoError)
      expect(miniserie.capitulos).to eq [capitulo1]
    end

    it 'rechaza el capitulo 3 si despues del 1 falta el 2' do
      datos1 = CapituloData.new(
        imdb_id: 'tt8162428', titulo: '1:23:45',
        anio: 2019, directores: ['Johan Renck']
      )
      datos3 = CapituloData.new(
        imdb_id: 'tt8888888', titulo: 'Capítulo 3',
        anio: 2019, directores: ['Johan Renck']
      )
      capitulo1 = Capitulo.new(capitulo_data: datos1, numero: 1, fecha_alta: una_fecha)
      capitulo3 = Capitulo.new(capitulo_data: datos3, numero: 3, fecha_alta: una_fecha)

      miniserie.agregar_capitulo(capitulo1)

      expect { miniserie.agregar_capitulo(capitulo3) }
        .to raise_error(CapituloFueraDeOrdenError)
      expect(miniserie.capitulos).to eq [capitulo1]
    end

    it 'rechaza el capítulo 2 como primer capítulo' do
      datos = CapituloData.new(
        imdb_id: 'tt8162429', titulo: 'Capítulo 2',
        anio: 2019, directores: ['Johan Renck']
      )
      capitulo = Capitulo.new(capitulo_data: datos, numero: 2, fecha_alta: una_fecha)

      expect { miniserie.agregar_capitulo(capitulo) }
        .to raise_error(CapituloFueraDeOrdenError)
      expect(miniserie.capitulos).to be_empty
    end
  end
end
