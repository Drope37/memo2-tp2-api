class CalificacionPendiente
  attr_reader :usuario_id, :imdb_id, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario_id:, imdb_id:, id: nil)
    @usuario_id = usuario_id
    @imdb_id = imdb_id
    @id = id
  end
end
