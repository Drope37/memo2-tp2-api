require 'json'
require 'net/http'
require 'semantic_logger'
require_relative '../errors/errors'

class ProveedorDeInformacionOmdb
  SEGUNDOS_DE_ESPERA = 3

  def initialize(url:, api_key:, logger: SemanticLogger['ProveedorDeInformacionOmdb'])
    @url = url
    @api_key = api_key
    @logger = logger
  end

  def informacion_de(imdb_id)
    uri = URI(@url)
    uri.query = URI.encode_www_form(i: imdb_id, apikey: @api_key)
    respuesta = pedir(uri)
    @logger.info("OMDb #{imdb_id}: HTTP #{respuesta.code}")
    raise ServicioExternoNoDisponibleError unless respuesta.is_a?(Net::HTTPSuccess)

    datos = JSON.parse(respuesta.body)
    raise InformacionNoEncontradaError if datos['Response'] == 'False'

    informacion_desde(datos)
  rescue Net::OpenTimeout, Net::ReadTimeout, Errno::ECONNREFUSED, SocketError
    raise ServicioExternoNoDisponibleError
  end

  private

  def pedir(uri)
    Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https',
                                        open_timeout: SEGUNDOS_DE_ESPERA,
                                        read_timeout: SEGUNDOS_DE_ESPERA,
                                        max_retries: 0) do |http|
      http.request(Net::HTTP::Get.new(uri))
    end
  end

  def informacion_desde(datos)
    InformacionDeContenido.new(titulo: datos['Title'], anio: datos['Year'],
                               director: datos['Director'], actores: datos['Actors'],
                               sinopsis: datos['Plot'], puntaje_imdb: datos['imdbRating'],
                               poster: (datos['Poster'] unless datos['Poster'] == 'N/A'))
  end
end
