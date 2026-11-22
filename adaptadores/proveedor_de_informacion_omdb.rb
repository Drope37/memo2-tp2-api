require 'json'
require 'net/http'
require 'semantic_logger'
require_relative '../errors/errors'

class ProveedorDeInformacionOmdb
  def initialize(url:, api_key:, logger: SemanticLogger['ProveedorDeInformacionOmdb'])
    @url = url
    @api_key = api_key
    @logger = logger
  end

  def informacion_de(imdb_id)
    uri = URI(@url)
    uri.query = URI.encode_www_form(i: imdb_id, apikey: @api_key)
    respuesta = Net::HTTP.get_response(uri)
    @logger.info("OMDb #{imdb_id}: HTTP #{respuesta.code}")
    raise ServicioExternoNoDisponibleError unless respuesta.is_a?(Net::HTTPSuccess)

    datos = JSON.parse(respuesta.body)
    raise InformacionNoEncontradaError if datos['Response'] == 'False'

    informacion_desde(datos)
  end

  private

  def informacion_desde(datos)
    InformacionDeContenido.new(titulo: datos['Title'], anio: datos['Year'],
                               director: datos['Director'], actores: datos['Actors'],
                               sinopsis: datos['Plot'], puntaje_imdb: datos['imdbRating'],
                               poster: (datos['Poster'] unless datos['Poster'] == 'N/A'))
  end
end
