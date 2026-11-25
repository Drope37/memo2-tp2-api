require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require 'uuid'
require_relative './config/configuration'
require_relative './config/middleware'
require_relative './lib/version'
Dir[File.join(__dir__, 'dominio', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'adaptadores', '*.rb')].each { |file| require file }
require_relative './presentacion/mapeadores_http'

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze
CODIGOS_DE_ERROR_DE_USUARIOS = { CuentaYaRegistradaError => 409,
                                 MailYaRegistradoError => 409,
                                 CuentaNoRegistradaError => 403,
                                 MailNoRegistradoError => 403 }.freeze
CODIGOS_DE_ERROR_DE_VISUALIZACIONES = { MailNoRegistradoError => 403,
                                        ContenidoInexistenteError => 404 }.freeze
CODIGOS_DE_ERROR_DE_CALIFICACIONES = { CuentaNoRegistradaError => 403,
                                       ContenidoYaCalificadoError => 409,
                                       ContenidoNoVistoError => 403 }.freeze
CODIGOS_DE_ERROR_DE_PENDIENTES = { CalificacionPendienteInexistenteError => 404 }.freeze
CODIGOS_DE_ERROR_DE_INFORMACION = { ContenidoInexistenteError => 404,
                                    InformacionNoEncontradaError => 404,
                                    CuentaNoRegistradaError => 403,
                                    ServicioExternoNoDisponibleError => 503 }.freeze
CODIGOS_DE_ERROR_DE_GENEROS = { GeneroInexistenteError => 404,
                                GeneroConContenidosError => 409 }.freeze
CODIGOS_DE_ERROR_DE_LISTA_PARA_VER = { CuentaNoRegistradaError => 403,
                                       ContenidoYaEnListaError => 409,
                                       ContenidoInexistenteError => 404,
                                       ContenidoNoEstaEnListaError => 404 }.freeze
CODIGOS_DE_ERROR_DE_OPINIONES = { ContenidoInexistenteError => 404 }.freeze

METODOS_CON_CUERPO = %w[POST PUT PATCH].freeze
RUTAS_SIN_CUERPO = ['/reset'].freeze

configure do
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger

  repositorio_generos = RepositorioGeneros.new
  repositorio_generos.save('Acción')
  repositorio_generos.save('Ciencia ficción')
  repositorio_generos.save('Drama')
  repositorio_generos.save('Romance')

  set :logger, customer_logger
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  set :host_authorization, { permitted_hosts: [] }
  set :views, File.join(__dir__, CARPETA_VISTAS)
  proveedor_base = ProveedorDeFechaReal.new
  set :proveedor_de_fecha_base, proveedor_base
  set :proveedor_de_fecha, proveedor_base
  omdb = ProveedorDeInformacionOmdb.new(url: ENV.fetch('OMDB_URL', nil),
                                        api_key: ENV.fetch('OMDB_API_KEY', nil))
  set :proveedor_de_informacion, omdb
  use LogMiddleware
  customer_logger.info('Iniciando sistema...')
end

def habilitar_cors(response)
  response.headers['Access-Control-Allow-Origin'] = '*'
  response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, DELETE, OPTIONS, PATCH'
  response.headers['Access-Control-Allow-Headers'] = 'Origin, Content-Type, Accept, Authorization'
end

def espera_cuerpo?(request)
  METODOS_CON_CUERPO.include?(request.request_method) &&
    !RUTAS_SIN_CUERPO.include?(request.path_info)
end

before do
  habilitar_cors(response)

  if !request.body.nil? && request.body.size.positive?
    request.body.rewind
    @json_body = JSON.parse(request.body.read, symbolize_names: true)
  elsif espera_cuerpo?(request)
    raise JSON::ParserError
  end
end

error JSON::ParserError do
  status 400
  json({ error: 'El cuerpo del pedido no es un JSON válido' })
end

def repositorios
  Repositorios.new(
    contenidos: RepositorioContenidos.new,
    usuarios: RepositorioUsuarios.new,
    visualizaciones: RepositorioVisualizaciones.new,
    calificaciones_pendientes: RepositorioCalificacionesPendientes.new,
    calificaciones: RepositorioCalificaciones.new,
    generos: RepositorioGeneros.new,
    contenidos_en_lista: RepositorioContenidosEnLista.new
  )
end

def fiu_flix
  FiuFlix.new(repositorios:, proveedor_de_fecha: settings.proveedor_de_fecha,
              proveedor_de_informacion: settings.proveedor_de_informacion)
end

def catalogo_de_netflix
  CatalogoDeNetflix.new(repositorios:, proveedor_de_fecha: settings.proveedor_de_fecha)
end

def cargar_capitulo_desde(miniserie_imdb_id, capitulo_params)
  capitulo_data = capitulo_data_desde(capitulo_params)
  catalogo_de_netflix.cargar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_data,
                                                   numero: capitulo_params[:numero])
end

def cargar_capitulo_de_serie_desde(serie_imdb_id, capitulo_params)
  capitulo_data = capitulo_data_desde(capitulo_params)
  numero = capitulo_params[:numero]
  temporada = capitulo_params[:temporada]
  catalogo_de_netflix.cargar_capitulo_de_serie(serie_imdb_id, capitulo_data, numero:, temporada:)
end

def resultado_de_capitulo_en_lote(miniserie_imdb_id, capitulo_params)
  capitulo_a_json(cargar_capitulo_desde(miniserie_imdb_id, capitulo_params))
rescue ContenidoInexistenteError
  raise
rescue ErrorDeDominio => e
  { error: e.message }
end

def responder_alta_en_lote(params)
  resultados = params.map do |param|
    yield(param)
  rescue ContenidoInexistenteError
    raise
  rescue ErrorDeDominio => e
    { error: e.message }
  end

  status resultados.any? { |resultado| resultado.key?(:error) } ? 200 : 201
  json(resultados)
end

def servir_swagger
  erb :swagger
end

def registrar_visualizacion_desde(params)
  visualizacion = fiu_flix.registrar_visualizacion(email: params[:email], imdb_id: params[:imdb_id])
  visualizacion_a_json(params[:email], visualizacion)
end

def resultado_de_visualizacion_en_lote(params)
  registrar_visualizacion_desde(params)
rescue ErrorDeDominio => e
  { error: e.message }
end

options '*' do
  habilitar_cors(response)
  200
end

get '/version' do
  json({ version: Version.current, equipo: 'atuel' })
end

get '/health' do
  if EstadoDeLaBase.new.disponible?
    json({ estado: 'ok' })
  else
    logger.error('GET /health: la base no responde')
    status 503
    json({ estado: 'error' })
  end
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

if ENV['FECHA_AJUSTABLE'] == 'true'
  put '/fecha' do
    logger.debug("PUT /fecha: #{@json_body}")
    fecha = Date.parse(@json_body[:fecha])
    settings.proveedor_de_fecha = ProveedorDeFechaFija.new(fecha)
    status 200
    json({ fecha: settings.proveedor_de_fecha.fecha_actual.to_s })
  rescue Date::Error
    status 400
    json({ error: 'Fecha inválida' })
  end

  get '/fecha' do
    logger.debug('GET /fecha')
    status 200
    json({ fecha: settings.proveedor_de_fecha.fecha_actual.to_s })
  end

  delete '/fecha' do
    logger.debug('DELETE /fecha')
    settings.proveedor_de_fecha = settings.proveedor_de_fecha_base
    status 204
  end
end

post '/usuarios' do
  logger.debug("POST /usuarios: #{@json_body}")
  usuario = fiu_flix.registrar_usuario(telegram_id: @json_body[:telegram_id],
                                       email: @json_body[:email])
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

post '/peliculas' do
  logger.debug("POST /peliculas: #{@json_body}")

  if @json_body.is_a?(Array)
    responder_alta_en_lote(@json_body) do |params|
      contenido_data = contenido_data_desde(params)
      pelicula = catalogo_de_netflix.cargar_pelicula(contenido_data)
      contenido_a_json(pelicula)
    end
  else
    contenido_data = contenido_data_desde(@json_body)
    pelicula = catalogo_de_netflix.cargar_pelicula(contenido_data)
    status 201
    json(contenido_a_json(pelicula))
  end
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

patch '/peliculas/:imdb_id' do
  logger.debug("PATCH /peliculas/#{params[:imdb_id]}: #{@json_body}")

  pelicula_editada = catalogo_de_netflix.editar_pelicula(params[:imdb_id], @json_body)
  status 200
  json(contenido_a_json(pelicula_editada))
rescue ContenidoInexistenteError => e
  status 404
  json({ error: e.message })
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

post '/miniseries' do
  logger.debug("POST /miniseries: #{@json_body}")

  if @json_body.is_a?(Array)
    responder_alta_en_lote(@json_body) do |params|
      contenido_data = contenido_data_desde(params)
      miniserie = catalogo_de_netflix.cargar_miniserie(contenido_data)
      miniserie_a_json(miniserie)
    end
  else
    contenido_data = contenido_data_desde(@json_body)
    miniserie = catalogo_de_netflix.cargar_miniserie(contenido_data)
    status 201
    json(miniserie_a_json(miniserie))
  end
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

patch '/miniseries/:imdb_id' do
  logger.debug("PATCH /miniseries/#{params[:imdb_id]}: #{@json_body}")

  miniserie_editada = catalogo_de_netflix.editar_miniserie(params[:imdb_id], @json_body)
  status 200
  json(miniserie_a_json(miniserie_editada))
rescue ContenidoInexistenteError => e
  status 404
  json({ error: e.message })
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

patch '/miniseries/:imdb_id/capitulos/:imdb_id_capitulo' do
  logger.debug(
    "PATCH /miniseries/#{params[:imdb_id]}/capitulos/" \
    "#{params[:imdb_id_capitulo]}: #{@json_body}"
  )
  capitulo = catalogo_de_netflix.editar_capitulo_de_miniserie(params[:imdb_id],
                                                              params[:imdb_id_capitulo],
                                                              @json_body)
  status 200
  json(capitulo_a_json(capitulo))
rescue ContenidoInexistenteError => e
  status 404
  json({ error: e.message })
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

post '/series' do
  logger.debug("POST /series: #{@json_body}")

  if @json_body.is_a?(Array)
    responder_alta_en_lote(@json_body) do |params|
      contenido_data = contenido_data_desde(params)
      serie = catalogo_de_netflix.cargar_serie(contenido_data)
      serie_a_json(serie)
    end
  else
    contenido_data = contenido_data_desde(@json_body)
    serie = catalogo_de_netflix.cargar_serie(contenido_data)
    status 201
    json(serie_a_json(serie))
  end
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

patch '/series/:imdb_id' do
  logger.debug("PATCH /series/#{params[:imdb_id]}: #{@json_body}")

  serie = catalogo_de_netflix.editar_serie(params[:imdb_id], @json_body)
  status 200
  json(serie_a_json(serie))
rescue ContenidoInexistenteError => e
  status 404
  json({ error: e.message })
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

patch '/series/:imdb_id/capitulos/:imdb_id_capitulo' do
  capitulo = catalogo_de_netflix.editar_capitulo_de_serie(
    params[:imdb_id], params[:imdb_id_capitulo], @json_body
  )
  status 200
  json(capitulo_de_serie_a_json(capitulo))
rescue ContenidoInexistenteError, CapituloInexistenteError => e
  status 404
  json({ error: e.message })
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

post '/miniseries/:miniserie_id/capitulos' do
  logger.debug("POST /miniseries/#{params[:miniserie_id]}/capitulos: #{@json_body}")

  miniserie_imdb_id = params[:miniserie_id]

  if @json_body.is_a?(Array)
    responder_alta_en_lote(@json_body) do |param|
      resultado_de_capitulo_en_lote(miniserie_imdb_id, param)
    end
  else
    capitulo = cargar_capitulo_desde(miniserie_imdb_id, @json_body)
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

post '/series/:serie_id/capitulos' do
  logger.debug("POST /series/#{params[:serie_id]}/capitulos: #{@json_body}")

  serie_imdb_id = params[:serie_id]

  if @json_body.is_a?(Array)
    responder_alta_en_lote(@json_body) do |param|
      capitulo = cargar_capitulo_de_serie_desde(serie_imdb_id, param)
      capitulo_de_serie_a_json(capitulo)
    end
  else
    capitulo = cargar_capitulo_de_serie_desde(serie_imdb_id, @json_body)
    status 201
    json(capitulo_de_serie_a_json(capitulo))
  end
rescue ContenidoInexistenteError => e
  status 404
  json({ error: e.message })
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

post '/visualizaciones' do
  logger.debug("POST /visualizaciones: #{@json_body}")

  if @json_body.is_a?(Array)
    resultados = @json_body.map { |params| resultado_de_visualizacion_en_lote(params) }
    status resultados.any? { |resultado| resultado.key?(:error) } ? 200 : 201
    json(resultados)
  else
    status 201
    json(registrar_visualizacion_desde(@json_body))
  end
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_VISUALIZACIONES.fetch(e.class, 400)
  json({ error: e.message })
end

post '/calificaciones' do
  logger.debug("POST /calificaciones: #{@json_body}")
  calificacion = fiu_flix.calificar(telegram_id: @json_body[:telegram_id],
                                    imdb_id: @json_body[:imdb_id], puntaje: @json_body[:puntaje])
  status 201
  json(calificacion_a_json(@json_body[:telegram_id], calificacion))
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_CALIFICACIONES.fetch(e.class, 400)
  json({ error: e.message })
end

get '/novedades/semanales' do
  logger.debug("GET /novedades/semanales: #{params}")
  novedades = fiu_flix.novedades_semanales(params[:telegram_id].to_i)
  json(novedades.map { |novedad| novedad_a_json(novedad) })
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_USUARIOS.fetch(e.class, 400)
  json({ error: e.message })
end

get '/recomendaciones' do
  logger.debug("GET /recomendaciones: #{params}")
  telegram_id = params[:telegram_id].to_i
  recomendados = fiu_flix.recomendacion(telegram_id:, genero: params[:genero])
  json(recomendados.map { |contenido| recomendacion_a_json(contenido) })
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_USUARIOS.fetch(e.class, 400)
  json({ error: e.message })
end

get '/contenidos/informacion' do
  logger.debug("GET /contenidos/informacion: #{params}")
  informacion = fiu_flix.informacion_de_contenido(titulo: params[:titulo],
                                                  telegram_id: params[:telegram_id].to_i)
  if informacion.is_a?(OpcionesDeContenido)
    status 300
    json(opciones_de_contenido_a_json(informacion))
  else
    json(informacion_de_contenido_a_json(informacion))
  end
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_INFORMACION.fetch(e.class, 400)
  json({ error: e.message })
end

get '/contenidos/:imdb_id/informacion' do
  logger.debug("GET /contenidos/#{params[:imdb_id]}/informacion: #{params}")
  informacion = fiu_flix.informacion_de_contenido_elegido(imdb_id: params[:imdb_id],
                                                          telegram_id: params[:telegram_id].to_i)
  json(informacion_de_contenido_a_json(informacion))
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_INFORMACION.fetch(e.class, 400)
  json({ error: e.message })
end

get '/calificaciones/pendientes' do
  logger.debug('GET /calificaciones/pendientes')
  pendientes = fiu_flix.pendientes_sin_preguntar
  json(pendientes.map { |pendiente| calificacion_pendiente_a_json(pendiente) })
end

patch '/calificaciones/pendientes/:id' do
  logger.debug("PATCH /calificaciones/pendientes/#{params[:id]}")
  pendiente = fiu_flix.marcar_pendiente_como_preguntada(params[:id].to_i)
  json(calificacion_pendiente_a_json(pendiente))
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_PENDIENTES.fetch(e.class, 400)
  json({ error: e.message })
end

get '/opiniones' do
  logger.debug("GET /opiniones: #{params}")
  resultado = fiu_flix.opinion_sobre_contenido(email: params[:email], imdb_id: params[:imdb_id])
  json(opinion_sobre_contenido_a_json(params[:email], resultado))
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_USUARIOS.fetch(e.class, 400)
  json({ error: e.message })
end

get '/contenidos/:imdb_id/opiniones' do
  logger.debug("GET /contenidos/#{params[:imdb_id]}/opiniones")
  opiniones = fiu_flix.opiniones_de_los_usuarios_sobre(params[:imdb_id])
  json(opiniones.map { |opinion| opinion_de_usuario_a_json(opinion) })
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_OPINIONES.fetch(e.class, 400)
  json({ error: e.message })
end

get '/generos' do
  logger.debug('GET /generos')
  status 200
  json(catalogo_de_netflix.generos_habilitados)
end

post '/generos' do
  if @json_body.is_a?(Array)
    responder_alta_en_lote(@json_body) do |param|
      { nombre: catalogo_de_netflix.habilitar_genero(param[:nombre]) }
    end
  else
    nombre = catalogo_de_netflix.habilitar_genero(@json_body[:nombre])
    status 201
    json({ nombre: nombre })
  end
rescue ErrorDeDominio => e
  status 400
  json({ error: e.message })
end

patch '/generos/:nombre' do
  logger.debug("PATCH /generos/#{params[:nombre]}: #{@json_body}")
  habilitado = @json_body[:habilitado]
  if habilitado
    catalogo_de_netflix.volver_a_habilitar_genero(params[:nombre])
  else
    catalogo_de_netflix.deshabilitar_genero(params[:nombre])
  end
  json({ nombre: params[:nombre], habilitado: })
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_GENEROS.fetch(e.class, 400)
  json({ error: e.message })
end

post '/lista-para-ver' do
  logger.debug("POST /lista-para-ver: #{@json_body}")
  resultado = if @json_body[:titulo]
                fiu_flix.agregar_a_lista_para_ver_por_titulo(telegram_id: @json_body[:telegram_id],
                                                             titulo: @json_body[:titulo])
              else
                fiu_flix.agregar_a_lista_para_ver(telegram_id: @json_body[:telegram_id],
                                                  imdb_ids: @json_body[:imdb_ids])
              end
  if resultado.is_a?(OpcionesDeContenido)
    status 300
    json(opciones_de_contenido_a_json(resultado))
  else
    status 201
    json(contenidos_agregados_a_json(resultado))
  end
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_LISTA_PARA_VER.fetch(e.class, 400)
  json({ error: e.message })
end

get '/lista-para-ver' do
  logger.debug("GET /lista-para-ver: #{params}")
  contenidos = fiu_flix.lista_para_ver_de(telegram_id: params[:telegram_id].to_i)
  json(lista_para_ver_a_json(contenidos))
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_LISTA_PARA_VER.fetch(e.class, 400)
  json({ error: e.message })
end

delete '/lista-para-ver' do
  logger.debug("DELETE /lista-para-ver: #{params}")
  resultado = fiu_flix.quitar_de_lista_para_ver_por_titulo(telegram_id: params[:telegram_id].to_i,
                                                           titulo: params[:titulo])
  if resultado.is_a?(OpcionesDeContenido)
    status 300
    json(opciones_de_contenido_a_json(resultado))
  else
    json(contenido_resumido_a_json(resultado))
  end
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_LISTA_PARA_VER.fetch(e.class, 400)
  json({ error: e.message })
end

delete '/lista-para-ver/:imdb_id' do
  logger.debug("DELETE /lista-para-ver/#{params[:imdb_id]}: #{params}")
  quitado = fiu_flix.quitar_de_lista_para_ver(telegram_id: params[:telegram_id].to_i,
                                              imdb_id: params[:imdb_id])
  json(contenido_resumido_a_json(quitado))
rescue ErrorDeDominio => e
  status CODIGOS_DE_ERROR_DE_LISTA_PARA_VER.fetch(e.class, 400)
  json({ error: e.message })
end
