require 'forwardable'
require_relative 'capitulo_data'
require_relative 'identificable'
require_relative '../errors/errors'

class Capitulo
  include Identificable

  extend Forwardable

  attr_reader :capitulo_data, :numero, :temporada, :fecha_alta,
              :created_on, :updated_on
  attr_accessor :id

  def_delegators :@capitulo_data, :imdb_id, :titulo, :anio, :directores

  def initialize(capitulo_data:, numero:, fecha_alta:, temporada: 1, id: nil)
    raise CapituloSinTemporadaError if temporada.nil?

    @capitulo_data = capitulo_data
    @numero = numero
    @temporada = temporada
    @fecha_alta = fecha_alta
    @id = id
    @created_on = nil
    @updated_on = nil
  end

  def visualizable? = true

  def pide_calificacion_al_verse? = false

  def con_cambios(cambios)
    raise NumeroDeCapituloNoEditableError if cambios.key?(:numero)
    raise TemporadaDeCapituloNoEditableError if cambios.key?(:temporada)

    self.class.new(capitulo_data: capitulo_data.con_cambios(cambios), numero: numero,
                   temporada: temporada, fecha_alta: fecha_alta, id: id)
  end
end
