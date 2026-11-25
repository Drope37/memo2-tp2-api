require 'spec_helper'
require_relative '../../dominio/contenido_data'

describe ContenidoData do
  let(:contenido_data) do
    ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                      directores: ['Wachowski'])
  end
  it 'inicializa correctamente los atributos del contenido' do
    expect(contenido_data.imdb_id).to eq 'tt0133093'
    expect(contenido_data.titulo).to eq 'Matrix'
    expect(contenido_data.generos).to eq ['Acción']
    expect(contenido_data.anio).to eq 1999
    expect(contenido_data.directores).to eq ['Wachowski']
  end
  it 'lanza una excepción si no recibe imdb_id' do
    expect do
      ContenidoData.new(imdb_id: nil, titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                        directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si no recibe título' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: nil, generos: ['Acción'], anio: 1999,
                        directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si no recibe género' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: nil, anio: 1999,
                        directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si no recibe año' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: nil,
                        directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si no recibe directores' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                        directores: nil)
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si el titulo esta vacio' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: '', generos: ['Acción'], anio: 1999,
                        directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si el titulo esta en blanco' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: ' ', generos: ['Acción'], anio: 1999,
                        directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si el imdb_id esta vacio' do
    expect do
      ContenidoData.new(imdb_id: '', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                        directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si la lista de géneros esta vacia' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: [], anio: 1999,
                        directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si la lista de directores esta vacia' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                        directores: [])
    end.to raise_error(DatosFaltantesError)
  end

  it 'lanza una excepción si el año no es un número' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 'mil',
                        directores: ['Wachowski'])
    end.to raise_error(AnioInvalidoError)
  end

  it 'lanza una excepción si los géneros no son una lista' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: 'Acción', anio: 1999,
                        directores: ['Wachowski'])
    end.to raise_error(GenerosInvalidosError)
  end

  it 'lanza una excepción si los directores no son una lista' do
    expect do
      ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                        directores: 'Wachowski')
    end.to raise_error(DirectoresInvalidosError)
  end
end
