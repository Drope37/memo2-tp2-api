require_relative 'pelicula_data'
require_relative 'pelicula'

class FiuFlix
  def initialize(repositorio_contenidos:)
    @repositorio_contenidos = repositorio_contenidos
  end

  def cargar_pelicula(pelicula_data)
    pelicula = Pelicula.new(pelicula_data: pelicula_data)
    @repositorio_contenidos.save(pelicula)
    pelicula
  end
end
