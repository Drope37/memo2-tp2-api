require_relative 'padron_de_usuarios'
require_relative 'contenido_en_lista'
require_relative 'opciones_de_contenido'
require_relative 'contenidos_agregados'

class ListaParaVer
  def initialize(repositorios)
    @padron = PadronDeUsuarios.new(repositorios.usuarios)
    @repositorio_contenidos = repositorios.contenidos
    @repositorio_contenidos_en_lista = repositorios.contenidos_en_lista
  end

  def agregar(telegram_id:, imdb_ids:)
    usuario = @padron.registrado_de_telegram(telegram_id)
    contenidos = imdb_ids.map { |imdb_id| @repositorio_contenidos.buscar_por_imdb_id(imdb_id) }
    ya_en_la_lista, agregados = contenidos.partition do |contenido|
      ya_en_la_lista?(usuario, contenido.imdb_id)
    end
    raise ContenidoYaEnListaError if agregados.empty?

    agregados.each do |contenido|
      @repositorio_contenidos_en_lista.save(ContenidoEnLista.new(usuario:, contenido:))
    end
    ContenidosAgregados.new(agregados:, ya_en_la_lista:)
  end

  def agregar_por_titulo(telegram_id:, titulo:)
    @padron.registrado_de_telegram(telegram_id)
    contenidos = @repositorio_contenidos.buscar_por_titulo(titulo)
    raise ContenidoInexistenteError if contenidos.empty?
    return OpcionesDeContenido.new(contenidos:) if contenidos.size > 1

    agregar(telegram_id:, imdb_ids: [contenidos.first.imdb_id])
  end

  def quitar_por_titulo(telegram_id:, titulo:)
    usuario = @padron.registrado_de_telegram(telegram_id)
    en_la_lista = @repositorio_contenidos.buscar_por_titulo(titulo).select do |candidato|
      ya_en_la_lista?(usuario, candidato.imdb_id)
    end
    raise ContenidoNoEstaEnListaError if en_la_lista.empty?
    return OpcionesDeContenido.new(contenidos: en_la_lista) if en_la_lista.size > 1

    contenido = en_la_lista.first
    @repositorio_contenidos_en_lista.borrar(usuario_id: usuario.id, imdb_id: contenido.imdb_id)
    contenido
  end

  def quitar(telegram_id:, imdb_id:)
    usuario = @padron.registrado_de_telegram(telegram_id)
    raise ContenidoNoEstaEnListaError unless ya_en_la_lista?(usuario, imdb_id)

    @repositorio_contenidos_en_lista.borrar(usuario_id: usuario.id, imdb_id:)
    @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
  end

  def al_ver(usuario, contenido)
    @repositorio_contenidos_en_lista.borrar(usuario_id: usuario.id, imdb_id: contenido.imdb_id)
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
