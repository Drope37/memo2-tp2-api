require_relative 'escala_de_opiniones'
require_relative 'opinion_sobre_contenido'

class OpinionesDeLaComunidad
  def initialize(puntajes_por_usuario)
    @puntajes_por_usuario = puntajes_por_usuario
  end

  def opiniones
    @puntajes_por_usuario.values.flat_map { |puntajes| opiniones_de_un_usuario(puntajes) }
  end

  private

  def opiniones_de_un_usuario(puntajes)
    escala = EscalaDeOpiniones.new(puntajes.values)
    puntajes.map do |imdb_id, puntaje|
      OpinionSobreContenido.new(imdb_id:, opinion: escala.opinion_de(puntaje))
    end
  end
end
