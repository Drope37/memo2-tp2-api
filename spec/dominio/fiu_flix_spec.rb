require 'spec_helper'
require 'date'
require_relative '../../dominio/fiu_flix'
require_relative '../../dominio/pelicula_data'
require_relative '../../dominio/miniserie_data'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_usuarios'

describe FiuFlix do
  let(:repositorio_contenidos) { instance_double('RepositorioContenidos', save: nil) }
  let(:repositorio_usuarios) do
    instance_double('RepositorioUsuarios', save: nil, buscar_por_telegram_id: nil)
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
    PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                     anio: 1999, directores: ['Wachowski'])
  end
  let(:data_de_chernobyl) do
    MiniserieData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'], anio: 2019,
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
    pelicula_data = PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Comedia'],
                                     anio: 1999, directores: ['Wachowski'])
    expect { fiu_flix.cargar_pelicula(pelicula_data) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza la pelicula si uno de sus generos no está configurado en el sistema' do
    pelicula_data = PeliculaData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                                     generos: %w[Acción Comedia],
                                     anio: 1999, directores: ['Wachowski'])
    expect { fiu_flix.cargar_pelicula(pelicula_data) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'carga varias peliculas a la vez' do
    data_de_titanic = PeliculaData.new(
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

  it 'rechaza registrar una cuenta de Telegram que ya está registrada' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)

    expect { fiu_flix.registrar_usuario(telegram_id: 1001, email: 'otro@mail.com') }
      .to raise_error(CuentaYaRegistradaError)
    expect(repositorio_usuarios).not_to have_received(:save)
  end

  it 'guarda la miniserie cargada en el repositorio de contenidos' do
    miniserie = fiu_flix.cargar_miniserie(data_de_chernobyl)
    expect(repositorio_contenidos).to have_received(:save).with(miniserie)
  end

  it 'rechaza una miniserie con un género no configurado en el sistema' do
    miniserie_data = MiniserieData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl',
                                       generos: ['Comedia'], anio: 2019,
                                       directores: ['Johan Renck'])
    expect { fiu_flix.cargar_miniserie(miniserie_data) }.to raise_error(GeneroNoConfiguradoError)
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
    data_de_gambito = MiniserieData.new(
      imdb_id: 'tt10048342', titulo: 'Gambito de dama', generos: ['Drama'],
      anio: 2020, directores: ['Scott Frank']
    )
    miniseries = fiu_flix.cargar_miniseries([data_de_chernobyl, data_de_gambito])
    expect(miniseries.map(&:titulo)).to contain_exactly('Chernobyl', 'Gambito de dama')
    expect(repositorio_contenidos).to have_received(:save).twice
  end
end
