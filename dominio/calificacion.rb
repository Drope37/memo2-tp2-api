class Calificacion
  attr_reader :usuario_id, :contenido, :puntaje, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario_id:, contenido:, puntaje:, id: nil)
    @usuario_id = usuario_id
    @contenido = contenido
    @puntaje = puntaje
    @id = id
  end

  def imdb_id = @contenido.imdb_id

  def titulo = @contenido.titulo
end
