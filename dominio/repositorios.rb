class Repositorios
  attr_reader :contenidos, :usuarios, :visualizaciones

  def initialize(contenidos:, usuarios:, visualizaciones:)
    @contenidos = contenidos
    @usuarios = usuarios
    @visualizaciones = visualizaciones
  end
end
