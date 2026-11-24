require 'spec_helper'
require 'date'
require_relative '../../dominio/selector_de_recomendaciones'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'

describe SelectorDeRecomendaciones do
  let(:matrix) do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 1))
  end
  let(:titanic) do
    datos = ContenidoData.new(imdb_id: 'tt0120338', titulo: 'Titanic', generos: ['Romance'],
                              anio: 1997, directores: ['James Cameron'])
    Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 2))
  end

  it 'no selecciona los contenidos que ya están en la lista para ver' do
    selector = described_class.new(contenidos: [matrix, titanic], imdb_ids_vistos: [],
                                   imdb_ids_en_lista: ['tt0120338'])

    expect(selector.seleccionar { 1 }).to eq [matrix]
  end
end
