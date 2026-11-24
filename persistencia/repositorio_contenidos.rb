require_relative './abstract_repository'
require_relative '../errors/errors'
require_relative './mapeador_de_contenidos'
require_relative './repositorio_capitulos'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Contenido'

  def initialize(repositorio_capitulos: RepositorioCapitulos.new)
    super()
    @repositorio_capitulos = repositorio_capitulos
    @mapeador = MapeadorDeContenidos.new
  end

  def existe_pelicula?(data) = dataset_de_contenido('pelicula', data).count.positive?
  def existe_miniserie?(data) = dataset_de_contenido('miniserie', data).count.positive?
  def existe_serie?(data) = dataset_de_contenido('serie', data).count.positive?

  def existe_imdb_id?(imdb_id)
    !dataset.where(imdb_id:).empty? || @repositorio_capitulos.existe_imdb_id?(imdb_id)
  end

  def buscar_miniseries_por_imdb_id(imdb_id) = load_collection(dataset.where(tipo: 'miniserie',
                                                                             imdb_id:).all)

  def buscar_series_por_imdb_id(imdb_id) = load_collection(dataset.where(tipo: 'serie',
                                                                         imdb_id:).all)

  def buscar_por_titulo(titulo)
    mismo_titulo = { Sequel.function(:lower, :titulo) => Sequel.function(:lower, titulo) }
    load_collection(dataset.where(mismo_titulo).all)
  end

  def buscar_por_imdb_id(imdb_id)
    fila = dataset.first(imdb_id:)
    fila ? load_object(fila) : @repositorio_capitulos.buscar_por_imdb_id(imdb_id)
  end

  def buscar_por_imdb_ids(imdb_ids) = load_collection(dataset.where(imdb_id: imdb_ids).all)

  def guardar_capitulo(contenido_con_capitulos, capitulo)
    @repositorio_capitulos.guardar(contenido_con_capitulos, capitulo)
  end

  def contenidos_cargados_desde(fecha)
    load_collection dataset.where(Sequel[:fecha_alta] >= fecha).order(Sequel.desc(:fecha_alta))
  end

  def con_capitulos_cargados_desde(fecha)
    load_collection dataset.where(id: @repositorio_capitulos.contenido_ids_cargados_desde(fecha))
  end

  def del_genero(genero)
    load_collection dataset.where(Sequel.lit('? = ANY(generos)', genero))
  end

  def buscar_contenido_de_un_capitulo(imdb_id_capitulo)
    contenido_id = @repositorio_capitulos.contenido_id_de(imdb_id_capitulo)
    fila = contenido_id && dataset.first(id: contenido_id, tipo: %w[miniserie serie])
    fila && load_object(fila)
  end

  def actualizar_contenido(contenido, campos:)
    DB.transaction do
      fila = dataset.where(id: contenido.id, tipo: @mapeador.tipo_de(contenido))
      registro = fila.for_update.first
      raise ContenidoInexistenteError if registro.nil?

      actualizar_datos(fila, contenido, campos, registro[:imdb_id])
      load_object(fila.first)
    end
  end

  def actualizar_capitulo(padre, capitulo)
    DB.transaction do
      imdb_id_anterior = @repositorio_capitulos.imdb_id_bloqueado(padre, capitulo)
      raise ContenidoInexistenteError if imdb_id_anterior.nil?

      actualizado = @repositorio_capitulos.actualizar(padre, capitulo)
      if imdb_id_anterior != actualizado.imdb_id
        actualizar_referencias(imdb_id_anterior, actualizado.imdb_id)
      end
      actualizado
    end
  end

  protected

  def load_collection(filas)
    filas = filas.to_a
    capitulos = @repositorio_capitulos.de_contenidos(filas.map { |fila| fila[:id] })
    filas.map { |fila| load_object(fila, capitulos.fetch(fila[:id], [])) }
  end

  def load_object(fila, capitulos = nil)
    if capitulos.nil? && %w[miniserie serie].include?(fila[:tipo])
      capitulos = @repositorio_capitulos.de_contenido(fila[:id])
    end

    @mapeador.desde_fila(fila, capitulos: capitulos || [])
  end

  def changeset(contenido) = @mapeador.changeset(contenido)

  private

  def dataset_de_contenido(tipo, contenido_data)
    dataset.where(@mapeador.atributos_de(contenido_data).merge(tipo:))
  end

  def actualizar_datos(fila, contenido, campos, imdb_id_anterior)
    cambios = @mapeador.atributos_de(contenido).slice(*campos)
    fila.update(cambios.merge(updated_on: Date.today))
    imdb_id_nuevo = cambios.fetch(:imdb_id, imdb_id_anterior)
    actualizar_referencias(imdb_id_anterior, imdb_id_nuevo) if imdb_id_nuevo != imdb_id_anterior
  end

  def de_un_capitulo(tipo, imdb_id_capitulo)
    contenido_id = @repositorio_capitulos.contenido_id_de(imdb_id_capitulo)
    fila = contenido_id && dataset.first(id: contenido_id, tipo:)
    fila && load_object(fila)
  end

  def actualizar_referencias(imdb_id_anterior, imdb_id_nuevo)
    %i[visualizaciones calificaciones calificaciones_pendientes].each do |tabla|
      DB[tabla].where(imdb_id: imdb_id_anterior).update(imdb_id: imdb_id_nuevo)
    end
  end
end
