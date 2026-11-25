require 'date'
require_relative '../dominio/capitulo'
require_relative '../dominio/capitulo_data'

class RepositorioCapitulos
  def guardar(contenido_con_capitulos, capitulo)
    id = DB[:capitulos].insert(
      contenido_id: contenido_con_capitulos.id,
      imdb_id: capitulo.imdb_id,
      temporada: capitulo.temporada,
      numero: capitulo.numero,
      titulo: capitulo.titulo,
      anio: capitulo.anio,
      directores: Sequel.pg_array(capitulo.directores, :text),
      fecha_alta: capitulo.fecha_alta,
      created_on: Date.today
    )
    capitulo.asignar_id(id)
    capitulo
  end

  def de_contenido(contenido_id)
    DB[:capitulos].where(contenido_id:).order(:temporada, :numero)
                  .map { |fila| capitulo_desde(fila) }
  end

  def de_contenidos(contenido_ids)
    DB[:capitulos].where(contenido_id: contenido_ids).order(:temporada, :numero).all
                  .group_by { |fila| fila[:contenido_id] }
                  .transform_values { |filas| filas.map { |fila| capitulo_desde(fila) } }
  end

  def existe_imdb_id?(imdb_id) = !DB[:capitulos].where(imdb_id:).empty?

  def contenido_id_de(imdb_id) = DB[:capitulos].first(imdb_id:)&.fetch(:contenido_id)

  def buscar_por_imdb_id(imdb_id)
    fila = DB[:capitulos].first(imdb_id:)
    fila ? capitulo_desde(fila) : nil
  end

  def imdb_id_bloqueado(padre, capitulo)
    DB[:capitulos].where(id: capitulo.id, contenido_id: padre.id).for_update.get(:imdb_id)
  end

  def actualizar(contenido_con_capitulos, capitulo)
    DB[:capitulos].where(id: capitulo.id, contenido_id: contenido_con_capitulos.id)
                  .update(
                    imdb_id: capitulo.imdb_id,
                    titulo: capitulo.titulo,
                    anio: capitulo.anio,
                    directores: Sequel.pg_array(capitulo.directores, :text),
                    updated_on: Date.today
                  )
    capitulo
  end

  def contenido_ids_cargados_desde(fecha)
    DB[:capitulos].where(Sequel[:fecha_alta] >= fecha).select_map(:contenido_id)
  end

  private

  def capitulo_desde(fila)
    capitulo_data = CapituloData.new(
      imdb_id: fila[:imdb_id],
      titulo: fila[:titulo],
      anio: fila[:anio],
      directores: fila[:directores].to_a
    )

    Capitulo.new(
      capitulo_data:,
      numero: fila[:numero],
      temporada: fila[:temporada],
      fecha_alta: fila[:fecha_alta],
      id: fila[:id]
    )
  end
end
