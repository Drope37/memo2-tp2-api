require_relative 'escala_de_opiniones'
require_relative 'opinion_sobre_contenido'
require_relative 'opinion_de_usuario'

class OpinionesDeLaComunidad
  def initialize(calificaciones)
    @calificaciones = calificaciones
  end

  def opiniones
    por_usuario.values.flat_map { |de_un_usuario| opiniones_de_un_usuario(de_un_usuario) }
  end

  def de_los_usuarios_sobre(imdb_id)
    por_usuario.filter_map do |usuario, de_un_usuario|
      calificacion = de_un_usuario.find { |una| una.imdb_id == imdb_id }
      next if calificacion.nil?

      opinion = escala_de(de_un_usuario).opinion_de(calificacion.puntaje)
      OpinionDeUsuario.new(email: usuario.email, opinion:)
    end
  end

  def puntos_por_usuario
    por_usuario.to_h do |usuario, de_un_usuario|
      escala = escala_de(de_un_usuario)
      puntos = de_un_usuario.to_h do |calificacion|
        [calificacion.imdb_id, escala.opinion_de(calificacion.puntaje).puntos]
      end
      [usuario.id, puntos]
    end
  end

  private

  def por_usuario = @calificaciones.group_by(&:usuario)

  def escala_de(calificaciones) = EscalaDeOpiniones.new(calificaciones.map(&:puntaje))

  def opiniones_de_un_usuario(calificaciones)
    escala = escala_de(calificaciones)
    calificaciones.map do |calificacion|
      OpinionSobreContenido.new(imdb_id: calificacion.imdb_id,
                                opinion: escala.opinion_de(calificacion.puntaje))
    end
  end
end
