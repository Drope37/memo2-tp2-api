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

  it 'no guarda un género repetido con otras mayúsculas' do
    repositorio.save('Drama')

    expect(repositorio.save('drama')).to be_nil
    expect(DB[:generos].select_map(:nombre)).to eq ['Drama']
  end

  it 'encuentra un nombre existente sin distinguir mayúsculas' do
    repositorio.save('Drama')

    expect(repositorio.existe_nombre?('Drama')).to be true
    expect(repositorio.existe_nombre?('drama')).to be true
    expect(repositorio.existe_nombre?('Comedia')).to be false
  end

  it 'deshabilita un género' do
    repositorio.save('Comedia')

    repositorio.deshabilitar('Comedia')

    expect(repositorio.habilitados).to be_empty
  end

  it 'deshabilita un género sin distinguir mayúsculas' do
    repositorio.save('Comedia')

    repositorio.deshabilitar('comedia')

    expect(repositorio.habilitados).to be_empty
  end

  it 'vuelve a habilitar un género sin distinguir mayúsculas' do
    repositorio.save('Comedia')
    repositorio.deshabilitar('Comedia')

    repositorio.volver_a_habilitar('comedia')

    expect(repositorio.habilitados).to eq ['Comedia']
  end

  it 'devuelve el nombre guardado de un género sin distinguir mayúsculas' do
    repositorio.save('Comedia')

    expect(repositorio.nombre_guardado('comedia')).to eq 'Comedia'
    expect(repositorio.nombre_guardado('Terror')).to be_nil
  end
end
