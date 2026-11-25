require_relative 'identificable'

class ContenidoEnLista
  include Identificable

  attr_reader :usuario, :contenido, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario:, contenido:, id: nil)
    @usuario = usuario
    @contenido = contenido
    @id = id
  end

  def imdb_id = @contenido.imdb_id
end
