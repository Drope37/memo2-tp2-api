class Opinion
  attr_reader :nombre, :puntos

  def initialize(nombre, puntos)
    @nombre = nombre
    @puntos = puntos
  end

  SUPER_LIKE = new('Super Like', 2)
  LIKE = new('Like', 1)
  DISLIKE = new('Dislike', -1)
  SIN_DEFINIR = new('Sin definir', 0)
end
