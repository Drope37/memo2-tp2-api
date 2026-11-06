require 'spec_helper'
require_relative '../../dominio/fiu_flix'

describe FiuFlix do
  let(:repositorio_contenidos) { instance_double('RepositorioContenidos', save: nil) }
  let(:fiu_flix) { described_class.new(repositorio_contenidos:) }
  let(:data_de_matrix) do
    PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                     anio: 1999, directores: ['Wachowski'])
  end

  it 'guarda la película cargada en el repositorio de contenidos' do
    pelicula = fiu_flix.cargar_pelicula(data_de_matrix)
    expect(repositorio_contenidos).to have_received(:save).with(pelicula)
  end
end
