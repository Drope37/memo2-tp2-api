require_relative 'identificable'
require_relative '../errors/errors'

class Calificacion
  include Identificable

  attr_reader :usuario, :contenido, :puntaje, :created_on, :updated_on
  attr_accessor :id

  PUNTAJES_VALIDOS = (1..5)

  def initialize(usuario:, contenido:, puntaje:, id: nil)
    raise PuntajeInvalidoError unless PUNTAJES_VALIDOS.cover?(puntaje)

    @usuario = usuario
    @contenido = contenido
    @puntaje = puntaje
    @id = id
  end

  def imdb_id = @contenido.imdb_id

  def titulo = @contenido.titulo
end
