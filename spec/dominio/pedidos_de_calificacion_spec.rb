require 'spec_helper'
require 'date'
require_relative '../../dominio/pedidos_de_calificacion'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/usuario'
require_relative '../../dominio/miniserie'
require_relative '../../persistencia/repositorio_calificaciones_pendientes'
require_relative '../../persistencia/repositorio_calificaciones'
require_relative '../../persistencia/repositorio_visualizaciones'

describe PedidosDeCalificacion do
  let(:repositorio_calificaciones_pendientes) do
    instance_double('RepositorioCalificacionesPendientes', save: nil, borrar: nil, existe?: false)
  end
  let(:repositorio_calificaciones) do
    instance_double('RepositorioCalificaciones', save: nil, calificada?: false)
  end
  let(:repositorio_visualizaciones) do
    instance_double('RepositorioVisualizaciones', vio?: true)
  end
  let(:pedidos) do
    described_class.new(repositorio_calificaciones_pendientes:, repositorio_calificaciones:,
                        repositorio_visualizaciones:)
  end
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1) }
  let(:fecha_alta) { Date.new(2026, 11, 5) }
  let(:data_de_matrix) do
    ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                      anio: 1999, directores: ['Wachowski'])
  end
  let(:matrix) { Pelicula.new(contenido_data: data_de_matrix, fecha_alta:) }
  let(:data_del_capitulo) do
    CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                     directores: ['Johan Renck'])
  end
  let(:capitulo) { Capitulo.new(capitulo_data: data_del_capitulo, numero: 1, fecha_alta:) }
  let(:data_de_chernobyl) do
    ContenidoData.new(imdb_id: 'tt7366338', titulo: 'Chernobyl', generos: ['Drama'], anio: 2019,
                      directores: ['Johan Renck'])
  end
  let(:capitulo2_data) do
    CapituloData.new(imdb_id: 'tt8162429', titulo: 'Capitulo 2', anio: 2019,
                     directores: ['Johan Renck'])
  end
  let(:capitulo2) { Capitulo.new(capitulo_data: capitulo2_data, numero: 2, fecha_alta:) }
  let(:miniserie) do
    Miniserie.new(contenido_data: data_de_chernobyl, capitulos: [capitulo, capitulo2], fecha_alta:)
  end

  it 'deja pendiente la calificación de la película vista' do
    pedidos.al_ver(juan, matrix)

    expect(repositorio_calificaciones_pendientes).to have_received(:save)
  end

  it 'no deja pendiente la calificación de un capítulo visto' do
    pedidos.al_ver(juan, capitulo)

    expect(repositorio_calificaciones_pendientes).not_to have_received(:save)
  end

  it 'registra la calificacion y saca la pendiente' do
    pedidos.calificar(juan, matrix, 4)

    expect(repositorio_calificaciones).to have_received(:save)
    expect(repositorio_calificaciones_pendientes)
      .to have_received(:borrar).with(usuario_id: 1, imdb_id: 'tt0133093')
  end

  it 'no deja calificar dos veces la misma película' do
    allow(repositorio_calificaciones).to receive(:calificada?)
      .with(usuario_id: 1, imdb_id: 'tt0133093').and_return(true)

    expect { pedidos.calificar(juan, matrix, 2) }.to raise_error(ContenidoYaCalificadoError)
    expect(repositorio_calificaciones).not_to have_received(:save)
  end

  it 'no deja calificar una película que no se vio' do
    allow(repositorio_visualizaciones).to receive(:vio?)
      .with(usuario_id: 1, imdb_id: 'tt0133093').and_return(false)

    expect { pedidos.calificar(juan, matrix, 4) }.to raise_error(ContenidoNoVistoError)
    expect(repositorio_calificaciones).not_to have_received(:save)
  end

  it 'no deja pendiente la calificación de una película ya calificada' do
    allow(repositorio_calificaciones).to receive(:calificada?)
      .with(usuario_id: 1, imdb_id: 'tt0133093').and_return(true)

    pedidos.al_ver(juan, matrix)

    expect(repositorio_calificaciones_pendientes).not_to have_received(:save)
  end

  it 'no deja pendiente dos veces la calificación de la misma película' do
    allow(repositorio_calificaciones_pendientes).to receive(:existe?)
      .with(usuario_id: 1, imdb_id: 'tt0133093').and_return(true)

    pedidos.al_ver(juan, matrix)

    expect(repositorio_calificaciones_pendientes).not_to have_received(:save)
  end

  it 'deja pendiente la calificación cuando el usuario vio todos sus capitulos' do
    pedidos.al_completar_miniserie(juan, miniserie)

    expect(repositorio_calificaciones_pendientes).to have_received(:save)
      .with(have_attributes(imdb_id: 'tt7366338'))
  end

  it 'no deja pendiente la miniserie si falta ver un capítulo' do
    allow(repositorio_visualizaciones).to receive(:vio?)
      .with(usuario_id: juan.id, imdb_id: capitulo2.imdb_id).and_return(false)

    pedidos.al_completar_miniserie(juan, miniserie)

    expect(repositorio_calificaciones_pendientes).not_to have_received(:save)
  end

  it 'califica la miniserie completa y borra su pendiente' do
    allow(repositorio_visualizaciones).to receive(:vio?)
      .with(usuario_id: juan.id, imdb_id: miniserie.imdb_id).and_return(false)

    calificacion = pedidos.calificar(juan, miniserie, 5)

    expect(calificacion).to have_attributes(imdb_id: miniserie.imdb_id, puntaje: 5)
    expect(repositorio_calificaciones).to have_received(:save).with(calificacion)
    expect(repositorio_calificaciones_pendientes)
      .to have_received(:borrar).with(usuario_id: juan.id, imdb_id: miniserie.imdb_id)
  end

  it 'no califica la miniserie si no se vieron todos sus capítulos' do
    allow(repositorio_visualizaciones).to receive(:vio?)
      .with(usuario_id: juan.id, imdb_id: capitulo2.imdb_id).and_return(false)

    expect { pedidos.calificar(juan, miniserie, 5) }.to raise_error(ContenidoNoVistoError)
    expect(repositorio_calificaciones).not_to have_received(:save)
  end

  it 'no deja pendiente una miniserie completa que ya fue calificada' do
    allow(repositorio_calificaciones).to receive(:calificada?)
      .with(usuario_id: juan.id, imdb_id: miniserie.imdb_id).and_return(true)

    pedidos.al_completar_miniserie(juan, miniserie)

    expect(repositorio_calificaciones_pendientes).not_to have_received(:save)
  end
end
