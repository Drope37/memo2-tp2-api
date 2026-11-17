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
    puntajes = @repositorio_calificaciones.puntajes_de(usuario_id: usuario.id)
    puntaje = @repositorio_calificaciones.puntaje_de(usuario_id: usuario.id, imdb_id:)
    opinion = EscalaDeOpiniones.new(puntajes).opinion_de(puntaje)
    OpinionSobreContenido.new(imdb_id:, opinion:)
  end

  def recomendacion_por_genero(usuario, genero)
    comunidad = OpinionesDeLaComunidad.new(@repositorio_calificaciones.puntajes_por_usuario)
    RecomendacionPorGenero.new(
      contenidos: @repositorio_contenidos.del_genero(genero), opiniones: comunidad.opiniones,
      imdb_ids_vistos: @repositorio_visualizaciones.imdb_ids_vistos(usuario_id: usuario.id)
    ).contenidos_recomendados
  end
end
