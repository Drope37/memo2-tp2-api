require 'spec_helper'
require 'date'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/serie'
require_relative '../../dominio/capitulo'

describe Serie do
  let(:data_serie) do
    ContenidoData.new(
      imdb_id: 'tt5753856',
      titulo: 'Dark',
      generos: ['Ciencia ficción'],
      anio: 2017,
      directores: ['Baran bo Odar']
    )
  end
  let(:serie) { described_class.new(contenido_data: data_serie, fecha_alta: fecha_alta) }
  let(:fecha_alta) { Date.new(2026, 11, 10) }

  def construir_capitulo(numero, temporada, imdb_id: "tt#{temporada}#{numero}23456")
    capitulo_data = CapituloData.new(
      imdb_id: imdb_id,
      titulo: "Capitulo #{numero}",
      anio: 2017,
      directores: ['Baran bo Odar']
    )
    Capitulo.new(capitulo_data:, numero:, temporada:, fecha_alta:)
  end

  it 'conserva sus datos y comienza sin capítulos' do
    expect(serie).to have_attributes(
      imdb_id: 'tt5753856',
      titulo: 'Dark',
      generos: ['Ciencia ficción'],
      anio: 2017,
      directores: ['Baran bo Odar'],
      fecha_alta: fecha_alta,
      capitulos: []
    )
  end

  it 'agrega el primer capítulo de la temporada 1' do
    data_capitulo = CapituloData.new(
      imdb_id: 'tt5753856-01x01',
      titulo: 'Secretos',
      anio: 2017,
      directores: ['Baran bo Odar']
    )
    capitulo = Capitulo.new(capitulo_data: data_capitulo, numero: 1, temporada: 1,
                            fecha_alta: fecha_alta)

    serie.agregar_capitulo(capitulo)

    expect(serie.capitulos).to eq [capitulo]
  end

  it 'rechaza repetir un número de capítulo en la misma temporada' do
    capitulo1 = construir_capitulo(1, 1)
    capitulo2 = construir_capitulo(1, 1, imdb_id: 'tt987654321')

    serie.agregar_capitulo(capitulo1)

    expect { serie.agregar_capitulo(capitulo2) }.to raise_error(CapituloYaRegistradoError)
    expect(serie.capitulos).to eq [capitulo1]
  end

  it 'rechaza reutilizar el imdb_id en otra temporada' do
    capitulo1 = construir_capitulo(1, 1)
    capitulo2 = construir_capitulo(1, 2, imdb_id: capitulo1.imdb_id)

    serie.agregar_capitulo(capitulo1)

    expect { serie.agregar_capitulo(capitulo2) }.to raise_error(CapituloYaRegistradoError)
    expect(serie.capitulos).to eq [capitulo1]
  end

  it 'rechaza saltar del capitulo 1 al 3 de la misma temporada' do
    capitulo1 = construir_capitulo(1, 1)
    capitulo3 = construir_capitulo(3, 1)

    serie.agregar_capitulo(capitulo1)

    expect { serie.agregar_capitulo(capitulo3) }.to raise_error(CapituloFueraDeOrdenError)
    expect(serie.capitulos).to eq [capitulo1]
  end

  it 'exige comenzar una nueva temporada desde el capítulo 1' do
    capitulo1 = construir_capitulo(1, 1)
    capitulo2 = construir_capitulo(2, 1)
    capitulo1_temp2 = construir_capitulo(1, 2)
    capitulo2_temp2 = construir_capitulo(2, 2)

    serie.agregar_capitulo(capitulo1)
    serie.agregar_capitulo(capitulo2)

    expect { serie.agregar_capitulo(capitulo2_temp2) }.to raise_error(CapituloFueraDeOrdenError)

    serie.agregar_capitulo(capitulo1_temp2)
    serie.agregar_capitulo(capitulo2_temp2)

    expect(serie.capitulos).to eq [capitulo1, capitulo2, capitulo1_temp2, capitulo2_temp2]
  end

  it 'permite el mismo número de capítulo en temporadas distintas' do
    capitulo1_temp1 = construir_capitulo(1, 1)
    capitulo1_temp2 = construir_capitulo(1, 2)

    serie.agregar_capitulo(capitulo1_temp1)
    serie.agregar_capitulo(capitulo1_temp2)

    expect(serie.capitulos).to eq [capitulo1_temp1, capitulo1_temp2]
  end

  it 'conoce su imdb id y los de sus capitulos' do
    serie.agregar_capitulo(construir_capitulo(1, 1, imdb_id: 'tt0000101'))

    expect(serie.imdb_ids).to eq %w[tt5753856 tt0000101]
  end
end
