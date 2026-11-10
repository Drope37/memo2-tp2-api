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

  it 'no se puede crear sin imdb_id' do
    expect do
      described_class.new(
        imdb_id: nil,
        titulo: '1:23:45',
        anio: 2019,
        directores: ['Johan Renck']
      )
    end.to raise_error(DatosFaltantesCapituloError)
  end

  it 'no se puede crear sin título' do
    expect do
      described_class.new(
        imdb_id: 'tt8162428',
        titulo: nil,
        anio: 2019,
        directores: ['Johan Renck']
      )
    end.to raise_error(DatosFaltantesCapituloError)
  end

  it 'no se puede crear sin año' do
    expect do
      described_class.new(
        imdb_id: 'tt8162428',
        titulo: '1:23:45',
        anio: nil,
        directores: ['Johan Renck']
      )
    end.to raise_error(DatosFaltantesCapituloError)
  end

  it 'no se puede crear sin directores' do
    expect do
      described_class.new(
        imdb_id: 'tt8162428',
        titulo: '1:23:45',
        anio: 2019,
        directores: nil
      )
    end.to raise_error(DatosFaltantesCapituloError)
  end
end
