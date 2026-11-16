class Repositorios
  attr_reader :contenidos, :usuarios, :visualizaciones, :calificaciones_pendientes, :calificaciones

  def initialize(contenidos:, usuarios:, visualizaciones:, calificaciones_pendientes:,
                 calificaciones:)
    @contenidos = contenidos
    @usuarios = usuarios
    @visualizaciones = visualizaciones
    @calificaciones_pendientes = calificaciones_pendientes
    @calificaciones = calificaciones
  end
end
