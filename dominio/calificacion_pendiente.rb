require_relative 'identificable'

class CalificacionPendiente
  include Identificable

  attr_reader :usuario, :contenido, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario:, contenido:, preguntada: false, id: nil)
    @usuario = usuario
    @contenido = contenido
    @preguntada = preguntada
    @id = id
  end

  def imdb_id = @contenido.imdb_id

  def preguntada? = @preguntada

  def marcar_como_preguntada
    @preguntada = true
  end
end
