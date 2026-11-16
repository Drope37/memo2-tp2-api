require_relative 'calificacion_pendiente'
require_relative 'calificacion'

class PedidosDeCalificacion
  def initialize(repositorio_calificaciones_pendientes:, repositorio_calificaciones:)
    @repositorio_calificaciones_pendientes = repositorio_calificaciones_pendientes
    @repositorio_calificaciones = repositorio_calificaciones
  end

  def al_ver(usuario, contenido)
    return unless contenido.pide_calificacion_al_verse?

    pendiente = CalificacionPendiente.new(usuario_id: usuario.id, imdb_id: contenido.imdb_id)
    @repositorio_calificaciones_pendientes.save(pendiente)
  end

  def calificar(usuario, contenido, puntaje)
    calificacion = Calificacion.new(usuario_id: usuario.id, contenido:, puntaje:)
    @repositorio_calificaciones.save(calificacion)
    @repositorio_calificaciones_pendientes.borrar(usuario_id: usuario.id,
                                                  imdb_id: contenido.imdb_id)
    calificacion
  end
end
