require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require_relative './config/configuration'
require_relative './lib/version'
Dir[File.join(__dir__, 'dominio', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '*.rb')].each { |file| require file }

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze
CODIGOS_DE_ERROR_DE_USUARIOS = { CuentaYaRegistradaError => 409,
                                 MailYaRegistradoError => 409,
                                 CuentaNoRegistradaError => 403 }.freeze

configure do
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger
  set :logger, customer_logger
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  set :host_authorization, { permitted_hosts: [] }
  set :views, File.join(__dir__, CARPETA_VISTAS)
  set :proveedor_de_fecha, ProveedorDeFechaReal.new
  set :generos, ['Acción', 'Ciencia ficción', 'Drama', 'Romance']
  customer_logger.info('Iniciando sistema...')
end

def habilitar_cors(response)
  response.headers['Access-Control-Allow-Origin'] = '*'
  response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, DELETE, OPTIONS'
  response.headers['Access-Control-Allow-Headers'] = 'Origin, Content-Type, Accept, Authorization'
end

before do
  habilitar_cors(response)

  if !request.body.nil? && request.body.size.positive?
    request.body.rewind
    @params = JSON.parse(request.body.read, symbolize_names: true)
  end
end

def fiu_flix
  FiuFlix.new(repositorio_contenidos: RepositorioContenidos.new,
              repositorio_usuarios: RepositorioUsuarios.new,
              proveedor_de_fecha: settings.proveedor_de_fecha,
              generos: settings.generos)
end

def pelicula_a_json(pelicula)
  {
    id: pelicula.id,
    imdb_id: pelicula.imdb_id,
    titulo: pelicula.titulo,
    generos: pelicula.generos,
    anio: pelicula.anio,
    directores: pelicula.directores,
    fecha_alta: pelicula.fecha_alta.iso8601
  }
end

def miniserie_a_json(miniserie)
  {
    id: miniserie.id,
    imdb_id: miniserie.imdb_id,
    titulo: miniserie.titulo,
    generos: miniserie.generos,
    anio: miniserie.anio,
    directores: miniserie.directores,
    fecha_alta: miniserie.fecha_alta.iso8601,
    capitulos: miniserie.capitulos
  }
end

def usuario_a_json(usuario)
  { id: usuario.id, telegram_id: usuario.telegram_id, email: usuario.email }
end

def contenido_data_desde(params)
  ContenidoData.new(
    imdb_id: params[:imdb_id],
    titulo: params[:titulo],
    generos: params[:generos],
    anio: params[:anio],
    directores: params[:directores]
  )
end

def capitulo_data_desde(params)
  CapituloData.new(
    imdb_id: params[:imdb_id],
    titulo: params[:titulo],
    anio: params[:anio],
    directores: params[:directores]
  )
end

def cargar_capitulo_desde(miniserie_data, capitulo_params)
  capitulo_data = capitulo_data_desde(capitulo_params)
  fiu_flix.cargar_capitulo_de_miniserie(miniserie_data, capitulo_data,
                                        numero: capitulo_params[:numero])
end

def capitulo_a_json(capitulo)
  {
    id: capitulo.id,
    imdb_id: capitulo.imdb_id,
    numero: capitulo.numero,
    titulo: capitulo.titulo,
    anio: capitulo.anio,
    directores: capitulo.directores,
    fecha_alta: capitulo.fecha_alta.iso8601
  }
end

def serie_a_json(serie)
  {
    id: serie.id,
    imdb_id: serie.imdb_id,
    titulo: serie.titulo,
    generos: serie.generos,
    anio: serie.anio,
    directores: serie.directores,
    fecha_alta: serie.fecha_alta.iso8601,
    capitulos: serie.capitulos
  }
end

def novedad_a_json(contenido)
  { titulo: contenido.titulo, generos: contenido.generos }
end

def resultado_de_capitulo_en_lote(miniserie_data, capitulo_params)
  capitulo_a_json(cargar_capitulo_desde(miniserie_data, capitulo_params))
rescue ContenidoInexistenteError
  raise
rescue ErrorDeDominio => e
  { error: e.message }
end

options '*' do
  habilitar_cors(response)
  200
end

def servir_swagger
  erb :swagger
end

get '/version' do
  json({ version: Version.current, equipo: 'atuel' })
end

get '/openapi.json' do
  status 200
  send_file File.join(__dir__, FILEPATH_RELATIVO_OPENAPI)
end

get '/swagger' do
  content_type 'text/html'
  status 200
  servir_swagger
end

post '/reset' do
  status 200
end

post '/usuarios' do
  logger.debug("POST /usuarios: #{@params}")
  usuario = fiu_flix.registrar_usuario(telegram_id: @params[:telegram_id], email: @params[:email])
  status 201
  json(usuario_a_json(usuario))
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_USUARIOS.fetch(e.class, 400)
  json({ error: e.message })
end

get '/usuarios' do
  logger.debug("GET /usuarios: #{params}")
  usuario = fiu_flix.usuario_de_telegram(params[:telegram_id].to_i)
  json([usuario].compact.map { |encontrado| usuario_a_json(encontrado) })
end

get '/usuarios/telegram/:telegram_id' do
  logger.debug("GET /usuarios/telegram/#{params[:telegram_id]}")
  usuario = fiu_flix.usuario_de_telegram(params[:telegram_id].to_i)
  halt 404, json({ error: 'La cuenta de Telegram no está registrada' }) if usuario.nil?

  json(usuario_a_json(usuario))
end

post '/peliculas' do
  logger.debug("POST /peliculas: #{@params}")

  if @params.is_a?(Array)
    resultados = @params.map do |params|
      pelicula_a_json(fiu_flix.cargar_pelicula(contenido_data_desde(params)))
    rescue ErrorDeDominio => e
      { error: e.message }
    end

    status resultados.any? { |resultado| resultado.key?(:error) } ? 200 : 201
    json(resultados)
  else
    contenido_data = contenido_data_desde(@params)
    pelicula = fiu_flix.cargar_pelicula(contenido_data)
    status 201
    json(pelicula_a_json(pelicula))
  end
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

post '/miniseries' do
  logger.debug("POST /miniseries: #{@params}")

  if @params.is_a?(Array)

    resultados = @params.map do |params|
      miniserie = fiu_flix.cargar_miniserie(contenido_data_desde(params))
      miniserie_a_json(miniserie)
    rescue ErrorDeDominio => e
      { error: e.message }
    end

    status resultados.any? { |resultado| resultado.key?(:error) } ? 200 : 201
    json(resultados)
  else
    miniserie = fiu_flix.cargar_miniserie(contenido_data_desde(@params))
    status 201
    json(miniserie_a_json(miniserie))
  end
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

post '/series' do
  logger.debug("POST /series: #{@params}")

  if @params.is_a?(Array)
    resultados = @params.map do |params|
      serie_a_json(fiu_flix.cargar_serie(contenido_data_desde(params)))
    rescue ErrorDeDominio => e
      { error: e.message }
    end

    status resultados.any? { |resultado| resultado.key?(:error) } ? 200 : 201
    json(resultados)
  else
    serie = fiu_flix.cargar_serie(contenido_data_desde(@params))
    status 201
    json(serie_a_json(serie))
  end
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

post '/miniseries/capitulos' do
  logger.debug("POST /miniseries/capitulos: #{@params}")

  miniserie_data = contenido_data_desde(@params[:miniserie])
  capitulo_params = @params[:capitulos]

  if capitulo_params.is_a?(Array)
    resultados = capitulo_params.map do |param|
      resultado_de_capitulo_en_lote(miniserie_data, param)
    end

    status resultados.any? { |resultado| resultado.key?(:error) } ? 200 : 201
    json(resultados)
  else
    capitulo = cargar_capitulo_desde(miniserie_data, capitulo_params)
    status 201
    json(capitulo_a_json(capitulo))
  end
rescue ContenidoInexistenteError => e
  status 404
  json({ error: e.message })
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

get '/novedades/semanales' do
  logger.debug("GET /novedades/semanales: #{params}")
  novedades = fiu_flix.novedades_semanales(params[:telegram_id].to_i)
  json(novedades.map { |contenido| novedad_a_json(contenido) })
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_USUARIOS.fetch(e.class, 400)
  json({ error: e.message })
end
