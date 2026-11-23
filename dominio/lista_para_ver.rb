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
      contenido = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
      @repositorio_contenidos_en_lista.save(ContenidoEnLista.new(usuario:, contenido:))
    end
  end

  def contenidos(telegram_id:)
    usuario = @padron.registrado_de_telegram(telegram_id)
    @repositorio_contenidos_en_lista.contenidos_de(usuario_id: usuario.id)
  end
end
