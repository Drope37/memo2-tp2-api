class ErrorDeDominio < StandardError
end

class DatosFaltantesError < ErrorDeDominio
  DEFAULT_MESSAGE = 'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class AnioInvalidoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'El año tiene que ser un número'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class GenerosInvalidosError < ErrorDeDominio
  DEFAULT_MESSAGE = 'Los géneros tienen que ser una lista'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class DirectoresInvalidosError < ErrorDeDominio
  DEFAULT_MESSAGE = 'Los directores tienen que ser una lista'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class PeliculaYaRegistradaError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La película ya se encuentra registrada'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class MiniserieYaRegistradaError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La miniserie ya se encuentra registrada'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class GeneroNoConfiguradoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'Uno o más géneros no están configurados en el sistema'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class CuentaYaRegistradaError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La cuenta de Telegram ya está registrada'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class MailRequeridoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'El mail es obligatorio'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class ImdbIdRequeridoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'El imdb id es obligatorio'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class CuentaRequeridaError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La cuenta de Telegram es obligatoria'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class CuentaInvalidaError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La cuenta de Telegram tiene que ser un número'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class MailInvalidoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'El mail no tiene un formato válido'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class MailYaRegistradoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'El mail ya está registrado'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class DatosFaltantesCapituloError < ErrorDeDominio
  def initialize
    super('Los campos imdb_id, titulo, anio y directores son obligatorios')
  end
end

class CapituloSinTemporadaError < ErrorDeDominio
  def initialize
    super('El capítulo debe tener una temporada asociada')
  end
end

class CapituloYaRegistradoError < ErrorDeDominio
  def initialize
    super('El capítulo ya se encuentra registrado')
  end
end

class ContenidoInexistenteError < ErrorDeDominio
  def initialize
    super('El contenido no existe')
  end
end

class CapituloInexistenteError < ErrorDeDominio
  def initialize
    super('El capítulo no existe')
  end
end

class CapituloFueraDeOrdenError < ErrorDeDominio
  def initialize
    super('El capítulo está fuera de orden')
  end
end

class CuentaNoRegistradaError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La cuenta de Telegram no está registrada'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class SerieYaRegistradaError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La serie ya se encuentra registrada'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class ContenidoNoVisualizableError < ErrorDeDominio
  DEFAULT_MESSAGE = 'Solo se pueden ver películas y capítulos'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class MailNoRegistradoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'El mail no está registrado'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class ContenidoYaCalificadoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'El contenido ya fue calificado'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class PuntajeInvalidoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'El puntaje debe ser un número del 1 al 5'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class ContenidoNoVistoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'Solo se pueden calificar contenidos vistos'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class ImdbIdYaRegistradoError < ErrorDeDominio
  DEFAULT_MESSAGE = 'Ya hay un contenido registrado con ese imdb id'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class NombreDeGeneroObligatorioError < ErrorDeDominio
  def initialize
    super('El nombre del género es obligatorio')
  end
end

class GeneroYaRegistradoError < ErrorDeDominio
  def initialize
    super('El género ya se encuentra registrado')
  end
end

class DatosFaltantesVisualizacionError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La visualización necesita un usuario y un contenido'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class ComparacionDeCapitulosNoDefinidaError < StandardError
  DEFAULT_MESSAGE = 'Cada tipo de contenido con capítulos tiene que definir qué capítulos ' \
                    'compara'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class NumeroDeCapituloNoEditableError < ErrorDeDominio
  def initialize
    super('El número del capítulo no se puede editar')
  end
end

class TemporadaDeCapituloNoEditableError < ErrorDeDominio
  def initialize
    super('La temporada del capítulo no se puede editar')
  end
end

class InformacionNoEncontradaError < ErrorDeDominio
  def initialize
    super('No hay información del contenido')
  end
end

class ServicioExternoNoDisponibleError < ErrorDeDominio
  def initialize
    super('El servicio externo no está disponible')
  end
end

class GeneroInexistenteError < ErrorDeDominio
  def initialize
    super('El género no existe')
  end
end

class GeneroConContenidosError < ErrorDeDominio
  def initialize
    super('No se puede deshabilitar un género con contenidos')
  end
end

class ContenidoYaEnListaError < ErrorDeDominio
  def initialize
    super('El contenido ya está en la lista para ver')
  end
end

class IdYaAsignadoError < StandardError
  DEFAULT_MESSAGE = 'El id de una entidad no se puede cambiar'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class ContenidoNoEstaEnListaError < ErrorDeDominio
  def initialize
    super('El contenido no está en la lista para ver')
  end
end

class CalificacionPendienteInexistenteError < ErrorDeDominio
  DEFAULT_MESSAGE = 'La calificación pendiente no existe'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end
