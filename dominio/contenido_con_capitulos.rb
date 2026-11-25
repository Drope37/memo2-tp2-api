require_relative 'contenido'
require_relative '../errors/errors'

class ContenidoConCapitulos < Contenido
  attr_reader :capitulos

  def initialize(contenido_data:, fecha_alta:, id: nil, capitulos: [])
    super(contenido_data:, fecha_alta:, id:)
    @capitulos = capitulos
  end

  def visualizable? = false

  def imdb_ids
    [imdb_id] + @capitulos.map(&:imdb_id)
  end

  def agregar_capitulo(capitulo)
    raise CapituloYaRegistradoError if duplicado?(capitulo)
    raise CapituloFueraDeOrdenError unless capitulo.numero == siguiente_numero_para(capitulo)

    @capitulos << capitulo
  end

  def buscar_capitulo_por_imdb_id(imdb_id)
    @capitulos.find { |capitulo| capitulo.imdb_id == imdb_id }
  end

  def temporadas_con_capitulos_desde(fecha)
    @capitulos.select { |capitulo| capitulo.fecha_alta >= fecha }.map(&:temporada).uniq
  end

  def visto_por_completo?(&capitulo_visto)
    @capitulos.any? && @capitulos.all?(&capitulo_visto)
  end

  def fecha_del_ultimo_capitulo_de(temporada)
    @capitulos.select { |capitulo| capitulo.temporada == temporada }.map(&:fecha_alta).max
  end

  private

  def atributos_para_edicion
    super.merge(capitulos: @capitulos.dup)
  end

  def capitulos_comparables(_capitulo)
    raise ComparacionDeCapitulosNoDefinidaError
  end

  def duplicado?(capitulo)
    @capitulos.any? { |c| c.imdb_id == capitulo.imdb_id } ||
      capitulos_comparables(capitulo).any? { |c| c.numero == capitulo.numero }
  end

  def siguiente_numero_para(capitulo)
    (capitulos_comparables(capitulo).map(&:numero).max || 0) + 1
  end
end
