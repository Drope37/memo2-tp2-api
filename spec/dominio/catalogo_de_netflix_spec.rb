require 'spec_helper'
require 'date'
require_relative '../../dominio/catalogo_de_netflix'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/repositorios'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_generos'

describe CatalogoDeNetflix do
  let(:repositorio_contenidos) do
    instance_double('RepositorioContenidos', save: nil, existe_imdb_id?: false,
                                             existe_pelicula?: false, existe_miniserie?: false,
                                             existe_serie?: false)
  end
  let(:repositorio_generos) do
    instance_double(RepositorioGeneros, habilitados: ['Acción', 'Ciencia ficción', 'Drama'],
                                        existe_nombre?: false, save: 1)
  end
  let(:repositorios) do
    instance_double(Repositorios, contenidos: repositorio_contenidos, generos: repositorio_generos)
  end
  let(:proveedor_de_fecha) do
    instance_double('ProveedorDeFechaReal', fecha_actual: Date.new(2026, 11, 5))
  end
  let(:catalogo) { described_class.new(repositorios:, proveedor_de_fecha:) }
  let(:data_de_matrix) do
    ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                      anio: 1999, directores: ['Wachowski'])
  end
  let(:data_de_chernobyl) do
    ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'], anio: 2019,
                      directores: ['Johan Renck'])
  end
  let(:data_de_dark) do
    ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
                      anio: 2017, directores: ['Baran bo Odar'])
  end

  it 'guarda la película cargada en el repositorio de contenidos' do
    pelicula = catalogo.cargar_pelicula(data_de_matrix)

    expect(repositorio_contenidos).to have_received(:save).with(pelicula)
  end

  it 'rechaza una película si su género dejó de estar habilitado' do
    allow(repositorio_generos).to receive(:habilitados).and_return(['Acción'])

    expect { catalogo.cargar_pelicula(data_de_chernobyl) }
      .to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'guarda la miniserie cargada en el repositorio de contenidos' do
    miniserie = catalogo.cargar_miniserie(data_de_chernobyl)

    expect(repositorio_contenidos).to have_received(:save).with(miniserie)
  end

  it 'carga el primer capitulo de una miniserie existente' do
    miniserie = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta: Date.new(2026, 11, 5))
    capitulo_data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                                     directores: ['Johan Renck'])
    allow(repositorio_contenidos).to receive(:buscar_miniseries_por_imdb_id)
      .with(data_de_chernobyl.imdb_id).and_return([miniserie])
    allow(repositorio_contenidos).to receive(:guardar_capitulo)

    capitulo = catalogo.cargar_capitulo_de_miniserie(data_de_chernobyl.imdb_id, capitulo_data,
                                                     numero: 1)

    expect(capitulo).to be_a(Capitulo)
    expect(capitulo.numero).to eq 1
    expect(capitulo.fecha_alta).to eq Date.new(2026, 11, 5)
    expect(miniserie.capitulos).to include(capitulo)
    expect(repositorio_contenidos).to have_received(:guardar_capitulo).with(miniserie, capitulo)
  end

  it 'carga una serie con todos sus datos' do
    serie = catalogo.cargar_serie(data_de_dark)

    expect(repositorio_contenidos).to have_received(:save).with(serie)
    expect(serie).to be_a(Serie)
    expect(serie.contenido_data).to eq data_de_dark
    expect(serie.fecha_alta).to eq Date.new(2026, 11, 5)
  end

  it 'carga el primer capitulo de una serie en la temporada 1' do
    serie = Serie.new(contenido_data: data_de_dark, fecha_alta: Date.new(2026, 11, 5))
    capitulo_data = CapituloData.new(imdb_id: 'tt5753856-01x01', titulo: 'Secretos', anio: 2017,
                                     directores: ['Baran bo Odar'])
    allow(repositorio_contenidos).to receive(:buscar_series_por_imdb_id)
      .with(data_de_dark.imdb_id).and_return([serie])
    allow(repositorio_contenidos).to receive(:guardar_capitulo)

    capitulo = catalogo.cargar_capitulo_de_serie(data_de_dark.imdb_id, capitulo_data,
                                                 numero: 1, temporada: 1)

    expect(capitulo).to have_attributes(
      imdb_id: 'tt5753856-01x01',
      titulo: 'Secretos',
      anio: 2017,
      directores: ['Baran bo Odar'],
      numero: 1,
      temporada: 1,
      fecha_alta: Date.new(2026, 11, 5)
    )
    expect(serie.capitulos).to include(capitulo)
    expect(repositorio_contenidos).to have_received(:guardar_capitulo).with(serie, capitulo)
  end

  it 'habilita un género nuevo' do
    expect(catalogo.habilitar_genero('Comedia')).to eq 'Comedia'
    expect(repositorio_generos).to have_received(:save).with('Comedia')
  end
end
