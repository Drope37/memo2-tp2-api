require_relative 'visualizacion'
require_relative 'capitulo'
require_relative '../errors/errors'

class RegistroDeVisualizaciones
  def initialize(repositorios, pedidos_de_calificacion)
    @repositorio_contenidos = repositorios.contenidos
    @repositorio_usuarios = repositorios.usuarios
    @repositorio_visualizaciones = repositorios.visualizaciones
    @pedidos_de_calificacion = pedidos_de_calificacion
  end

  def registrar(email:, imdb_id:)
    contenido = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError if contenido.nil?
    raise ContenidoNoVisualizableError unless contenido.visualizable?

    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise MailNoRegistradoError if usuario.nil?

    visualizacion = Visualizacion.new(usuario_id: usuario.id, imdb_id:)
    @repositorio_visualizaciones.save(visualizacion)

    @pedidos_de_calificacion.al_ver(usuario, contenido)
    pedir_calificacion_de_contenido_con_capitulos(usuario, imdb_id) if contenido.is_a?(Capitulo)

    visualizacion
  end

  private

  def pedir_calificacion_de_contenido_con_capitulos(usuario, imdb_id_capitulo)
    miniserie = @repositorio_contenidos.buscar_miniserie_de_un_capitulo(imdb_id_capitulo)
    return @pedidos_de_calificacion.al_completar_miniserie(usuario, miniserie) if miniserie

    serie = @repositorio_contenidos.buscar_serie_de_un_capitulo(imdb_id_capitulo)
    @pedidos_de_calificacion.al_completar_serie(usuario, serie) if serie
  end
end
