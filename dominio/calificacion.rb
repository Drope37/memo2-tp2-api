require_relative '../errors/errors'

class Calificacion
  attr_reader :usuario_id, :contenido, :puntaje, :created_on, :updated_on
  attr_accessor :id

  PUNTAJES_VALIDOS = (1..5)

  def initialize(usuario_id:, contenido:, puntaje:, id: nil)
    raise PuntajeInvalidoError unless PUNTAJES_VALIDOS.cover?(puntaje)

    @usuario_id = usuario_id
    @contenido = contenido
    @puntaje = puntaje
    @id = id
  end

  def imdb_id = @contenido.imdb_id

  def titulo = @contenido.titulo
end
