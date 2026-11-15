require 'spec_helper'
require 'date'
require_relative '../../dominio/recomendacion_por_genero'
require_relative '../../dominio/opinion_sobre_contenido'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'

def pelicula(titulo, imdb_id)
  Pelicula.new(
    contenido_data: ContenidoData.new(imdb_id:, titulo:, generos: ['Acción'], anio: 1999,
                                      directores: ['Alguien']), fecha_alta: Date.new(2026, 11, 1)
  )
end

def super_likes(imdb_id, cantidad)
  Array.new(cantidad) { OpinionSobreContenido.new(imdb_id:, opinion: Opinion::SUPER_LIKE) }
end

describe RecomendacionPorGenero do
  let(:matrix) { pelicula('Matrix', 'tt0133093') }
  let(:duro_de_matar) { pelicula('Duro de Matar', 'tt0095016') }
  let(:gladiador) { pelicula('Gladiador', 'tt0172495') }
  let(:opiniones) { super_likes('tt0133093', 3) + super_likes('tt0095016', 1) }

  it 'recomienda los dos contenidos con más Super Likes (RG1)' do
    recomendacion = described_class.new(contenidos: [gladiador, duro_de_matar, matrix], opiniones:)

    expect(recomendacion.contenidos_recomendados.map(&:titulo)).to eq(['Matrix', 'Duro de Matar'])
  end

  it 'no recomienda una pelicula ya vista (RG3)' do
    recomendacion = described_class.new(contenidos: [gladiador, duro_de_matar, matrix], opiniones:,
                                        imdb_ids_vistos: ['tt0133093'])

    expect(recomendacion.contenidos_recomendados.map(&:titulo)).to eq(['Duro de Matar',
                                                                       'Gladiador'])
  end

  it 'no recomienda nada si ya vió todo el genero (RG4)' do
    recomendacion = described_class.new(contenidos: [gladiador, duro_de_matar, matrix], opiniones:,
                                        imdb_ids_vistos: %w[tt0133093 tt0095016 tt0172495])

    expect(recomendacion.contenidos_recomendados).to be_empty
  end
end
