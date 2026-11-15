class OpinionSobreContenido
  attr_reader :imdb_id, :opinion

  def initialize(imdb_id:, opinion:)
    @imdb_id = imdb_id
    @opinion = opinion
  end
end
