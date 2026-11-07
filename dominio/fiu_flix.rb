require_relative 'pelicula_data'
require_relative 'pelicula'
require_relative '../errors/errors'
require_relative '../persistencia/repositorio_contenidos'

class FiuFlix
  def initialize(repositorio_contenidos:, proveedor_de_fecha:)
    @repositorio_contenidos = repositorio_contenidos
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def cargar_pelicula(pelicula_data)
    raise PeliculaYaRegistradaError if @repositorio_contenidos.existe_pelicula?(pelicula_data)

    pelicula = Pelicula.new(pelicula_data:, fecha_alta: @proveedor_de_fecha.fecha_actual)
    @repositorio_contenidos.save(pelicula)
    pelicula
  end
end
