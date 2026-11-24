require_relative 'escala_de_opiniones'
require_relative 'opinion_sobre_contenido'
require_relative 'opiniones_de_la_comunidad'
require_relative 'recomendacion_por_genero'
require_relative 'recomendacion_cruzada'
require_relative 'selector_de_recomendaciones'

class Opiniones
  def initialize(repositorios)
    @repositorio_calificaciones = repositorios.calificaciones
    @repositorio_contenidos = repositorios.contenidos
    @repositorio_visualizaciones = repositorios.visualizaciones
    @repositorio_contenidos_en_lista = repositorios.contenidos_en_lista
  end

  def sobre_contenido(usuario, imdb_id)
    calificaciones = @repositorio_calificaciones.de_usuario(usuario)
    calificacion = calificaciones.find { |una| una.imdb_id == imdb_id }
    escala = EscalaDeOpiniones.new(calificaciones.map(&:puntaje))
    OpinionSobreContenido.new(imdb_id:, opinion: escala.opinion_de(calificacion&.puntaje))
  end

  def de_los_usuarios_sobre(imdb_id)
    raise ContenidoInexistenteError if @repositorio_contenidos.buscar_por_imdb_id(imdb_id).nil?

    calificaciones = @repositorio_calificaciones.de_quienes_calificaron([imdb_id])
    OpinionesDeLaComunidad.new(calificaciones).de_los_usuarios_sobre(imdb_id)
  end

  def recomendacion_por_genero(usuario, genero)
    contenidos = @repositorio_contenidos.del_genero(genero)
    imdb_ids = contenidos.map(&:imdb_id)
    calificaciones = @repositorio_calificaciones.de_quienes_calificaron(imdb_ids)
    RecomendacionPorGenero.new(
      contenidos:, opiniones: OpinionesDeLaComunidad.new(calificaciones).opiniones,
      imdb_ids_vistos: @repositorio_visualizaciones.imdb_ids_vistos(usuario_id: usuario.id),
      imdb_ids_en_lista: imdb_ids_en_la_lista_de(usuario)
    ).contenidos_recomendados
  end

  def recomendacion_cruzada(usuario)
    imdb_ids = @repositorio_calificaciones.de_usuario(usuario).map(&:imdb_id)
    return [] if imdb_ids.empty?

    opiniones_por_usuario = opiniones_de_quienes_calificaron(imdb_ids)
    recomendacion = RecomendacionCruzada.new(usuario_id: usuario.id, opiniones_por_usuario:)
    seleccionar_contenidos_cruzados(usuario, recomendacion.puntajes_por_contenido)
  end

  private

  def imdb_ids_en_la_lista_de(usuario)
    @repositorio_contenidos_en_lista.contenidos_de(usuario_id: usuario.id).map(&:imdb_id)
  end

  def opiniones_de_quienes_calificaron(imdb_ids)
    notas_por_usuario = @repositorio_calificaciones.puntajes_de_quienes_calificaron(imdb_ids)
    notas_por_usuario.transform_values do |calificaciones|
      escala = EscalaDeOpiniones.new(calificaciones.values)
      calificaciones.transform_values { |puntaje| escala.opinion_de(puntaje).puntos }
    end
  end

  def seleccionar_contenidos_cruzados(usuario, puntajes)
    contenidos = @repositorio_contenidos.buscar_por_imdb_ids(puntajes.keys)
    imdb_ids_vistos = @repositorio_visualizaciones.imdb_ids_vistos(usuario_id: usuario.id)
    selector = SelectorDeRecomendaciones.new(contenidos:, imdb_ids_vistos:,
                                             imdb_ids_en_lista: imdb_ids_en_la_lista_de(usuario))
    selector.seleccionar { |contenido| puntajes.fetch(contenido.imdb_id) }
  end
end
