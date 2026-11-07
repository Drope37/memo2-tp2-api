require 'integration_helper'
require 'date'
require_relative '../../dominio/pelicula_data'
require_relative '../../dominio/pelicula'
require_relative '../../persistencia/repositorio_contenidos'

describe 'RepositorioContenidos', :integration do
  let(:repositorio) { RepositorioContenidos.new }
  let(:matrix) do
    data = PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                            generos: ['Acción', 'Ciencia ficción'], anio: 1999,
                            directores: ['Lana Wachowski', 'Lilly Wachowski'])
    Pelicula.new(pelicula_data: data, fecha_alta: Date.new(2026, 11, 5))
  end

  it 'asigna un id a la película guardada' do
    repositorio.save(matrix)
    expect(matrix.id).not_to be_nil
  end

  it 'recupera la película guardada con todos sus datos' do
    repositorio.save(matrix)
    recuperada = repositorio.find(matrix.id)
    expect([recuperada.imdb_id, recuperada.titulo, recuperada.generos, recuperada.anio,
            recuperada.directores, recuperada.fecha_alta])
      .to eq ['tt0133093', 'Matrix', ['Acción', 'Ciencia ficción'], 1999,
              ['Lana Wachowski', 'Lilly Wachowski'], Date.new(2026, 11, 5)]
  end

  describe 'existe_pelicula?' do
    it 'devuelve true si la película ya existe en el repositorio' do
      repositorio.save(matrix)
      expect(repositorio.existe_pelicula?(matrix.pelicula_data)).to be true
    end

    it 'devuelve false si la película no existe en el repositorio' do
      pelicula_data = PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                                       generos: ['Acción', 'Ciencia ficción'], anio: 1999,
                                       directores: ['Lana Wachowski', 'Lilly Wachowski'])
      expect(repositorio.existe_pelicula?(pelicula_data)).to be false
    end

    it 'devuelve false si algun campo no coincide con el de la película guardada' do
      repositorio.save(matrix)
      pelicula_data = PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                                       generos: ['Acción'], anio: 2002,
                                       directores: ['Lana Wachowski', 'Lilly Wachowski'])
      expect(repositorio.existe_pelicula?(pelicula_data)).to be false
    end
  end
end
