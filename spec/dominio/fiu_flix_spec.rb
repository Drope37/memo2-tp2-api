require 'spec_helper'
require_relative '../../dominio/fiu_flix'

describe FiuFlix do
  let(:repositorio_contenidos) { instance_double('RepositorioContenidos', save: nil) }
  let(:fiu_flix) { described_class.new(repositorio_contenidos:) }

  def cargar_matrix
    fiu_flix.cargar_pelicula(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                             anio: 1999, directores: ['Wachowski'])
  end

  it 'guarda la película cargada en el repositorio de contenidos' do
    pelicula = cargar_matrix
    expect(repositorio_contenidos).to have_received(:save).with(pelicula)
  end
end
