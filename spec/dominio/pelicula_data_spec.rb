require 'spec_helper'
require_relative '../../dominio/pelicula_data'

describe PeliculaData do
  it 'lanza una excepción si no recibe imdb_id' do
    expect do
      PeliculaData.new(imdb_id: nil, titulo: 'Matrix', generos: ['Acción'], anio: 1999,
                       directores: ['Wachowski'])
    end.to raise_error(DatosFaltantesPeliculaError)
  end
end
