require 'forwardable'

class Pelicula
  extend Forwardable

  attr_reader :pelicula_data, :fecha_alta, :created_on, :updated_on
  attr_accessor :id

  def_delegators :@pelicula_data, :imdb_id, :titulo, :generos, :anio, :directores

  def initialize(pelicula_data:, fecha_alta:, id: nil)
    @pelicula_data = pelicula_data
    @fecha_alta = fecha_alta
    @id = id
  end
end
