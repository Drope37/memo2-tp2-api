InformacionDeContenido = Data.define(:titulo, :anio, :director, :actores, :sinopsis,
                                     :puntaje_imdb, :poster) do
  def initialize(poster: nil, **datos)
    super
  end
end
