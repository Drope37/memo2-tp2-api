require_relative '../errors/errors'

module Identificable
  attr_reader :id

  def asignar_id(id)
    raise IdYaAsignadoError unless @id.nil?

    @id = id
  end
end
