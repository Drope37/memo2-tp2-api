require_relative '../errors/errors'

class Generos
  def initialize(repositorio_generos, repositorio_contenidos)
    @repositorio_generos = repositorio_generos
    @repositorio_contenidos = repositorio_contenidos
  end

  def habilitados = @repositorio_generos.habilitados

  def configurado(nombre)
    genero = habilitados.find { |habilitado| habilitado.casecmp?(nombre.to_s) }
    raise GeneroNoConfiguradoError if genero.nil?

    genero
  end

  def validar_habilitados(nombres)
    raise GeneroNoConfiguradoError if (nombres - habilitados).any?
  end

  def habilitar(nombre)
    raise NombreDeGeneroObligatorioError if nombre.to_s.strip.empty?
    raise GeneroYaRegistradoError if @repositorio_generos.existe_nombre?(nombre)

    @repositorio_generos.save(nombre)
    nombre
  end

  def deshabilitar(nombre)
    guardado = @repositorio_generos.nombre_guardado(nombre)
    raise GeneroInexistenteError if guardado.nil?
    raise GeneroConContenidosError if @repositorio_contenidos.del_genero(guardado).any?

    @repositorio_generos.deshabilitar(guardado)
  end

  def volver_a_habilitar(nombre)
    raise GeneroInexistenteError unless @repositorio_generos.existe_nombre?(nombre)

    @repositorio_generos.volver_a_habilitar(nombre)
  end
end
