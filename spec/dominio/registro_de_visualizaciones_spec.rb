require 'spec_helper'
require 'date'
require_relative '../../dominio/registro_de_visualizaciones'
require_relative '../../dominio/repositorios'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pedidos_de_calificacion'
require_relative '../../dominio/lista_para_ver'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_visualizaciones'

describe RegistroDeVisualizaciones do
  let(:usuario) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 7) }
  let(:fecha_alta) { Date.new(2026, 11, 5) }
  let(:datos_pelicula) do
    ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                      anio: 1999, directores: ['Wachowski'])
  end
  let(:pelicula) { Pelicula.new(contenido_data: datos_pelicula, fecha_alta:) }
  let(:repositorio_contenidos) do
    instance_double(RepositorioContenidos, buscar_por_imdb_id: pelicula)
  end
  let(:repositorio_usuarios) do
    instance_double(RepositorioUsuarios, buscar_por_email: usuario)
  end
  let(:repositorio_visualizaciones) { instance_double(RepositorioVisualizaciones, save: nil) }
  let(:repositorios) do
    instance_double(Repositorios, contenidos: repositorio_contenidos,
                                  usuarios: repositorio_usuarios,
                                  visualizaciones: repositorio_visualizaciones)
  end
  let(:pedidos) do
    instance_double(PedidosDeCalificacion, al_ver: nil, al_ver_capitulo_de: nil)
  end
  let(:lista_para_ver) { instance_double(ListaParaVer, al_ver: nil) }
  let(:registro) { described_class.new(repositorios, pedidos, lista_para_ver) }
  let(:capitulo) do
    datos = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                             directores: ['Johan Renck'])
    Capitulo.new(capitulo_data: datos, numero: 1, fecha_alta:)
  end

  it 'guarda la visualización de una película y avisa que fue vista' do
    visualizacion = registro.registrar(email: usuario.email, imdb_id: pelicula.imdb_id)

    expect(visualizacion).to have_attributes(usuario:, contenido: pelicula)
    expect(repositorio_visualizaciones).to have_received(:save).with(visualizacion)
    expect(pedidos).to have_received(:al_ver).with(usuario, pelicula)
  end

  it 'saca de la lista para ver del usuario lo que vio' do
    registro.registrar(email: usuario.email, imdb_id: pelicula.imdb_id)

    expect(lista_para_ver).to have_received(:al_ver).with(usuario, pelicula)
  end

  it 'rechaza la visualización de un contenido inexistente sin guardarla' do
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt9999999').and_return(nil)

    expect { registro.registrar(email: usuario.email, imdb_id: 'tt9999999') }
      .to raise_error(ContenidoInexistenteError)
    expect(repositorio_visualizaciones).not_to have_received(:save)
  end

  it 'rechaza la visualización de una serie entera sin guardarla' do
    datos = ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Drama'],
                              anio: 2017, directores: ['Baran bo Odar'])
    serie = Serie.new(contenido_data: datos, fecha_alta:)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with(serie.imdb_id)
                                                                 .and_return(serie)

    expect { registro.registrar(email: usuario.email, imdb_id: serie.imdb_id) }
      .to raise_error(ContenidoNoVisualizableError)
    expect(repositorio_visualizaciones).not_to have_received(:save)
  end

  it 'rechaza la visualización de un usuario inexistente sin guardarla' do
    allow(repositorio_usuarios).to receive(:buscar_por_email).with('pedro@mail.com').and_return(nil)

    expect { registro.registrar(email: 'pedro@mail.com', imdb_id: pelicula.imdb_id) }
      .to raise_error(MailNoRegistradoError)
    expect(repositorio_visualizaciones).not_to have_received(:save)
  end

  it 'avisa cuando se ve un capítulo de una miniserie' do
    miniserie = Miniserie.new(contenido_data: datos_pelicula, fecha_alta:)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with(capitulo.imdb_id)
                                                                 .and_return(capitulo)
    allow(repositorio_contenidos).to receive(:buscar_contenido_de_un_capitulo)
      .with(capitulo.imdb_id).and_return(miniserie)

    registro.registrar(email: usuario.email, imdb_id: capitulo.imdb_id)

    expect(pedidos).to have_received(:al_ver).with(usuario, capitulo)
    expect(pedidos).to have_received(:al_ver_capitulo_de).with(usuario, miniserie)
  end

  it 'avisa cuando se ve un capítulo de una serie' do
    serie = Serie.new(contenido_data: datos_pelicula, fecha_alta:)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with(capitulo.imdb_id)
                                                                 .and_return(capitulo)
    allow(repositorio_contenidos).to receive(:buscar_contenido_de_un_capitulo)
      .with(capitulo.imdb_id).and_return(serie)

    registro.registrar(email: usuario.email, imdb_id: capitulo.imdb_id)

    expect(pedidos).to have_received(:al_ver).with(usuario, capitulo)
    expect(pedidos).to have_received(:al_ver_capitulo_de).with(usuario, serie)
    expect(repositorio_contenidos).to have_received(:buscar_contenido_de_un_capitulo)
      .with(capitulo.imdb_id).once
  end

  context 'cuando se ve un capítulo de una miniserie que está en la lista para ver' do
    let(:miniserie) { Miniserie.new(contenido_data: datos_pelicula, fecha_alta:) }
    let(:capitulo_siguiente) do
      datos = CapituloData.new(imdb_id: 'tt8162429', titulo: 'Please Remain Calm', anio: 2019,
                               directores: ['Johan Renck'])
      Capitulo.new(capitulo_data: datos, numero: 2, fecha_alta:)
    end

    before do
      miniserie.agregar_capitulo(capitulo)
      miniserie.agregar_capitulo(capitulo_siguiente)
      allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with(capitulo.imdb_id)
                                                                   .and_return(capitulo)
      allow(repositorio_contenidos).to receive(:buscar_contenido_de_un_capitulo)
        .with(capitulo.imdb_id).and_return(miniserie)
      allow(repositorio_visualizaciones).to receive(:vio?)
        .with(usuario_id: 7, imdb_id: capitulo.imdb_id).and_return(true)
    end

    it 'la saca de la lista si el usuario ya vio todos sus capítulos' do
      allow(repositorio_visualizaciones).to receive(:vio?)
        .with(usuario_id: 7, imdb_id: capitulo_siguiente.imdb_id).and_return(true)

      registro.registrar(email: usuario.email, imdb_id: capitulo.imdb_id)

      expect(lista_para_ver).to have_received(:al_ver).with(usuario, miniserie)
    end

    it 'no la saca de la lista si falta ver algún capítulo' do
      allow(repositorio_visualizaciones).to receive(:vio?)
        .with(usuario_id: 7, imdb_id: capitulo_siguiente.imdb_id).and_return(false)

      registro.registrar(email: usuario.email, imdb_id: capitulo.imdb_id)

      expect(lista_para_ver).not_to have_received(:al_ver).with(usuario, miniserie)
    end
  end
  
  context 'cuando se ve un capítulo de una serie que está en la lista para ver' do
    let(:serie) { Serie.new(contenido_data: datos_pelicula, fecha_alta:) }
    let(:capitulo_de_otra_temporada) do
      datos = CapituloData.new(imdb_id: 'tt8162430', titulo: 'Capítulo de la temporada 2',
                               anio: 2020, directores: ['Johan Renck'])
      Capitulo.new(capitulo_data: datos, numero: 1, temporada: 2, fecha_alta:)
    end

    before do
      serie.agregar_capitulo(capitulo)
      serie.agregar_capitulo(capitulo_de_otra_temporada)
      allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with(capitulo.imdb_id)
                                                                   .and_return(capitulo)
      allow(repositorio_contenidos).to receive(:buscar_contenido_de_un_capitulo)
        .with(capitulo.imdb_id).and_return(serie)
      allow(repositorio_visualizaciones).to receive(:vio?)
        .with(usuario_id: 7, imdb_id: capitulo.imdb_id).and_return(true)
    end

    it 'la saca de la lista si el usuario ya vio todos sus capítulos' do
      allow(repositorio_visualizaciones).to receive(:vio?)
        .with(usuario_id: 7, imdb_id: capitulo_de_otra_temporada.imdb_id).and_return(true)

      registro.registrar(email: usuario.email, imdb_id: capitulo.imdb_id)

      expect(lista_para_ver).to have_received(:al_ver).with(usuario, serie)
    end

    it 'no la saca de la lista si completó una temporada pero le falta otra' do
      allow(repositorio_visualizaciones).to receive(:vio?)
        .with(usuario_id: 7, imdb_id: capitulo_de_otra_temporada.imdb_id).and_return(false)

      registro.registrar(email: usuario.email, imdb_id: capitulo.imdb_id)

      expect(lista_para_ver).not_to have_received(:al_ver).with(usuario, serie)
    end
  end
  it 'registra la visualización de un capítulo aunque no encuentre su contenido padre' do
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with(capitulo.imdb_id)
                                                                 .and_return(capitulo)
    allow(repositorio_contenidos).to receive(:buscar_contenido_de_un_capitulo)
      .with(capitulo.imdb_id).and_return(nil)

    visualizacion = registro.registrar(email: usuario.email, imdb_id: capitulo.imdb_id)

    expect(visualizacion).to have_attributes(contenido: capitulo)
    expect(pedidos).not_to have_received(:al_ver_capitulo_de)
  end
end
