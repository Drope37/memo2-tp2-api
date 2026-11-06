require_relative 'pelicula'

class FiuFlix
  def initialize(repositorio_contenidos:)
    @repositorio_contenidos = repositorio_contenidos
  end

  def cargar_pelicula(imdb_id:, titulo:, generos:, anio:, directores:)
    pelicula = Pelicula.new(imdb_id:, titulo:, generos:, anio:, directores:)
    @repositorio_contenidos.save(pelicula)
    pelicula
  end
end
