class Repositorios
  attr_reader :contenidos, :usuarios, :visualizaciones, :calificaciones_pendientes

  def initialize(contenidos:, usuarios:, visualizaciones:, calificaciones_pendientes:)
    @contenidos = contenidos
    @usuarios = usuarios
    @visualizaciones = visualizaciones
    @calificaciones_pendientes = calificaciones_pendientes
  end
end
