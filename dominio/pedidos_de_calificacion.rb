require_relative 'calificacion_pendiente'

class PedidosDeCalificacion
  def initialize(repositorio_calificaciones_pendientes:)
    @repositorio_calificaciones_pendientes = repositorio_calificaciones_pendientes
  end

  def al_ver(usuario, contenido)
    return unless contenido.pide_calificacion_al_verse?

    pendiente = CalificacionPendiente.new(usuario_id: usuario.id, imdb_id: contenido.imdb_id)
    @repositorio_calificaciones_pendientes.save(pendiente)
  end
end
