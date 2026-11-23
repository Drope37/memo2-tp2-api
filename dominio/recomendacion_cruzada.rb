class RecomendacionCruzada
  VECINOS_POR_DEFECTO = 3

  def initialize(usuario_id:, opiniones_por_usuario:, cantidad_de_vecinos: VECINOS_POR_DEFECTO)
    @opiniones_del_usuario = opiniones_por_usuario.fetch(usuario_id, {})
    @opiniones_de_los_demas = opiniones_por_usuario.reject { |id, _opiniones| id == usuario_id }
    @cantidad_de_vecinos = cantidad_de_vecinos
  end

  def puntajes_por_contenido
    puntajes = Hash.new(0.0)
    vecinos.each do |_vecino_id, opiniones, similitud|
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

  def vecinos
    candidatos = @opiniones_de_los_demas.filter_map do |vecino_id, opiniones|
      similitud = similitud_con(opiniones)
      [vecino_id, opiniones, similitud] if similitud.positive?
    end
    candidatos.sort_by { |id, _opiniones, similitud| [-similitud, id] }.first(@cantidad_de_vecinos)
  end
end
