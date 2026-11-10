require 'spec_helper'
require 'date'
require_relative '../../dominio/fiu_flix'
require_relative '../../dominio/contenido_data'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_usuarios'

describe FiuFlix do
  let(:repositorio_contenidos) { instance_double('RepositorioContenidos', save: nil) }
  let(:repositorio_usuarios) do
    instance_double('RepositorioUsuarios', save: nil, buscar_por_telegram_id: nil,
                                           buscar_por_email: nil)
  end
  let(:proveedor_de_fecha) do
    instance_double('ProveedorDeFechaReal', fecha_actual: Date.new(2026, 11, 5))
  end
  let(:generos) { ['Acción', 'Ciencia ficción', 'Drama'] }
  let(:fiu_flix) do
    described_class.new(repositorio_contenidos:, repositorio_usuarios:, proveedor_de_fecha:,
                        generos:)
  end
  let(:data_de_matrix) do
    ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                      anio: 1999, directores: ['Wachowski'])
  end
  let(:data_de_chernobyl) do
    ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'], anio: 2019,
                      directores: ['Johan Renck'])
  end

  it 'guarda la película cargada en el repositorio de contenidos' do
    pelicula = fiu_flix.cargar_pelicula(data_de_matrix)
    expect(repositorio_contenidos).to have_received(:save).with(pelicula)
  end

  it 'registra como fecha de alta la fecha actual' do
    pelicula = fiu_flix.cargar_pelicula(data_de_matrix)
    expect(pelicula.fecha_alta).to eq Date.new(2026, 11, 5)
  end

  before do
    allow(repositorio_contenidos).to receive(:existe_pelicula?).and_return(false)
    allow(repositorio_contenidos).to receive(:existe_miniserie?).and_return(false)
  end

  it 'rechaza el alta de una pelicula que ya existe en el sistema' do
    allow(repositorio_contenidos).to receive(:existe_pelicula?).and_return(true)

    expect { fiu_flix.cargar_pelicula(data_de_matrix) }.to raise_error(PeliculaYaRegistradaError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza una pelicula con un género no configurado en el sistema' do
    contenido_data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Comedia'],
                                       anio: 1999, directores: ['Wachowski'])
    expect { fiu_flix.cargar_pelicula(contenido_data) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza la pelicula si uno de sus generos no está configurado en el sistema' do
    contenido_data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                                       generos: %w[Acción Comedia],
                                       anio: 1999, directores: ['Wachowski'])
    expect { fiu_flix.cargar_pelicula(contenido_data) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'carga varias peliculas a la vez' do
    data_de_titanic = ContenidoData.new(
      imdb_id: 'tt0120338', titulo: 'Titanic', generos: ['Drama'],
      anio: 1997, directores: ['James Cameron']
    )
    peliculas = fiu_flix.cargar_peliculas([data_de_titanic, data_de_matrix])
    expect(peliculas.size).to eq 2
    expect(peliculas.map(&:titulo)).to contain_exactly('Titanic', 'Matrix')
    expect(repositorio_contenidos).to have_received(:save).twice
  end

  it 'guarda el usuario registrado en el repositorio de usuarios' do
    usuario = fiu_flix.registrar_usuario(telegram_id: 1001, email: 'juan@mail.com')

    expect(repositorio_usuarios).to have_received(:save).with(usuario)
  end

  it 'busca al usuario por su cuenta de Telegram en el repositorio de usuarios' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)

    expect(fiu_flix.usuario_de_telegram(1001)).to eq juan
  end

  it 'guarda la miniserie cargada en el repositorio de contenidos' do
    miniserie = fiu_flix.cargar_miniserie(data_de_chernobyl)
    expect(repositorio_contenidos).to have_received(:save).with(miniserie)
  end

  it 'rechaza una miniserie con un género no configurado en el sistema' do
    contenido_data = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl',
                                       generos: ['Comedia'], anio: 2019,
                                       directores: ['Johan Renck'])
    expect { fiu_flix.cargar_miniserie(contenido_data) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza una miniserie ya registrada' do
    allow(repositorio_contenidos)
      .to receive(:existe_miniserie?).with(data_de_chernobyl).and_return(true)

    expect do
      fiu_flix.cargar_miniserie(data_de_chernobyl)
    end.to raise_error(MiniserieYaRegistradaError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'carga varias miniseries a la vez' do
    data_de_gambito = ContenidoData.new(
      imdb_id: 'tt10048342', titulo: 'Gambito de dama', generos: ['Drama'],
      anio: 2020, directores: ['Scott Frank']
    )
    miniseries = fiu_flix.cargar_miniseries([data_de_chernobyl, data_de_gambito])
    expect(miniseries.map(&:titulo)).to contain_exactly('Chernobyl', 'Gambito de dama')
    expect(repositorio_contenidos).to have_received(:save).twice
  end

  it 'carga el primer capitulo de una miniserie existente' do
    miniserie = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta: Date.new(2026, 11, 5))
    capitulo_data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                                     directores: ['Johan Renck'])
    allow(repositorio_contenidos).to receive(:buscar_miniserie_por_data)
      .with(data_de_chernobyl).and_return(miniserie)
    allow(repositorio_contenidos).to receive(:guardar_capitulo)

    capitulo = fiu_flix.cargar_capitulo_de_miniserie(data_de_chernobyl, capitulo_data, numero: 1)

    expect(capitulo).to be_a(Capitulo)
    expect(capitulo.numero).to eq 1
    expect(capitulo.fecha_alta).to eq Date.new(2026, 11, 5)
    expect(miniserie.capitulos).to include(capitulo)
    expect(repositorio_contenidos).to have_received(:guardar_capitulo).with(miniserie, capitulo)
  end

  it 'devuelve como novedades semanales los contenidos del repositorio' do
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 2))
    allow(repositorio_contenidos).to receive(:all).and_return([matrix])

    expect(fiu_flix.novedades_semanales).to eq [matrix]
  end

  it 'rechaza un capítulo si la miniserie no existe' do
    capitulo_data = CapituloData.new(
      imdb_id: 'tt8162428', titulo: '1:23:45',
      anio: 2019, directores: ['Johan Renck']
    )
    allow(repositorio_contenidos).to receive(:buscar_miniserie_por_data)
      .with(data_de_chernobyl).and_return(nil)
    allow(repositorio_contenidos).to receive(:guardar_capitulo)

    expect do
      fiu_flix.cargar_capitulo_de_miniserie(data_de_chernobyl, capitulo_data, numero: 1)
    end.to raise_error(ContenidoInexistenteError)

    expect(repositorio_contenidos).not_to have_received(:guardar_capitulo)
  end

  it 'deja afuera de las novedades semanales lo cargado hace más de 7 días' do
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 10, 29))
    chernobyl = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta: Date.new(2026, 10, 28))
    allow(repositorio_contenidos).to receive(:all).and_return([matrix, chernobyl])

    expect(fiu_flix.novedades_semanales.map(&:titulo)).to eq ['Matrix']
  end
end
