require_relative 'identificable'
require_relative '../errors/errors'

class Visualizacion
  include Identificable

  attr_reader :usuario, :contenido, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario:, contenido:, id: nil)
    raise DatosFaltantesVisualizacionError if usuario.nil? || contenido.nil?

    @usuario = usuario
    @contenido = contenido
    @id = id
  end

  def imdb_id = @contenido.imdb_id
end
