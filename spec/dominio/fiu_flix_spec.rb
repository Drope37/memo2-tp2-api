require 'spec_helper'
require 'date'
require_relative '../../dominio/fiu_flix'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/repositorios'
require_relative '../../dominio/usuario'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/calificacion_pendiente'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_visualizaciones'
require_relative '../../persistencia/repositorio_calificaciones_pendientes'
require_relative '../../persistencia/repositorio_calificaciones'
require_relative '../../persistencia/repositorio_generos'
require_relative '../../adaptadores/proveedor_de_informacion_omdb'

describe FiuFlix do
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1) }
  let(:matrix) { Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5)) }
  let(:repositorio_contenidos) do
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
    instance_double(RepositorioGeneros, habilitados: generos, existe_nombre?: false, save: 1)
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
                     generos: repositorio_generos,
                     contenidos_en_lista: instance_double('RepositorioContenidosEnLista',
                                                          contenidos_de: [], borrar: nil))
  end
  let(:proveedor_de_informacion) { instance_double('ProveedorDeInformacionOmdb') }
  let(:fiu_flix) do
    described_class.new(repositorios:, proveedor_de_fecha:, proveedor_de_informacion:)
  end
  let(:data_de_matrix) do
    ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                      anio: 1999, directores: ['Wachowski'])
  end

  it 'guarda el usuario registrado en el repositorio de usuarios' do
    usuario = fiu_flix.registrar_usuario(telegram_id: 1001, email: 'juan@mail.com')

    expect(repositorio_usuarios).to have_received(:save).with(usuario)
  end

  it 'busca al usuario por su cuenta de Telegram en el repositorio de usuarios' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)

    expect(fiu_flix.usuario_de_telegram(1001)).to eq juan
  end

  it 'devuelve nil si la cuenta de Telegram no está registrada' do
    expect(fiu_flix.usuario_de_telegram(3003)).to be_nil
  end

  it 'pide como novedades semanales los contenidos cargados desde hace 7 días' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:contenidos_cargados_desde)
      .with(Date.new(2026, 10, 29)).and_return([matrix])
    allow(repositorio_contenidos).to receive(:con_capitulos_cargados_desde)
      .with(Date.new(2026, 10, 29)).and_return([])

    expect(fiu_flix.novedades_semanales(1001)).to eq [matrix]
  end

  it 'no da novedades semanales a una cuenta de Telegram no registrada' do
    expect { fiu_flix.novedades_semanales(3003) }.to raise_error(CuentaNoRegistradaError)
  end

  it 'registra la visualización del usuario con el mail informado' do
    allow(repositorio_usuarios).to receive(:buscar_por_email).with('juan@mail.com').and_return(juan)

    visualizacion = fiu_flix.registrar_visualizacion(email: 'juan@mail.com', imdb_id: 'tt0133093')

    expect(repositorio_visualizaciones).to have_received(:save).with(visualizacion)
    expect(visualizacion).to have_attributes(usuario: juan, imdb_id: 'tt0133093')
  end

  it 'deja pendiente la calificación al registrar la visualización de una película' do
    allow(repositorio_usuarios).to receive(:buscar_por_email).with('juan@mail.com').and_return(juan)

    fiu_flix.registrar_visualizacion(email: 'juan@mail.com', imdb_id: 'tt0133093')

    expect(repositorio_calificaciones_pendientes).to have_received(:save)
  end

  it 'registra la calificación de una película' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with(matrix.imdb_id).and_return(matrix)

    calificacion = fiu_flix.calificar(telegram_id: 1001, imdb_id: matrix.imdb_id, puntaje: 4)

    expect(calificacion).to have_attributes(usuario: juan, contenido: matrix, puntaje: 4)
    expect(repositorio_calificaciones).to have_received(:save).with(calificacion)
  end

  it 'rechaza calificar un contenido inexistente' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt9999999').and_return(nil)

    expect { fiu_flix.calificar(telegram_id: 1001, imdb_id: 'tt9999999', puntaje: 4) }
      .to raise_error(ContenidoInexistenteError)
    expect(repositorio_calificaciones).not_to have_received(:save)
  end

  it 'rechaza calificar si la cuenta de Telegram no está registrada' do
    expect { fiu_flix.calificar(telegram_id: 3003, imdb_id: 'tt0133093', puntaje: 4) }
      .to raise_error(CuentaNoRegistradaError)
    expect(repositorio_contenidos).not_to have_received(:buscar_por_imdb_id)
    expect(repositorio_calificaciones).not_to have_received(:save)
  end

  it 'devuelve las calificaciones pendientes sin preguntar' do
    pendiente = CalificacionPendiente.new(usuario: juan, contenido: matrix)
    allow(repositorio_calificaciones_pendientes).to receive(:sin_preguntar).and_return([pendiente])

    expect(fiu_flix.pendientes_sin_preguntar).to eq [pendiente]
  end

  it 'marca una calificación pendiente como preguntada' do
    pendiente = CalificacionPendiente.new(usuario: juan, contenido: matrix, id: 7)
    allow(repositorio_calificaciones_pendientes).to receive(:buscar).with(7).and_return(pendiente)
    preguntada_al_guardar = nil
    allow(repositorio_calificaciones_pendientes).to receive(:save) do |guardada|
      preguntada_al_guardar = guardada.preguntada?
    end

    fiu_flix.marcar_pendiente_como_preguntada(7)

    expect(preguntada_al_guardar).to be true
  end

  it 'consulta la opinión del usuario asociado al mail informado' do
    allow(repositorio_usuarios).to receive(:buscar_por_email).with(juan.email).and_return(juan)
    consulta = instance_double(Opiniones, sobre_contenido: :opinion)
    allow(Opiniones).to receive(:new).with(repositorios).and_return(consulta)

    expect(fiu_flix.opinion_sobre_contenido(email: juan.email, imdb_id: 'tt0133093'))
      .to eq :opinion
    expect(consulta).to have_received(:sobre_contenido).with(juan, 'tt0133093')
  end

  it 'recomienda los contenidos del género según las opiniones de los usuarios' do
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com', id: 2)
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:del_genero).with('Acción').and_return([matrix])
    allow(repositorio_calificaciones).to receive(:de_quienes_calificaron)
      .and_return([Calificacion.new(usuario: ana, contenido: matrix, puntaje: 5)])
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos).and_return([])

    expect(fiu_flix.recomendacion(telegram_id: 1001, genero: 'Acción')).to eq [matrix]
  end

  it 'no recomienda a una cuenta de Telegram no registrada' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(3003).and_return(nil)

    expect { fiu_flix.recomendacion(telegram_id: 3003, genero: 'Acción') }
      .to raise_error(CuentaNoRegistradaError)
  end

  it 'rechaza la recomendación cruzada de una cuenta no registrada' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(3003).and_return(nil)

    expect { fiu_flix.recomendacion(telegram_id: 3003) }
      .to raise_error(CuentaNoRegistradaError)
  end

  it 'reconoce el género pedido sin importar mayúsculas' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:del_genero).and_return([])
    allow(repositorio_calificaciones).to receive(:de_quienes_calificaron).and_return([])
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos).and_return([])

    fiu_flix.recomendacion(telegram_id: 1001, genero: 'ACCIÓN')

    expect(repositorio_contenidos).to have_received(:del_genero).with('Acción')
  end

  it 'pide al proveedor la información del contenido que tiene el título pedido' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(juan)
    allow(repositorio_contenidos).to receive(:buscar_por_titulo).with('Matrix').and_return([matrix])
    allow(proveedor_de_informacion).to receive(:informacion_de).with('tt0133093')
                                                               .and_return(:informacion_de_matrix)

    expect(fiu_flix.informacion_de_contenido(titulo: 'Matrix', telegram_id: 1001))
      .to eq :informacion_de_matrix
  end

  it 'pide a Opiniones las opiniones de los usuarios sobre un contenido' do
    consulta = instance_double(Opiniones, de_los_usuarios_sobre: :opiniones)
    allow(Opiniones).to receive(:new).with(repositorios).and_return(consulta)

    expect(fiu_flix.opiniones_de_los_usuarios_sobre('tt0133093')).to eq :opiniones
    expect(consulta).to have_received(:de_los_usuarios_sobre).with('tt0133093')
  end
end
