require 'spec_helper'
require 'date'
require_relative '../../dominio/recomendacion_por_genero'
require_relative '../../dominio/opinion_sobre_contenido'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/serie'
require_relative '../../dominio/opinion'

def pelicula(titulo, imdb_id, fecha_alta = Date.new(2026, 11, 1))
  Pelicula.new(
    contenido_data: ContenidoData.new(imdb_id:, titulo:, generos: ['Acción'], anio: 1999,
                                      directores: ['Alguien']), fecha_alta:
  )
end

def opiniones_iguales(imdb_id, opinion, cantidad)
  Array.new(cantidad) { OpinionSobreContenido.new(imdb_id:, opinion:) }
end

def super_likes(imdb_id, cantidad)
  opiniones_iguales(imdb_id, Opinion::SUPER_LIKE, cantidad)
end

def titulos(recomendacion)
  recomendacion.contenidos_recomendados.map(&:titulo)
end

describe RecomendacionPorGenero do
  let(:matrix) { pelicula('Matrix', 'tt0133093') }
  let(:duro_de_matar) { pelicula('Duro de Matar', 'tt0095016', Date.new(2026, 11, 2)) }
  let(:gladiador) { pelicula('Gladiador', 'tt0172495') }
  let(:opiniones) { super_likes('tt0133093', 3) + super_likes('tt0095016', 1) }

  it 'recomienda los dos contenidos con más Super Likes (RG1)' do
    recomendacion = described_class.new(contenidos: [gladiador, duro_de_matar, matrix], opiniones:)

    expect(titulos(recomendacion)).to eq(['Matrix', 'Duro de Matar'])
  end

  it 'no recomienda una pelicula ya vista (RG3)' do
    recomendacion = described_class.new(contenidos: [gladiador, duro_de_matar, matrix], opiniones:,
                                        imdb_ids_vistos: ['tt0133093'])

    expect(titulos(recomendacion)).to eq(['Duro de Matar',
                                          'Gladiador'])
  end

  it 'no recomienda nada si ya vió todo el genero (RG4)' do
    recomendacion = described_class.new(contenidos: [gladiador, duro_de_matar, matrix], opiniones:,
                                        imdb_ids_vistos: %w[tt0133093 tt0095016 tt0172495])

    expect(recomendacion.contenidos_recomendados).to be_empty
  end

  it 'muchos Likes superan a pocos Super Likes (RG10)' do
    votos = super_likes('tt0133093', 4) + opiniones_iguales('tt0095016', Opinion::LIKE, 9)
    recomendacion = described_class.new(contenidos: [matrix, duro_de_matar], opiniones: votos)

    expect(titulos(recomendacion)).to eq(['Duro de Matar', 'Matrix'])
  end

  it 'los Dislikes restan puntaje (RG11)' do
    votos = super_likes('tt0133093',
                        1) + opiniones_iguales('tt0133093', Opinion::DISLIKE,
                                               3) + opiniones_iguales('tt0095016', Opinion::LIKE, 1)
    recomendacion = described_class.new(contenidos: [matrix, duro_de_matar, gladiador],
                                        opiniones: votos)

    expect(titulos(recomendacion)).to eq(['Duro de Matar', 'Gladiador'])
  end

  it 'ante un empate de puntaje recomienda primero el de fecha de alta mas reciente (RG7)' do
    votos = super_likes('tt0133093', 1) + opiniones_iguales('tt0095016', Opinion::LIKE, 2)
    recomendacion = described_class.new(contenidos: [matrix, duro_de_matar], opiniones: votos)

    expect(titulos(recomendacion)).to eq(['Duro de Matar', 'Matrix'])
  end

  it 'no recomienda una serie de la que se vió un capitulo (RG5)' do
    data = ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Acción'], anio: 2017,
                             directores: ['Baran do Odar'])
    dark = Serie.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 1))
    allow(dark).to receive(:imdb_ids).and_return(%w[tt5753856 tt0000101])
    recomendacion = described_class.new(contenidos: [dark, matrix], opiniones: [],
                                        imdb_ids_vistos: ['tt0000101'])

    expect(titulos(recomendacion)).to eq ['Matrix']
  end

  it 'no recomienda un contenido que ya está en la lista para ver (LV13)' do
    recomendacion = described_class.new(contenidos: [gladiador, duro_de_matar, matrix], opiniones:,
                                        imdb_ids_en_lista: ['tt0133093'])

    expect(titulos(recomendacion)).to eq(['Duro de Matar', 'Gladiador'])
  end
end
