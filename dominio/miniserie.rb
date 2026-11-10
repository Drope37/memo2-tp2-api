require 'forwardable'
require_relative 'miniserie_data'

class Miniserie
  extend Forwardable

  attr_reader :miniserie_data, :fecha_alta, :capitulos, :created_on, :updated_on
  attr_accessor :id

  def_delegators :@miniserie_data, :imdb_id, :titulo, :generos, :anio, :directores

  def initialize(miniserie_data:, fecha_alta:, id: nil, capitulos: [])
    @miniserie_data = miniserie_data
    @fecha_alta = fecha_alta
    @id = id
    @capitulos = capitulos
    @created_on = nil
    @updated_on = nil
  end
end
