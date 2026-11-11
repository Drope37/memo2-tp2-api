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
end
