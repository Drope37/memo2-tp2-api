# rubocop:disable all
require 'spec_helper'
require_relative '../config/configuration'
require_relative '../persistencia/repositorio_usuarios'
require_relative '../persistencia/repositorio_contenidos'
require_relative '../persistencia/repositorio_visualizaciones'
require_relative '../persistencia/repositorio_calificaciones_pendientes'
require_relative '../persistencia/repositorio_calificaciones'

ENV['APP_MODE'] = 'test'
RSpec.configure do |config|
  config.before :suite do
    DB = Configuration.db
    Sequel.extension :migration
    logger = Configuration.logger
    db = Configuration.db
    db.loggers << logger
    Sequel::Migrator.run(db, 'db/migrations')
  end

  config.after :each do
    RepositorioVisualizaciones.new.delete_all
    RepositorioCalificacionesPendientes.new.delete_all
    RepositorioCalificaciones.new.delete_all
    RepositorioUsuarios.new.delete_all
    RepositorioContenidos.new.delete_all
  end
end
