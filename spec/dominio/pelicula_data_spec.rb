require 'spec_helper'
require_relative '../../dominio/pelicula_data'

describe PeliculaData do
  let(:pelicula_data) do
    PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                     directores: ['Wachowski'])
  end
  it 'inicializa correctamente los atributos de la película' do
    expect(pelicula_data.imdb_id).to eq 'tt0133093'
    expect(pelicula_data.titulo).to eq 'Matrix'
    expect(pelicula_data.generos).to eq ['Acción']
    expect(pelicula_data.anio).to eq 1999
    expect(pelicula_data.directores).to eq ['Wachowski']
  end
  it 'lanza una excepción si no recibe imdb_id' do
    expect do
      PeliculaData.new(imdb_id: nil, titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si no recibe título' do
    expect do
      PeliculaData.new(imdb_id: 'tt0133093', titulo: nil, generos: ['Acción'], anio: 1999,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si no recibe género' do
    expect do
      PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: nil, anio: 1999,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si no recibe año' do
    expect do
      PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: nil,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si no recibe directores' do
    expect do
      PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                       directores: nil)
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si el titulo esta vacio' do
    expect do
      PeliculaData.new(imdb_id: 'tt0133093', titulo: '', generos: ['Acción'], anio: 1999,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si el titulo esta en blanco' do
    expect do
      PeliculaData.new(imdb_id: 'tt0133093', titulo: ' ', generos: ['Acción'], anio: 1999,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si el imdb_id esta vacio' do
    expect do
      PeliculaData.new(imdb_id: '', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si la lista de géneros esta vacia' do
    expect do
      PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: [], anio: 1999,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end

  it 'lanza una excepción si la lista de directores esta vacia' do
    expect do
      PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                       directores: [])
    end.to raise_error(DatosFaltantesPeliculaError)
  end
end
