require 'json'
require 'net/http'

class ProveedorDeInformacionOmdb
  def initialize(url:, api_key:)
    @url = url
    @api_key = api_key
  end

  def informacion_de(imdb_id)
    uri = URI(@url)
    uri.query = URI.encode_www_form(i: imdb_id, apikey: @api_key)
    datos = JSON.parse(Net::HTTP.get(uri))
    InformacionDeContenido.new(titulo: datos['Title'], anio: datos['Year'],
                               director: datos['Director'], actores: datos['Actors'],
                               sinopsis: datos['Plot'], puntaje_imdb: datos['imdbRating'])
  end
end
