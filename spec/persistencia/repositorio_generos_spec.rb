require 'integration_helper'
require_relative '../../persistencia/repositorio_generos'

describe RepositorioGeneros, :integration do
  let(:repositorio) { described_class.new }

  before { DB[:generos].delete }
  after { DB[:generos].delete }

  it 'guarda y consulta un género habilitado' do
    repositorio.save('Drama')

    expect(repositorio.habilitados).to eq ['Drama']
  end

  it 'no duplica un género existente' do
    2.times { repositorio.save('Drama') }

    expect(DB[:generos].count).to eq 1
  end

  it 'no reactiva un género deshabilitado' do
    repositorio.save('Drama')
    DB[:generos].where(nombre: 'Drama').update(habilitado: false)

    repositorio.save('Drama')

    expect(repositorio.habilitados).to be_empty
    expect(DB[:generos].first(nombre: 'Drama')[:habilitado]).to eq false
  end
end
