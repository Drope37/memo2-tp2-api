require_relative 'padron_de_usuarios'
require_relative 'contenido_en_lista'

class ListaParaVer
  def initialize(repositorios)
    @padron = PadronDeUsuarios.new(repositorios.usuarios)
    @repositorio_contenidos = repositorios.contenidos
    @repositorio_contenidos_en_lista = repositorios.contenidos_en_lista
  end

  def agregar(telegram_id:, imdb_ids:)
    usuario = @padron.registrado_de_telegram(telegram_id)
    imdb_ids.each do |imdb_id|
      raise ContenidoYaEnListaError if ya_en_la_lista?(usuario, imdb_id)

      contenido = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
      @repositorio_contenidos_en_lista.save(ContenidoEnLista.new(usuario:, contenido:))
    end
  end

  def agregar_por_titulo(telegram_id:, titulo:)
    contenido = @repositorio_contenidos.buscar_por_titulo(titulo).first
    agregar(telegram_id:, imdb_ids: [contenido.imdb_id])
  end

  def contenidos(telegram_id:)
    usuario = @padron.registrado_de_telegram(telegram_id)
    @repositorio_contenidos_en_lista.contenidos_de(usuario_id: usuario.id)
  end

  private

  def ya_en_la_lista?(usuario, imdb_id)
    @repositorio_contenidos_en_lista.en_lista?(usuario_id: usuario.id, imdb_id:)
  end
end
