class DatosFaltantesPeliculaError < StandardError
  DEFAULT_MESSAGE = 'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class PeliculaYaRegistradaError < StandardError
  DEFAULT_MESSAGE = 'La película ya se encuentra registrada'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class GeneroNoConfiguradoError < StandardError
  DEFAULT_MESSAGE = 'Uno o más géneros no están configurados en el sistema'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end
