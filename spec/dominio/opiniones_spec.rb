require 'spec_helper'
require 'date'
require_relative '../../dominio/opiniones'
require_relative '../../dominio/repositorios'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/calificacion'
require_relative '../../persistencia/repositorio_calificaciones'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_contenidos_en_lista'
require_relative '../../persistencia/repositorio_visualizaciones'

describe Opiniones do
  let(:usuario) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1) }
  let(:matrix) do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 1))
  end
  let(:repositorio_calificaciones) do
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com', id: 2)
    calificacion = Calificacion.new(usuario: ana, contenido: matrix, puntaje: 5)
    instance_double(RepositorioCalificaciones, de_quienes_calificaron: [calificacion])
  end
  let(:repositorio_contenidos) do
    instance_double(RepositorioContenidos, del_genero: [matrix], buscar_por_imdb_id: matrix)
  end
  let(:repositorio_visualizaciones) do
    instance_double(RepositorioVisualizaciones, imdb_ids_vistos: [])
  end
  let(:repositorio_contenidos_en_lista) do
    instance_double(RepositorioContenidosEnLista, contenidos_de: [])
  end
  let(:repositorios) do
    instance_double(Repositorios, calificaciones: repositorio_calificaciones,
                                  contenidos: repositorio_contenidos,
                                  visualizaciones: repositorio_visualizaciones,
                                  contenidos_en_lista: repositorio_contenidos_en_lista)
  end
  let(:opiniones) { described_class.new(repositorios) }

  def calificaciones_de(notas_por_usuario)
    notas_por_usuario.flat_map do |usuario_id, notas|
      votante = if usuario_id == usuario.id
                  usuario
                else
                  Usuario.new(telegram_id: 2000 + usuario_id,
                              email: "votante#{usuario_id}@mail.com", id: usuario_id)
                end
      notas.map do |imdb_id, puntaje|
        Calificacion.new(usuario: votante, contenido: instance_double(Pelicula, imdb_id:), puntaje:)
      end
    end
  end

  it 'calcula la opinión de un usuario a partir de todas sus calificaciones' do
    otras = [5, 5, 4, 4, 4, 3, 3, 2, 2].each_with_index.map do |puntaje, indice|
      Calificacion.new(usuario:, contenido: instance_double(Pelicula, imdb_id: "tt#{indice}"),
                       puntaje:)
    end
    allow(repositorio_calificaciones).to receive(:de_usuario).with(usuario)
                                                             .and_return(otras + [Calificacion.new(
                                                               usuario:, contenido: matrix,
                                                               puntaje: 4
                                                             )])

    resultado = opiniones.sobre_contenido(usuario, matrix.imdb_id)

    expect(resultado).to have_attributes(imdb_id: matrix.imdb_id, opinion: Opinion::LIKE)
  end

  it 'recomienda contenidos del género según las opiniones de la comunidad' do
    expect(opiniones.recomendacion_por_genero(usuario, 'Acción')).to eq [matrix]
    expect(repositorio_contenidos).to have_received(:del_genero).with('Acción')
    expect(repositorio_visualizaciones).to have_received(:imdb_ids_vistos).with(usuario_id: 1)
    expect(repositorio_calificaciones).to have_received(:de_quienes_calificaron)
      .with([matrix.imdb_id])
  end

  it 'excluye contenidos que el usuario ya vio' do
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos)
      .with(usuario_id: 1).and_return([matrix.imdb_id])

    expect(opiniones.recomendacion_por_genero(usuario, 'Acción')).to be_empty
  end

  it 'da la opinión de cada usuario que calificó un contenido' do
    expect(opiniones.de_los_usuarios_sobre(matrix.imdb_id)).to eq [
      OpinionDeUsuario.new(email: 'ana@mail.com', opinion: Opinion::SUPER_LIKE)
    ]
    expect(repositorio_calificaciones).to have_received(:de_quienes_calificaron)
      .with([matrix.imdb_id])
  end

  it 'rechaza las opiniones sobre un contenido inexistente' do
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt9999999').and_return(nil)

    expect { opiniones.de_los_usuarios_sobre('tt9999999') }
      .to raise_error(ContenidoInexistenteError)
  end

  it 'ordena la recomendación cruzada por puntaje aunque el repositorio devuelva otro orden' do
    titanic = instance_double(Pelicula, imdb_id: 'tt0120338', imdb_ids: ['tt0120338'],
                                        fecha_alta: Date.new(2026, 11, 2))
    gladiador = instance_double(Pelicula, imdb_id: 'tt0172495', imdb_ids: ['tt0172495'],
                                          fecha_alta: Date.new(2026, 11, 5))
    notas_por_usuario = {
      1 => { matrix.imdb_id => 5 },
      2 => { matrix.imdb_id => 5, titanic.imdb_id => 5 },
      3 => { matrix.imdb_id => 5, titanic.imdb_id => 5, gladiador.imdb_id => 5 }
    }
    calificacion = Calificacion.new(usuario:, contenido: matrix, puntaje: 5)
    allow(repositorio_calificaciones).to receive(:de_usuario)
      .with(usuario).and_return([calificacion])
    allow(repositorio_calificaciones).to receive(:de_quienes_calificaron)
      .with([matrix.imdb_id]).and_return(calificaciones_de(notas_por_usuario))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_ids)
      .and_return([gladiador, matrix, titanic])
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos).and_return([matrix.imdb_id])

    recomendados = opiniones.recomendacion_cruzada(usuario)
    expect(recomendados.map(&:imdb_id)).to eq [titanic.imdb_id, gladiador.imdb_id]
  end

  it 'no se recomienda lo que el usuario ya vio aunque no haya opinado' do
    titanic = instance_double(Pelicula, imdb_id: 'tt0120338', imdb_ids: ['tt0120338'],
                                        fecha_alta: Date.new(2026, 11, 2))
    chernobyl = instance_double(Pelicula, imdb_id: 'tt7366338', imdb_ids: ['tt7366338'],
                                          fecha_alta: Date.new(2026, 11, 3))
    auxiliar = instance_double(Pelicula, imdb_id: 'tt9999999', imdb_ids: ['tt9999999'],
                                         fecha_alta: Date.new(2026, 11, 4))
    calificacion = Calificacion.new(usuario:, contenido: matrix, puntaje: 5)
    notas_de_ana = {
      matrix.imdb_id => 5, titanic.imdb_id => 5, chernobyl.imdb_id => 3, auxiliar.imdb_id => 3
    }
    notas_por_usuario = { usuario.id => { matrix.imdb_id => 5 }, 2 => notas_de_ana }

    allow(repositorio_calificaciones).to receive(:de_usuario)
      .with(usuario).and_return([calificacion])
    allow(repositorio_calificaciones).to receive(:de_quienes_calificaron)
      .with([matrix.imdb_id]).and_return(calificaciones_de(notas_por_usuario))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_ids)
      .and_return([matrix, titanic, chernobyl, auxiliar])
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos)
      .with(usuario_id: usuario.id).and_return([matrix.imdb_id, titanic.imdb_id, auxiliar.imdb_id])

    expect(opiniones.recomendacion_cruzada(usuario)).to eq [chernobyl]
  end

  it 'desempata por fecha de alta más reciente' do
    titanic = instance_double(Pelicula, imdb_id: 'tt0120338', imdb_ids: ['tt0120338'],
                                        fecha_alta: Date.new(2026, 11, 2))
    gladiador = instance_double(Pelicula, imdb_id: 'tt0172495', imdb_ids: ['tt0172495'],
                                          fecha_alta: Date.new(2026, 11, 5))
    notas_por_usuario = {
      1 => { matrix.imdb_id => 5 },
      2 => { matrix.imdb_id => 5, titanic.imdb_id => 3, gladiador.imdb_id => 3 }
    }
    calificacion = Calificacion.new(usuario:, contenido: matrix, puntaje: 5)

    allow(repositorio_calificaciones).to receive(:de_usuario)
      .with(usuario).and_return([calificacion])
    allow(repositorio_calificaciones).to receive(:de_quienes_calificaron)
      .with([matrix.imdb_id]).and_return(calificaciones_de(notas_por_usuario))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_ids)
      .and_return([matrix, titanic, gladiador])
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos)
      .with(usuario_id: usuario.id).and_return([matrix.imdb_id])

    expect(opiniones.recomendacion_cruzada(usuario)).to eq [gladiador, titanic]
  end

  it 'devuelve una lista vacia si el usuario no calificó nada' do
    allow(repositorio_calificaciones).to receive(:de_usuario)
      .with(usuario).and_return([])

    expect(opiniones.recomendacion_cruzada(usuario)).to be_empty
  end

  it 'no recomienda lo que el usuario ya tiene en su lista para ver' do
    allow(repositorio_contenidos_en_lista).to receive(:contenidos_de).with(usuario_id: 1)
                                                                     .and_return([matrix])

    expect(opiniones.recomendacion_por_genero(usuario, 'Acción')).to be_empty
  end

  it 'la recomendación cruzada no ofrece lo que el usuario ya tiene en su lista para ver' do
    titanic = instance_double(Pelicula, imdb_id: 'tt0120338', imdb_ids: ['tt0120338'],
                                        fecha_alta: Date.new(2026, 11, 2))
    calificacion = Calificacion.new(usuario:, contenido: matrix, puntaje: 5)
    notas_de_ana = { matrix.imdb_id => 5, titanic.imdb_id => 5 }
    notas_por_usuario = { usuario.id => { matrix.imdb_id => 5 }, 2 => notas_de_ana }

    allow(repositorio_calificaciones).to receive(:de_usuario)
      .with(usuario).and_return([calificacion])
    allow(repositorio_calificaciones).to receive(:de_quienes_calificaron)
      .with([matrix.imdb_id]).and_return(calificaciones_de(notas_por_usuario))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_ids).and_return([matrix, titanic])
    allow(repositorio_visualizaciones).to receive(:imdb_ids_vistos)
      .with(usuario_id: usuario.id).and_return([matrix.imdb_id])
    allow(repositorio_contenidos_en_lista).to receive(:contenidos_de)
      .with(usuario_id: usuario.id).and_return([titanic])

    expect(opiniones.recomendacion_cruzada(usuario)).to be_empty
  end

  it 'pide el imdb id para dar la opinión sobre un contenido' do
    expect { opiniones.sobre_contenido(usuario, nil) }.to raise_error(ImdbIdRequeridoError)
  end
end
