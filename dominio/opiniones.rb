require_relative 'escala_de_opiniones'
require_relative 'opinion_sobre_contenido'
require_relative 'opiniones_de_la_comunidad'
require_relative 'recomendacion_por_genero'

class Opiniones
  def initialize(repositorios)
    @repositorio_calificaciones = repositorios.calificaciones
    @repositorio_contenidos = repositorios.contenidos
    @repositorio_visualizaciones = repositorios.visualizaciones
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
      imdb_ids_vistos: @repositorio_visualizaciones.imdb_ids_vistos(usuario_id: usuario.id)
    ).contenidos_recomendados
  end
end
