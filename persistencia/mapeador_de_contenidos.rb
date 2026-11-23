require 'sequel'
require_relative '../dominio/contenido_data'
require_relative '../dominio/pelicula'
require_relative '../dominio/miniserie'
require_relative '../dominio/serie'

class MapeadorDeContenidos
  def desde_fila(fila, capitulos: [])
    contenido_data = ContenidoData.new(
      imdb_id: fila[:imdb_id],
      titulo: fila[:titulo],
      generos: fila[:generos].to_a,
      anio: fila[:anio],
      directores: fila[:directores].to_a
    )
    atributos = { fecha_alta: fila[:fecha_alta], id: fila[:id] }

    case fila[:tipo]
    when 'pelicula'
      Pelicula.new(contenido_data:, **atributos)
    when 'miniserie'
      Miniserie.new(contenido_data:, capitulos:, **atributos)
    when 'serie'
      Serie.new(contenido_data:, capitulos:, **atributos)
    else
      raise "Tipo de contenido desconocido: #{fila[:tipo]}"
    end
  end

  def atributos_de(datos)
    {
      imdb_id: datos.imdb_id,
      titulo: datos.titulo,
      generos: Sequel.pg_array(datos.generos, :text),
      anio: datos.anio,
      directores: Sequel.pg_array(datos.directores, :text)
    }
  end

  def changeset(contenido)
    atributos_de(contenido).merge(tipo: tipo_de(contenido), fecha_alta: contenido.fecha_alta)
  end

  def tipo_de(contenido)
    case contenido
    when Pelicula then 'pelicula'
    when Miniserie then 'miniserie'
    when Serie then 'serie'
    else raise ArgumentError, 'Tipo de contenido desconocido'
    end
  end
end
