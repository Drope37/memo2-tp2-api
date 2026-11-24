require 'spec_helper'
require 'date'
require_relative '../../dominio/novedades_semanales'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../adaptadores/proveedor_de_fecha_fija'
require_relative '../../persistencia/repositorio_contenidos'

describe NovedadesSemanales do
  let(:proveedor_de_fecha) { ProveedorDeFechaFija.new(Date.new(2026, 11, 10)) }
  let(:matrix) do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 7))
  end

  def capitulo_de_dark(imdb_id, temporada, fecha_alta)
    data = CapituloData.new(imdb_id:, titulo: 'Capítulo 1', anio: 2017,
                            directores: ['Baran bo Odar'])
    Capitulo.new(capitulo_data: data, numero: 1, temporada:, fecha_alta:)
  end

  def dark_con(capitulos, fecha_alta: Date.new(2026, 10, 5))
    data = ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
                             anio: 2017, directores: ['Baran bo Odar'])
    Serie.new(contenido_data: data, fecha_alta:, capitulos:)
  end

  it 'son los contenidos cargados en los ultimos 7 dias' do
    repositorio_contenidos = instance_double(RepositorioContenidos,
                                             contenidos_cargados_desde: [matrix],
                                             con_capitulos_cargados_desde: [])
    novedades_semanales = described_class.new(repositorio_contenidos, proveedor_de_fecha)

    expect(novedades_semanales.novedades).to eq [matrix]
    expect(repositorio_contenidos).to have_received(:contenidos_cargados_desde)
      .with(Date.new(2026, 11, 3))
  end

  it 'incluyen los capítulos nuevos de una temporada de un contenido cargado antes' do
    dark = dark_con([capitulo_de_dark('tt0000101', 1, Date.new(2026, 10, 5)),
                     capitulo_de_dark('tt0000201', 2, Date.new(2026, 11, 8))])
    repositorio_contenidos = instance_double(RepositorioContenidos,
                                             contenidos_cargados_desde: [],
                                             con_capitulos_cargados_desde: [dark])
    novedades_semanales = described_class.new(repositorio_contenidos, proveedor_de_fecha)

    expect(novedades_semanales.novedades)
      .to eq [NovedadDeCapitulos.new(contenido: dark, temporada: 2)]
    expect(repositorio_contenidos).to have_received(:con_capitulos_cargados_desde)
      .with(Date.new(2026, 11, 3))
  end

  it 'van de la más reciente a la más antigua, cada temporada con la fecha de sus capítulos' do
    dark = dark_con([capitulo_de_dark('tt0000101', 1, Date.new(2026, 11, 9)),
                     capitulo_de_dark('tt0000201', 2, Date.new(2026, 11, 4))])
    repositorio_contenidos = instance_double(RepositorioContenidos,
                                             contenidos_cargados_desde: [matrix],
                                             con_capitulos_cargados_desde: [dark])
    novedades_semanales = described_class.new(repositorio_contenidos, proveedor_de_fecha)

    expect(novedades_semanales.novedades)
      .to eq [NovedadDeCapitulos.new(contenido: dark, temporada: 1), matrix,
              NovedadDeCapitulos.new(contenido: dark, temporada: 2)]
  end

  it 'no incluyen como capítulos nuevos las temporadas de un contenido cargado en el período' do
    dark = dark_con([capitulo_de_dark('tt0000101', 1, Date.new(2026, 11, 3))],
                    fecha_alta: Date.new(2026, 11, 3))
    repositorio_contenidos = instance_double(RepositorioContenidos,
                                             contenidos_cargados_desde: [dark],
                                             con_capitulos_cargados_desde: [dark])
    novedades_semanales = described_class.new(repositorio_contenidos, proveedor_de_fecha)

    expect(novedades_semanales.novedades).to eq [dark]
  end

  it 'agrupan los capítulos nuevos de una temporada en una novedad con la fecha del último' do
    dark = dark_con([capitulo_de_dark('tt0000201', 2, Date.new(2026, 11, 4)),
                     capitulo_de_dark('tt0000202', 2, Date.new(2026, 11, 9)),
                     capitulo_de_dark('tt0000203', 2, Date.new(2026, 11, 5))])
    repositorio_contenidos = instance_double(RepositorioContenidos,
                                             contenidos_cargados_desde: [],
                                             con_capitulos_cargados_desde: [dark])
    novedades = described_class.new(repositorio_contenidos, proveedor_de_fecha).novedades

    expect(novedades).to eq [NovedadDeCapitulos.new(contenido: dark, temporada: 2)]
    expect(novedades.first.fecha_alta).to eq Date.new(2026, 11, 9)
  end
end
