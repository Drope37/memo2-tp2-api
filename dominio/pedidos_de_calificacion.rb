require_relative 'calificacion_pendiente'
require_relative 'calificacion'
require_relative 'miniserie'
require_relative 'pelicula'
require_relative 'capitulo'
require_relative 'serie'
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
    raise ContenidoYaCalificadoError if ya_calificada?(usuario, contenido)
    raise ContenidoNoVistoError unless contenido_visto?(usuario, contenido)

    calificacion = Calificacion.new(usuario_id: usuario.id, contenido:, puntaje:)
    @repositorio_calificaciones.save(calificacion)
    @repositorio_calificaciones_pendientes.borrar(usuario_id: usuario.id,
                                                  imdb_id: contenido.imdb_id)
    calificacion
  end

  def al_completar_miniserie(usuario, miniserie)
    dejar_pendiente(usuario, miniserie) if vio_miniserie_completa?(usuario, miniserie)
  end

  def al_completar_serie(usuario, serie)
    dejar_pendiente(usuario, serie) if vio_temporada_completa?(usuario, serie)
  end

  def sin_preguntar
    @repositorio_calificaciones_pendientes.sin_preguntar
  end

  def marcar_como_preguntada(id)
    pendiente = @repositorio_calificaciones_pendientes.find(id)
    pendiente.marcar_como_preguntada
    @repositorio_calificaciones_pendientes.save(pendiente)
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

  def contenido_visto?(usuario, contenido)
    return vio_miniserie_completa?(usuario, contenido) if contenido.is_a?(Miniserie)
    return vio_temporada_completa?(usuario, contenido) if contenido.is_a?(Serie)

    @repositorio_visualizaciones.vio?(usuario_id: usuario.id, imdb_id: contenido.imdb_id)
  end

  def vio_miniserie_completa?(usuario, miniserie)
    return false if miniserie.capitulos.empty?

    miniserie.capitulos.all? do |capitulo|
      @repositorio_visualizaciones.vio?(usuario_id: usuario.id, imdb_id: capitulo.imdb_id)
    end
  end

  def vio_temporada_completa?(usuario, serie)
    serie.capitulos.group_by(&:temporada).values.any? do |capitulos_de_temporada|
      capitulos_de_temporada.all? do |capitulo|
        @repositorio_visualizaciones.vio?(usuario_id: usuario.id, imdb_id: capitulo.imdb_id)
      end
    end
  end
end
