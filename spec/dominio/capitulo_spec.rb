require 'spec_helper'
require 'date'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/capitulo'
require_relative '../../errors/errors'

describe Capitulo do
  let(:capitulo_data) do
    CapituloData.new(
      imdb_id: 'tt8162428',
      titulo: '1:23:45',
      anio: 2019,
      directores: ['Johan Renck']
    )
  end

  it 'conserva los datos, el número, la fecha de alta y la temporada interna' do
    fecha_alta = Date.new(2026, 11, 10)
    capitulo = described_class.new(capitulo_data:, numero: 1, fecha_alta:)

    expect(capitulo).to have_attributes(
      imdb_id: 'tt8162428',
      numero: 1,
      titulo: '1:23:45',
      anio: 2019,
      directores: ['Johan Renck'],
      fecha_alta: fecha_alta,
      temporada: 1
    )
  end

  it 'rechaza un capítulo sin temporada' do
    fecha_alta = Date.new(2026, 11, 10)
    expect do
      described_class.new(capitulo_data:, numero: 1, fecha_alta:, temporada: nil)
    end.to raise_error(CapituloSinTemporadaError)
  end

  it 'se puede ver' do
    capitulo = described_class.new(capitulo_data:, numero: 1, fecha_alta: Date.new(2026, 11, 10))

    expect(capitulo.visualizable?).to be true
  end

  describe '#con_cambios' do
    it 'rechaza cambiar el número de un capítulo' do
      capitulo = described_class.new(capitulo_data:, numero: 1,
                                     fecha_alta: Date.new(2026, 11, 10))

      expect do
        capitulo.con_cambios(numero: 2)
      end.to raise_error(NumeroDeCapituloNoEditableError)
    end

    it 'rechaza cambiar la temporada de un capítulo' do
      capitulo = described_class.new(capitulo_data:, numero: 1, fecha_alta: Date.new(2026, 11, 10))

      expect do
        capitulo.con_cambios(temporada: 2)
      end.to raise_error(TemporadaDeCapituloNoEditableError)
    end
  end
end
