require_relative 'opinion'

class EscalaDeOpiniones
  PORCENTAJE_SUPER_LIKE = 20
  PORCENTAJE_LIKE = 60

  def initialize(calificaciones)
    @puntajes = calificaciones.map(&:puntaje).sort.reverse
  end

  def opinion_de(calificacion)
    return Opinion::SIN_DEFINIR if calificacion.nil?

    puntaje = calificacion.puntaje
    return Opinion::SUPER_LIKE if puntaje >= minimo_del_tramo(PORCENTAJE_SUPER_LIKE)
    return Opinion::LIKE if puntaje >= minimo_del_tramo(PORCENTAJE_LIKE)

    Opinion::DISLIKE
  end

  private

  def minimo_del_tramo(porcentaje)
    cantidad = ((@puntajes.size * porcentaje) + 99) / 100
    @puntajes[cantidad - 1]
  end
end
