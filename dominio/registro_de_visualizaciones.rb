require_relative 'visualizacion'
require_relative 'capitulo'
require_relative '../errors/errors'

class RegistroDeVisualizaciones
  def initialize(repositorios, pedidos_de_calificacion, lista_para_ver)
    @repositorio_contenidos = repositorios.contenidos
    @repositorio_usuarios = repositorios.usuarios
    @repositorio_visualizaciones = repositorios.visualizaciones
    @pedidos_de_calificacion = pedidos_de_calificacion
    @lista_para_ver = lista_para_ver
  end

  def registrar(email:, imdb_id:)
    contenido = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError if contenido.nil?
    raise ContenidoNoVisualizableError unless contenido.visualizable?

    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise MailNoRegistradoError if usuario.nil?

    visualizacion = Visualizacion.new(usuario:, contenido:)
    @repositorio_visualizaciones.save(visualizacion)

    @pedidos_de_calificacion.al_ver(usuario, contenido)
    @lista_para_ver.al_ver(usuario, contenido)
    pedir_calificacion_de_contenido_con_capitulos(usuario, imdb_id) if contenido.is_a?(Capitulo)

    visualizacion
  end

  private

  def pedir_calificacion_de_contenido_con_capitulos(usuario, imdb_id_capitulo)
    padre = @repositorio_contenidos.buscar_contenido_de_un_capitulo(imdb_id_capitulo)
    return if padre.nil?

    @pedidos_de_calificacion.al_ver_capitulo_de(usuario, padre)
    @lista_para_ver.al_ver(usuario, padre) if visto_por_completo?(usuario, padre)
  end

  def visto_por_completo?(usuario, contenido)
    contenido.visto_por_completo? do |capitulo|
      @repositorio_visualizaciones.vio?(usuario_id: usuario.id, imdb_id: capitulo.imdb_id)
    end
  end
end
