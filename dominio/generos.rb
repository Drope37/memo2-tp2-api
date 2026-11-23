require_relative '../errors/errors'

class Generos
  def initialize(repositorio_generos)
    @repositorio_generos = repositorio_generos
  end

  def habilitados = @repositorio_generos.habilitados

  def configurado(nombre)
    genero = habilitados.find { |habilitado| habilitado.casecmp?(nombre.to_s) }
    raise GeneroNoConfiguradoError if genero.nil?

    genero
  end

  def habilitar(nombre)
    raise NombreDeGeneroObligatorioError if nombre.to_s.strip.empty?
    raise GeneroYaRegistradoError if @repositorio_generos.existe_nombre?(nombre)

    @repositorio_generos.save(nombre)
    nombre
  end

  def deshabilitar(nombre)
    raise GeneroInexistenteError unless @repositorio_generos.existe_nombre?(nombre)

    @repositorio_generos.deshabilitar(nombre)
  end
end
