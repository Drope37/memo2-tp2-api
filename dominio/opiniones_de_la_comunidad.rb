require_relative 'escala_de_opiniones'
require_relative 'opinion_sobre_contenido'

class OpinionesDeLaComunidad
  def initialize(calificaciones)
    @calificaciones = calificaciones
  end

  def opiniones
    @calificaciones.group_by(&:usuario).values.flat_map do |de_un_usuario|
      opiniones_de_un_usuario(de_un_usuario)
    end
  end

  private

  def opiniones_de_un_usuario(calificaciones)
    escala = EscalaDeOpiniones.new(calificaciones.map(&:puntaje))
    calificaciones.map do |calificacion|
      OpinionSobreContenido.new(imdb_id: calificacion.imdb_id,
                                opinion: escala.opinion_de(calificacion.puntaje))
    end
  end
end
