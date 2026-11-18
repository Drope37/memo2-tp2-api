# rubocop:disable all
ENV['LOG_LEVEL'] ||= 'error'
ENV['APP_MODE'] = 'test'
require 'rack/test'
require 'rspec/expectations'
ENV['FECHA_AJUSTABLE'] = 'true'

require_relative '../../config/configuration'
require 'faraday'

Sequel.extension :migration
db = Configuration.db
db.loggers << Configuration.logger
Sequel::Migrator.run(db, 'db/migrations')

require_relative '../../app.rb'

include Rack::Test::Methods
def app
  Sinatra::Application
end

Before do
  @generos_al_inicio = DB[:generos].select_map(:nombre)
end

After do |_scenario|
  Faraday.post('/reset')
  RepositorioVisualizaciones.new.delete_all
  RepositorioContenidos.new.delete_all
  RepositorioCalificacionesPendientes.new.delete_all
  RepositorioCalificaciones.new.delete_all
  RepositorioUsuarios.new.delete_all
  DB[:generos].exclude(nombre: @generos_al_inicio).delete
  proveedor_de_fecha = ProveedorDeFechaReal.new
  Sinatra::Application.set :proveedor_de_fecha_base, proveedor_de_fecha
  Sinatra::Application.set :proveedor_de_fecha, proveedor_de_fecha
end
