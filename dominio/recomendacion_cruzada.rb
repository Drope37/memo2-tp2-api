class RecomendacionCruzada
  def initialize(usuario_id:, opiniones_por_usuario:)
    @opiniones_del_usuario = opiniones_por_usuario.fetch(usuario_id, {})
    @opiniones_de_los_demas = opiniones_por_usuario.reject { |id, _opiniones| id == usuario_id }
  end

  def puntajes_por_contenido
    puntajes = Hash.new(0.0)
    @opiniones_de_los_demas.each_value do |opiniones|
      similitud = similitud_con(opiniones)
      next unless similitud.positive?

      opiniones.each { |imdb_id, opinion| puntajes[imdb_id] += opinion * similitud }
    end
    puntajes.select { |_imdb_id, puntaje| puntaje.positive? }
  end

  private

  def similitud_con(opiniones)
    producto = @opiniones_del_usuario.sum do |imdb_id, puntos|
      puntos * opiniones.fetch(imdb_id, 0)
    end
    return 0.0 unless producto.positive?

    producto / (norma(@opiniones_del_usuario) * norma(opiniones))
  end

  def norma(opiniones)
    Math.sqrt(opiniones.values.sum { |puntos| puntos**2 })
  end
end
