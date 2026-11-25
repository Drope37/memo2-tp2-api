require 'forwardable'
require_relative 'identificable'

class Contenido
  include Identificable

  extend Forwardable

  attr_reader :contenido_data, :fecha_alta, :created_on, :updated_on
  attr_accessor :id

  def_delegators :@contenido_data, :imdb_id, :titulo, :generos, :anio, :directores

  def initialize(contenido_data:, fecha_alta:, id: nil)
    @contenido_data = contenido_data
    @fecha_alta = fecha_alta
    @id = id
    @created_on = nil
    @updated_on = nil
  end

  def imdb_ids
    [imdb_id]
  end

  def cargado_desde?(fecha)
    fecha_alta >= fecha
  end

  def con_cambios(cambios)
    self.class.new(contenido_data: contenido_data.con_cambios(cambios), **atributos_para_edicion)
  end

  private

  def atributos_para_edicion
    { id: id, fecha_alta: fecha_alta }
  end
end
