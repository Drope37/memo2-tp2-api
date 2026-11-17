require_relative 'calificacion_pendiente'
require_relative 'calificacion'
require_relative '../errors/errors'

class PedidosDeCalificacion
  def initialize(repositorio_calificaciones_pendientes:, repositorio_calificaciones:,
                 repositorio_visualizaciones:)
    @repositorio_calificaciones_pendientes = repositorio_calificaciones_pendientes
    @repositorio_calificaciones = repositorio_calificaciones
    @repositorio_visualizaciones = repositorio_visualizaciones
  end

  def al_ver(usuario, contenido)
    return unless contenido.pide_calificacion_al_verse?

    dejar_pendiente(usuario, contenido)
  end

  def calificar(usuario, contenido, puntaje)
    raise PeliculaYaCalificadaError if ya_calificada?(usuario, contenido)

    vista = @repositorio_visualizaciones.vio?(usuario_id: usuario.id, imdb_id: contenido.imdb_id)
    raise PeliculaNoVistaError unless vista

    calificacion = Calificacion.new(usuario_id: usuario.id, contenido:, puntaje:)
    @repositorio_calificaciones.save(calificacion)
    @repositorio_calificaciones_pendientes.borrar(usuario_id: usuario.id,
                                                  imdb_id: contenido.imdb_id)
    calificacion
  end

  def al_completar_miniserie(usuario, miniserie)
    return if miniserie.capitulos.empty?

    todos_vistos = miniserie.capitulos.all? do |capitulo|
      @repositorio_visualizaciones.vio?(usuario_id: usuario.id, imdb_id: capitulo.imdb_id)
    end
    return unless todos_vistos

    dejar_pendiente(usuario, miniserie)
  end

  private

  def ya_calificada?(usuario, contenido)
    @repositorio_calificaciones.calificada?(usuario_id: usuario.id, imdb_id: contenido.imdb_id)
  end

  def dejar_pendiente(usuario, contenido)
    return if ya_calificada?(usuario, contenido)
    return if @repositorio_calificaciones_pendientes.existe?(usuario_id: usuario.id,
                                                             imdb_id: contenido.imdb_id)

    pendiente = CalificacionPendiente.new(usuario:, contenido:)
    @repositorio_calificaciones_pendientes.save(pendiente)
  end
end
