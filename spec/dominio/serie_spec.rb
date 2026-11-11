require 'spec_helper'
require 'date'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/serie'

describe Serie do
  it 'conserva sus datos y comienza sin capítulos' do
    datos = ContenidoData.new(
      imdb_id: 'tt5753856',
      titulo: 'Dark',
      generos: ['Ciencia ficción'],
      anio: 2017,
      directores: ['Baran bo Odar']
    )
    fecha = Date.new(2026, 11, 10)

    serie = described_class.new(contenido_data: datos, fecha_alta: fecha)

    expect(serie).to have_attributes(
      imdb_id: 'tt5753856',
      titulo: 'Dark',
      generos: ['Ciencia ficción'],
      anio: 2017,
      directores: ['Baran bo Odar'],
      fecha_alta: fecha,
      capitulos: []
    )
  end
end
