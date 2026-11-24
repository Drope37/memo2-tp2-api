require 'spec_helper'
require 'date'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/opciones_de_contenido'
require_relative '../../dominio/novedad_de_capitulos'
require_relative '../../presentacion/mapeadores_http'

describe 'opciones_de_contenido_a_json' do
  let(:fecha_alta) { Date.new(2026, 11, 5) }
  let(:pelicula) do
    datos = ContenidoData.new(imdb_id: 'tt0054215', titulo: 'Psicosis', generos: ['Drama'],
                              anio: 1960, directores: ['Alfred Hitchcock'])
    Pelicula.new(contenido_data: datos, fecha_alta:)
  end
  let(:serie) do
    datos = ContenidoData.new(imdb_id: 'tt5000001', titulo: 'Psicosis', generos: ['Drama'],
                              anio: 2017, directores: ['Juan Pérez'])
    Serie.new(contenido_data: datos, fecha_alta:)
  end
  let(:miniserie) do
    datos = ContenidoData.new(imdb_id: 'tt5000002', titulo: 'Psicosis', generos: ['Drama'],
                              anio: 2019, directores: ['Ana Gómez'])
    Miniserie.new(contenido_data: datos, fecha_alta:)
  end

  it 'informa el tipo de cada opción, aunque sean de tipos distintos' do
    opciones = OpcionesDeContenido.new(contenidos: [pelicula, serie, miniserie])

    expect(opciones_de_contenido_a_json(opciones).map { |opcion| opcion[:tipo] })
      .to eq %w[pelicula serie miniserie]
  end
end

describe 'recomendacion_a_json' do
  it 'incluye el imdb id del contenido, para poder agregarlo a la lista para ver' do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))

    expect(recomendacion_a_json(matrix))
      .to eq(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'])
  end
end

describe 'novedad_a_json' do
  it 'informa la temporada de una novedad de capítulos nuevos' do
    datos = ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
                              anio: 2017, directores: ['Baran bo Odar'])
    dark = Serie.new(contenido_data: datos, fecha_alta: Date.new(2026, 10, 5))

    expect(novedad_a_json(NovedadDeCapitulos.new(contenido: dark, temporada: 2)))
      .to eq(titulo: 'Dark', generos: ['Ciencia ficción'], capitulos_nuevos: true, temporada: 2)
  end

  it 'informa que la novedad de un contenido no es de capítulos nuevos ni tiene temporada' do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    matrix = Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))

    expect(novedad_a_json(matrix))
      .to eq(titulo: 'Matrix', generos: ['Acción'], capitulos_nuevos: false, temporada: nil)
  end

  it 'no informa temporada en los capítulos nuevos de una miniserie' do
    datos = ContenidoData.new(imdb_id: 'tt7366338', titulo: 'Chernobyl', generos: ['Drama'],
                              anio: 2019, directores: ['Johan Renck'])
    chernobyl = Miniserie.new(contenido_data: datos, fecha_alta: Date.new(2026, 10, 5))

    expect(novedad_a_json(NovedadDeCapitulos.new(contenido: chernobyl, temporada: 1)))
      .to eq(titulo: 'Chernobyl', generos: ['Drama'], capitulos_nuevos: true, temporada: nil)
  end
end
