require 'spec_helper'
require 'date'
require_relative '../../dominio/fiu_flix'
require_relative '../../dominio/contenido_data'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_visualizaciones'
require_relative '../../persistencia/repositorio_calificaciones_pendientes'
require_relative '../../persistencia/repositorio_calificaciones'
require_relative '../../adaptadores/proveedor_de_informacion_omdb'
require_relative '../../persistencia/repositorio_generos'

describe FiuFlix do
  let(:repositorio_contenidos) do
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5))
    instance_double('RepositorioContenidos', save: nil, buscar_por_imdb_id: matrix,
                                             existe_imdb_id?: false)
  end
  let(:repositorio_usuarios) do
    instance_double('RepositorioUsuarios', save: nil, buscar_por_telegram_id: nil,
                                           buscar_por_email: nil)
  end
  let(:repositorio_visualizaciones) do
    instance_double('RepositorioVisualizaciones', save: nil, vio?: true)
  end
  let(:repositorio_calificaciones_pendientes) do
    instance_double('RepositorioCalificacionesPendientes', save: nil, borrar: nil, existe?: false)
  end
  let(:repositorio_calificaciones) do
    instance_double('RepositorioCalificaciones', save: nil, calificada?: false)
  end
  let(:repositorio_generos) do
    instance_double(RepositorioGeneros, habilitados: generos)
  end
  let(:proveedor_de_fecha) do
    instance_double('ProveedorDeFechaReal', fecha_actual: Date.new(2026, 11, 5))
  end
  let(:generos) { ['Acción', 'Ciencia ficción', 'Drama'] }
  let(:repositorios) do
    Repositorios.new(contenidos: repositorio_contenidos, usuarios: repositorio_usuarios,
                     visualizaciones: repositorio_visualizaciones,
                     calificaciones_pendientes: repositorio_calificaciones_pendientes,
                     calificaciones: repositorio_calificaciones,
                     generos: repositorio_generos)
  end
  let(:proveedor_de_informacion) { instance_double('ProveedorDeInformacionOmdb') }
  let(:fiu_flix) do
    described_class.new(repositorios:, proveedor_de_fecha:, proveedor_de_informacion:)
  end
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
    allow(repositorio_contenidos).to receive(:existe_serie?).and_return(false)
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

  it 'rechaza una película si su género dejó de estar habilitado' do
    allow(repositorio_generos).to receive(:habilitados).and_return(['Acción'])

    expect { fiu_flix.cargar_pelicula(data_de_chernobyl) }
      .to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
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

  it 'carga el primer capitulo de una miniserie existente' do
    miniserie = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta: Date.new(2026, 11, 5))
    capitulo_data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                                     directores: ['Johan Renck'])
    allow(repositorio_contenidos).to receive(:buscar_miniseries_por_imdb_id)
      .with(data_de_chernobyl.imdb_id).and_return([miniserie])
    allow(repositorio_contenidos).to receive(:guardar_capitulo)

    capitulo = fiu_flix.cargar_capitulo_de_miniserie(data_de_chernobyl.imdb_id, capitulo_data,
                                                     numero: 1)

    expect(capitulo).to be_a(Capitulo)
    expect(capitulo.numero).to eq 1
    expect(capitulo.fecha_alta).to eq Date.new(2026, 11, 5)
    expect(miniserie.capitulos).to include(capitulo)
    expect(repositorio_contenidos).to have_received(:guardar_capitulo).with(miniserie, capitulo)
  end

  it 'rechaza un capítulo si la miniserie no existe' do
    capitulo_data = CapituloData.new(
      imdb_id: 'tt8162428', titulo: '1:23:45',
      anio: 2019, directores: ['Johan Renck']
    )
    allow(repositorio_contenidos).to receive(:buscar_miniseries_por_imdb_id)
      .with(data_de_chernobyl.imdb_id).and_return([])
    allow(repositorio_contenidos).to receive(:guardar_capitulo)

    expect do
      fiu_flix.cargar_capitulo_de_miniserie(data_de_chernobyl.imdb_id, capitulo_data, numero: 1)
    end.to raise_error(ContenidoInexistenteError)

    expect(repositorio_contenidos).not_to have_received(:guardar_capitulo)
  end

  it 'pide como novedades semanales los contenidos cargados desde hace 7 días' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 10, 29))
    allow(repositorio_contenidos).to receive(:contenidos_cargados_desde)
      .with(Date.new(2026, 10, 29)).and_return([matrix])

    expect(fiu_flix.novedades_semanales(1001)).to eq [matrix]
  end

  it 'no da novedades semanales a una cuenta de Telegram no registrada' do
    expect { fiu_flix.novedades_semanales(3003) }.to raise_error(CuentaNoRegistradaError)
  end

  it 'carga una serie con todos sus datos' do
    serie = fiu_flix.cargar_serie(data_de_dark)

    expect(repositorio_contenidos).to have_received(:save).with(serie)
    expect(serie).to be_a(Serie)
    expect(serie.contenido_data).to eq data_de_dark
    expect(serie.fecha_alta).to eq Date.new(2026, 11, 5)
  end

  it 'rechaza una serie con un género no configurado' do
    datos = ContenidoData.new(
      imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Comedia'],
      anio: 2017, directores: ['Baran bo Odar']
    )

    expect { fiu_flix.cargar_serie(datos) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza una serie ya registrada' do
    allow(repositorio_contenidos).to receive(:existe_serie?)
      .with(data_de_dark).and_return(true)

    expect { fiu_flix.cargar_serie(data_de_dark) }.to raise_error(SerieYaRegistradaError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'carga el primer capitulo de una serie en la temporada 1' do
    serie = Serie.new(contenido_data: data_de_dark, fecha_alta: Date.new(2026, 11, 5))
    capitulo_data = CapituloData.new(imdb_id: 'tt5753856-01x01', titulo: 'Secretos', anio: 2017,
                                     directores: ['Baran bo Odar'])
    allow(repositorio_contenidos).to receive(:buscar_series_por_imdb_id)
      .with(data_de_dark.imdb_id).and_return([serie])
    allow(repositorio_contenidos).to receive(:guardar_capitulo)

    capitulo = fiu_flix.cargar_capitulo_de_serie(data_de_dark.imdb_id, capitulo_data, numero: 1,
                                                                                      temporada: 1)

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

  it 'registra la visualización del usuario con el mail informado' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 7)
    allow(repositorio_usuarios).to receive(:buscar_por_email).with('juan@mail.com').and_return(juan)

    visualizacion = fiu_flix.registrar_visualizacion(email: 'juan@mail.com', imdb_id: 'tt0133093')

    expect(repositorio_visualizaciones).to have_received(:save).with(visualizacion)
    expect([visualizacion.usuario_id, visualizacion.imdb_id]).to eq [7, 'tt0133093']
  end

  it 'rechaza la visualización de una serie entera' do
    dark = Serie.new(contenido_data: data_de_dark, fecha_alta: Date.new(2026, 11, 5))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt5753856').and_return(dark)

    expect { fiu_flix.registrar_visualizacion(email: 'juan@mail.com', imdb_id: 'tt5753856') }
      .to raise_error(ContenidoNoVisualizableError)
    expect(repositorio_visualizaciones).not_to have_received(:save)
  end

  it 'rechaza la visualización de un mail no registrado' do
    expect { fiu_flix.registrar_visualizacion(email: 'pedro@mail.com', imdb_id: 'tt0133093') }
      .to raise_error(MailNoRegistradoError)
    expect(repositorio_visualizaciones).not_to have_received(:save)
  end

  it 'rechaza la visualización de un contenido que no existe' do
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt9999999').and_return(nil)

    expect { fiu_flix.registrar_visualizacion(email: 'juan@mail.com', imdb_id: 'tt9999999') }
      .to raise_error(ContenidoInexistenteError)
    expect(repositorio_visualizaciones).not_to have_received(:save)
  end

  it 'deja pendiente la calificación al registrar la visualización de una película' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    allow(repositorio_usuarios).to receive(:buscar_por_email).with('juan@mail.com').and_return(juan)

    fiu_flix.registrar_visualizacion(email: 'juan@mail.com', imdb_id: 'tt0133093')

    expect(repositorio_calificaciones_pendientes).to have_received(:save)
  end

  it 'registra la calificación de una película' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)

    fiu_flix.calificar(telegram_id: 1001, imdb_id: 'tt0133093', puntaje: 4)

    expect(repositorio_calificaciones).to have_received(:save)
  end

  it 'devuelve las calificaciones pendientes sin preguntar' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5))
    pendiente = CalificacionPendiente.new(usuario: juan, contenido: matrix)
    allow(repositorio_calificaciones_pendientes).to receive(:sin_preguntar).and_return([pendiente])

    expect(fiu_flix.pendientes_sin_preguntar).to eq [pendiente]
  end

  it 'marca una calificación pendiente como preguntada' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5))
    pendiente = CalificacionPendiente.new(usuario: juan, contenido: matrix, id: 7)
    allow(repositorio_calificaciones_pendientes).to receive(:find).with(7).and_return(pendiente)
    preguntada_al_guardar = nil
    allow(repositorio_calificaciones_pendientes).to receive(:save) do |guardada|
      preguntada_al_guardar = guardada.preguntada?
    end

    fiu_flix.marcar_pendiente_como_preguntada(7)

    expect(preguntada_al_guardar).to be true
  end

  it 'calcula la opinión de un usuario sobre un contenido con todas sus calificaciones' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 7)
    allow(repositorio_usuarios).to receive(:buscar_por_email)
      .with('juan@mail.com').and_return(juan)
    allow(repositorio_calificaciones).to receive(:puntajes_de)
      .with(usuario_id: 7).and_return([5, 5, 4, 4, 4, 4, 3, 3, 2, 2])
    allow(repositorio_calificaciones).to receive(:puntaje_de)
      .with(usuario_id: 7, imdb_id: 'tt0133093').and_return(4)

    resultado = fiu_flix.opinion_sobre_contenido(
      email: 'juan@mail.com', imdb_id: 'tt0133093'
    )

    expect(resultado).to have_attributes(
      imdb_id: 'tt0133093', opinion: Opinion::LIKE
    )
  end

  it 'pide calificar la miniserie al informar la visualización de todos sus capítulos' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 7)
    data_capitulo = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                                     directores: ['Johan Renck'])
    capitulo = Capitulo.new(capitulo_data: data_capitulo, numero: 1,
                            fecha_alta: Date.new(2026, 11, 5))
    miniserie = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta: Date.new(2026, 11, 5),
                              capitulos: [capitulo])

    allow(repositorio_usuarios).to receive(:buscar_por_email).with(juan.email).and_return(juan)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with(capitulo.imdb_id).and_return(capitulo)
    allow(repositorio_contenidos).to receive(:buscar_miniserie_de_un_capitulo)
      .with(capitulo.imdb_id).and_return(miniserie)

    fiu_flix.registrar_visualizacion(email: juan.email, imdb_id: capitulo.imdb_id)

    expect(repositorio_calificaciones_pendientes)
      .to have_received(:save).with(have_attributes(imdb_id: miniserie.imdb_id))
  end

  it 'deja pendiente calificar una serie al ver el único capítulo cargado de una temporada' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 7)
    datos_capitulo = CapituloData.new(imdb_id: 'tt5753856-01x01', titulo: 'Secretos', anio: 2017,
                                      directores: ['Baran bo Odar'])
    capitulo = Capitulo.new(capitulo_data: datos_capitulo, numero: 1, temporada: 1,
                            fecha_alta: Date.new(2026, 11, 5))
    serie = Serie.new(contenido_data: data_de_dark, fecha_alta: Date.new(2026, 11, 5),
                      capitulos: [capitulo])

    allow(repositorio_usuarios).to receive(:buscar_por_email).with(juan.email).and_return(juan)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with(capitulo.imdb_id).and_return(capitulo)
    allow(repositorio_contenidos).to receive(:buscar_miniserie_de_un_capitulo)
      .with(capitulo.imdb_id).and_return(nil)
    allow(repositorio_contenidos).to receive(:buscar_serie_de_un_capitulo)
      .with(capitulo.imdb_id).and_return(serie)

    fiu_flix.registrar_visualizacion(email: juan.email, imdb_id: capitulo.imdb_id)

    expect(repositorio_calificaciones_pendientes)
      .to have_received(:save).with(have_attributes(imdb_id: serie.imdb_id))
  end

  it 'recomienda los contenidos del género según las opiniones de los usuarios' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 1))
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:del_genero).with('Acción').and_return([matrix])
    allow(repositorio_calificaciones).to receive(:puntajes_por_usuario)
      .and_return({ 2 => { matrix.imdb_id => 5 } })
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos).and_return([])

    expect(fiu_flix.recomendacion_por_genero(telegram_id: 1001, genero: 'Acción')).to eq [matrix]
  end

  it 'no recomienda lo que el usuario ya vió' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 1))
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:del_genero).with('Acción').and_return([matrix])
    allow(repositorio_calificaciones).to receive(:puntajes_por_usuario)
      .and_return({})
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos).with(usuario_id: 1)
                                                                   .and_return([matrix.imdb_id])

    expect(fiu_flix.recomendacion_por_genero(telegram_id: 1001, genero: 'Acción')).to be_empty
  end

  it 'no recomienda un género no configurado' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)

    expect { fiu_flix.recomendacion_por_genero(telegram_id: 1001, genero: 'Comedia') }
      .to raise_error(GeneroNoConfiguradoError)
  end

  it 'no recomienda a una cuenta de Telegram no registrada' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(3003).and_return(nil)

    expect { fiu_flix.recomendacion_por_genero(telegram_id: 3003, genero: 'Acción') }
      .to raise_error(CuentaNoRegistradaError)
  end

  it 'reconoce el género pedido sin importar mayúsculas' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1)
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:del_genero).and_return([])
    allow(repositorio_calificaciones).to receive(:puntajes_por_usuario).and_return({})
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos).and_return([])

    fiu_flix.recomendacion_por_genero(telegram_id: 1001, genero: 'ACCIÓN')

    expect(repositorio_contenidos).to have_received(:del_genero).with('Acción')
  end

  it 'pide al proveedor la información del contenido que tiene el título pedido' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5))
    allow(repositorio_contenidos).to receive(:buscar_por_titulo).with('Matrix').and_return([matrix])
    allow(proveedor_de_informacion).to receive(:informacion_de).with('tt0133093')
                                                               .and_return(:informacion_de_matrix)

    expect(fiu_flix.informacion_de_contenido(titulo: 'Matrix', telegram_id: 1001))
      .to eq :informacion_de_matrix
  end

  it 'rechaza una película con un imdb id ya registrado' do
    allow(repositorio_contenidos).to receive(:existe_pelicula?).and_return(false)
    allow(repositorio_contenidos).to receive(:existe_imdb_id?)
      .with(data_de_matrix.imdb_id).and_return(true)

    expect { fiu_flix.cargar_pelicula(data_de_matrix) }.to raise_error(ImdbIdYaRegistradoError)
  end

  it 'rechaza una serie con un imdb id ya registrado' do
    allow(repositorio_contenidos).to receive(:existe_serie?).and_return(false)
    allow(repositorio_contenidos).to receive(:existe_imdb_id?)
      .with(data_de_dark.imdb_id).and_return(true)

    expect { fiu_flix.cargar_serie(data_de_dark) }.to raise_error(ImdbIdYaRegistradoError)
  end

  it 'rechaza el pedido de información si no hay un contenido con ese título' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:buscar_por_titulo).with('Gladiator').and_return([])

    expect { fiu_flix.informacion_de_contenido(titulo: 'Gladiator', telegram_id: 1001) }
      .to raise_error(ContenidoInexistenteError)
  end

  it 'rechaza el pedido de información de una cuenta de Telegram no registrada' do
    expect { fiu_flix.informacion_de_contenido(titulo: 'Matrix', telegram_id: 3003) }
      .to raise_error(CuentaNoRegistradaError)
  end
end
