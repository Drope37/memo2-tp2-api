require 'spec_helper'
require_relative '../../dominio/informacion_de_contenido'

describe InformacionDeContenido do
  it 'conoce la URL del póster del contenido' do
    informacion = described_class.new(titulo: 'The Matrix', anio: '1999', director: 'Wachowski',
                                      actores: 'Keanu Reeves', sinopsis: 'A hacker.',
                                      puntaje_imdb: '8.7', poster: 'https://posters.test/matrix.jpg')

    expect(informacion.poster).to eq 'https://posters.test/matrix.jpg'
  end
end
