require 'integration_helper'
require 'date'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/serie'
require_relative '../../dominio/capitulo'
require_relative '../../persistencia/repositorio_contenidos'

describe 'RepositorioContenidos', :integration do
  let(:repositorio) { RepositorioContenidos.new }
  let(:fecha_alta) { Date.new(2026, 11, 10) }
  let(:matrix) do
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                             generos: ['Acción', 'Ciencia ficción'], anio: 1999,
                             directores: ['Lana Wachowski', 'Lilly Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end
  let(:chernobyl) do
    data = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'],
                             anio: 2019, directores: ['Johan Renck'])
    Miniserie.new(contenido_data: data, fecha_alta:)
  end
  let(:datos_de_dark) do
    ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
                      anio: 2017, directores: ['Baran bo Odar'])
  end
  let(:dark) { Serie.new(contenido_data: datos_de_dark, fecha_alta:) }
  let(:primer_capitulo) do
    data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                            directores: ['Johan Renck'])
    Capitulo.new(capitulo_data: data, numero: 1, temporada: 1, fecha_alta:)
  end

  describe 'guardado y recuperación' do
    describe '#save' do
      it 'asigna un id a la película guardada' do
        repositorio.save(matrix)

        expect(matrix.id).not_to be_nil
      end
    end

    describe '#find' do
      it 'recupera la película guardada con todos sus datos' do
        repositorio.save(matrix)

        expect(repositorio.find(matrix.id)).to have_attributes(
          imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción', 'Ciencia ficción'],
          anio: 1999, directores: ['Lana Wachowski', 'Lilly Wachowski'],
          fecha_alta: Date.new(2026, 11, 5)
        )
      end

      it 'guarda y recupera una miniserie con todos sus datos' do
        repositorio.save(chernobyl)

        expect(repositorio.find(chernobyl.id)).to have_attributes(
          imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'], anio: 2019,
          directores: ['Johan Renck'], fecha_alta:
        )
      end

      it 'guarda y recupera una serie con todos sus datos' do
        repositorio.save(dark)

        recuperada = repositorio.find(dark.id)

        expect(recuperada).to be_a(Serie)
        expect(recuperada).to have_attributes(
          imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'], anio: 2017,
          directores: ['Baran bo Odar'], fecha_alta:, capitulos: []
        )
      end
    end

    describe '#all' do
      it 'recupera todas las películas y miniseries guardadas como tipos distintos' do
        repositorio.save(matrix)
        repositorio.save(chernobyl)

        contenidos = repositorio.all

        expect(contenidos.map(&:titulo)).to contain_exactly('Matrix', 'Chernobyl')
        expect(contenidos.map(&:class)).to contain_exactly(Pelicula, Miniserie)
      end
    end

    describe '#guardar_capitulo' do
      it 'recupera el capítulo dentro de la miniserie a la que pertenece' do
        repositorio.save(chernobyl)

        repositorio.guardar_capitulo(chernobyl, primer_capitulo)

        expect(repositorio.find(chernobyl.id).capitulos).to contain_exactly(
          have_attributes(imdb_id: 'tt8162428', numero: 1, titulo: '1:23:45', anio: 2019,
                          directores: ['Johan Renck'], fecha_alta:, temporada: 1)
        )
      end
    end
  end

  describe 'edición' do
    describe '#actualizar_contenido' do
      context 'al actualizar campos de la ficha' do
        it 'actualiza solo el título y conserva el id y la fecha de alta' do
          repositorio.save(matrix)

          datos_corregidos = ContenidoData.new(
            imdb_id: matrix.imdb_id, titulo: 'Matrix corregida',
            generos: matrix.generos, anio: matrix.anio, directores: matrix.directores
          )
          corregida = Pelicula.new(
            contenido_data: datos_corregidos, fecha_alta: matrix.fecha_alta, id: matrix.id
          )

          repositorio.actualizar_contenido(corregida, campos: [:titulo])

          expect(repositorio.find(matrix.id)).to have_attributes(
            id: matrix.id, imdb_id: matrix.imdb_id, titulo: 'Matrix corregida',
            generos: matrix.generos, anio: matrix.anio, directores: matrix.directores,
            fecha_alta: matrix.fecha_alta
          )
        end

        it 'actualiza varios datos sin cambiar el id ni la fecha de alta' do
          repositorio.save(matrix)

          datos_corregidos = ContenidoData.new(
            imdb_id: matrix.imdb_id, titulo: 'Matrix corregida',
            generos: %w[Drama Acción], anio: 2000, directores: ['Lana Wachowski']
          )
          editada = Pelicula.new(
            contenido_data: datos_corregidos, fecha_alta: matrix.fecha_alta, id: matrix.id
          )

          repositorio.actualizar_contenido(editada, campos: %i[titulo generos anio directores])

          expect(repositorio.find(matrix.id)).to have_attributes(
            id: matrix.id, imdb_id: matrix.imdb_id, titulo: 'Matrix corregida',
            generos: %w[Drama Acción], anio: 2000, directores: ['Lana Wachowski'],
            fecha_alta: matrix.fecha_alta
          )
        end

        it 'conserva los cambios guardados por otro pedido sobre campos distintos' do
          repositorio.save(matrix)
          primera_copia = repositorio.find(matrix.id)
          segunda_copia = repositorio.find(matrix.id)

          corregida = primera_copia.con_cambios(titulo: 'Matrix corregida')
          editada = segunda_copia.con_cambios(anio: 2000)
          repositorio.actualizar_contenido(corregida, campos: [:titulo])
          recuperada = repositorio.actualizar_contenido(editada, campos: [:anio])

          expect(recuperada).to have_attributes(titulo: 'Matrix corregida', anio: 2000)
        end

        it 'actualiza el título de una miniserie sin alterar su id ni sus capítulos' do
          repositorio.save(chernobyl)
          repositorio.guardar_capitulo(chernobyl, primer_capitulo)
          capitulo_antes = DB[:capitulos].first(id: primer_capitulo.id)

          datos = ContenidoData.new(
            imdb_id: chernobyl.imdb_id, titulo: 'Chernobyl corregida',
            generos: chernobyl.generos, anio: chernobyl.anio,
            directores: chernobyl.directores
          )
          editada = Miniserie.new(
            contenido_data: datos, fecha_alta: chernobyl.fecha_alta,
            id: chernobyl.id, capitulos: [primer_capitulo]
          )

          repositorio.actualizar_contenido(editada, campos: [:titulo])

          recuperada = repositorio.find(chernobyl.id)
          expect(recuperada).to have_attributes(
            id: chernobyl.id, imdb_id: chernobyl.imdb_id, titulo: 'Chernobyl corregida',
            generos: chernobyl.generos, anio: chernobyl.anio, directores: chernobyl.directores,
            fecha_alta: chernobyl.fecha_alta
          )
          expect(recuperada.capitulos.map(&:id)).to eq [primer_capitulo.id]
          expect(DB[:capitulos].first(id: primer_capitulo.id)).to eq capitulo_antes
        end
      end

      context 'al cambiar el IMDb ID' do
        let(:imdb_id_nuevo) { 'tt9999999' }
        let(:usuario_id) { DB[:usuarios].insert(telegram_id: 1001, email: 'ana@historial.test') }
        let(:autor_id) { DB[:usuarios].insert(telegram_id: 1002, email: 'pedro@historial.test') }

        def pelicula_con_imdb_id(original, imdb_id)
          datos = ContenidoData.new(
            imdb_id:, titulo: original.titulo, generos: original.generos,
            anio: original.anio, directores: original.directores
          )
          Pelicula.new(contenido_data: datos, fecha_alta: original.fecha_alta, id: original.id)
        end

        def registrar_historial(imdb_id, fecha_creacion: fecha_alta)
          {
            visualizaciones: DB[:visualizaciones].insert(
              usuario_id:, imdb_id:, created_on: fecha_creacion
            ),
            calificaciones: DB[:calificaciones].insert(
              usuario_id: autor_id, imdb_id:, puntaje: 4, created_on: fecha_creacion
            ),
            calificaciones_pendientes: DB[:calificaciones_pendientes].insert(
              usuario_id:, imdb_id:, created_on: fecha_creacion
            )
          }
        end

        def miniserie_con_imdb_corregido
          datos = ContenidoData.new(
            imdb_id: imdb_id_nuevo, titulo: chernobyl.titulo, generos: chernobyl.generos,
            anio: chernobyl.anio, directores: chernobyl.directores
          )
          Miniserie.new(contenido_data: datos, fecha_alta: chernobyl.fecha_alta, id: chernobyl.id)
        end

        it 'cambia el IMDb ID de una película y conserva su id, datos y fechas' do
          repositorio.save(matrix)
          fecha_creacion = DB[:contenidos].where(id: matrix.id).get(:created_on)
          editada = pelicula_con_imdb_id(matrix, imdb_id_nuevo)

          repositorio.actualizar_contenido(editada, campos: [:imdb_id])

          expect(repositorio.find(matrix.id)).to have_attributes(
            id: matrix.id, imdb_id: imdb_id_nuevo, titulo: matrix.titulo,
            generos: matrix.generos, anio: matrix.anio,
            directores: matrix.directores, fecha_alta: matrix.fecha_alta
          )
          expect(repositorio.buscar_por_imdb_id(matrix.imdb_id)).to be_nil
          expect(DB[:contenidos].where(id: matrix.id).get(:created_on)).to eq fecha_creacion
        end

        it 'traslada el historial de la película editada y conserva el de los demás contenidos' do
          repositorio.save(matrix)
          repositorio.save(chernobyl)
          fecha_creacion = Date.new(2026, 11, 1)
          referencias = registrar_historial(matrix.imdb_id, fecha_creacion:)
          otra_id = DB[:visualizaciones].insert(usuario_id:, imdb_id: chernobyl.imdb_id)
          editada = pelicula_con_imdb_id(matrix, imdb_id_nuevo)

          repositorio.actualizar_contenido(editada, campos: [:imdb_id])

          referencias.each do |tabla, id|
            expect(DB[tabla].first(id:))
              .to include(imdb_id: imdb_id_nuevo, created_on: fecha_creacion)
            expect(DB[tabla].where(imdb_id: matrix.imdb_id)).to be_empty
          end
          expect(DB[:visualizaciones].where(id: otra_id).get(:imdb_id)).to eq chernobyl.imdb_id
        end

        it 'traslada la película editada a la lista para ver de quien la tenía' do
          repositorio.save(matrix)
          en_lista_id = DB[:contenidos_en_lista].insert(usuario_id:, imdb_id: matrix.imdb_id)
          editada = pelicula_con_imdb_id(matrix, imdb_id_nuevo)

          repositorio.actualizar_contenido(editada, campos: [:imdb_id])

          expect(DB[:contenidos_en_lista].first(id: en_lista_id)).to include(imdb_id: imdb_id_nuevo)
        end

        it 'traslada el historial de la miniserie y conserva sus capítulos' do
          repositorio.save(chernobyl)
          repositorio.guardar_capitulo(chernobyl, primer_capitulo)
          referencias = registrar_historial(chernobyl.imdb_id)
          fila_antes = DB[:contenidos].first(id: chernobyl.id)
          capitulo_antes = DB[:capitulos].first(id: primer_capitulo.id)

          editada = miniserie_con_imdb_corregido
          recuperada = repositorio.actualizar_contenido(editada, campos: [:imdb_id])

          expect(recuperada).to have_attributes(
            id: chernobyl.id, imdb_id: imdb_id_nuevo, fecha_alta: chernobyl.fecha_alta
          )
          expect(recuperada.capitulos.map(&:id)).to eq [primer_capitulo.id]
          expect(DB[:capitulos].first(id: primer_capitulo.id)).to eq capitulo_antes
          fila_guardada = DB[:contenidos].first(id: chernobyl.id)
          expect(fila_guardada[:created_on]).to eq fila_antes[:created_on]
          referencias.each do |tabla, id|
            expect(DB[tabla].first(id:)).to include(imdb_id: imdb_id_nuevo, created_on: fecha_alta)
            expect(DB[tabla].where(imdb_id: chernobyl.imdb_id)).to be_empty
          end
        end

        it 'revierte la edición de la miniserie si falla el traslado de referencias' do
          repositorio.save(chernobyl)
          referencias = registrar_historial(chernobyl.imdb_id)
          fila_antes = DB[:contenidos].first(id: chernobyl.id)
          allow(repositorio).to receive(:actualizar_referencias).and_wrap_original do |metodo, *ids|
            metodo.call(*ids)
            raise 'Falló el traslado'
          end

          editada = miniserie_con_imdb_corregido

          expect { repositorio.actualizar_contenido(editada, campos: [:imdb_id]) }
            .to raise_error(RuntimeError, 'Falló el traslado')

          expect(DB[:contenidos].first(id: chernobyl.id)).to eq fila_antes
          referencias.each do |tabla, id|
            expect(DB[tabla].first(id:)).to include(imdb_id: chernobyl.imdb_id)
            expect(DB[tabla].where(imdb_id: imdb_id_nuevo)).to be_empty
          end
        end
      end
    end

    describe '#actualizar_capitulo' do
      it 'traslada la visualización al cambiar el IMDb ID de un capítulo de serie' do
        repositorio.save(dark)
        original = repositorio.guardar_capitulo(dark, primer_capitulo)
        usuario_id = DB[:usuarios].insert(telegram_id: 1001, email: 'ana@test.com')
        visualizacion_id = DB[:visualizaciones].insert(usuario_id:, imdb_id: original.imdb_id,
                                                       created_on: fecha_alta)
        imdb_nuevo = 'tt9999999'
        editado = original.con_cambios(imdb_id: imdb_nuevo)

        repositorio.actualizar_capitulo(dark, editado)

        expect(DB[:capitulos].first(id: original.id)).to include(imdb_id: imdb_nuevo)
        expect(DB[:visualizaciones].first(id: visualizacion_id)).to include(imdb_id: imdb_nuevo)
        expect(DB[:visualizaciones].where(imdb_id: original.imdb_id)).to be_empty
      end
    end
  end

  describe 'consultas' do
    describe '#existe_pelicula?' do
      it 'devuelve true si la película ya existe en el repositorio' do
        repositorio.save(matrix)

        expect(repositorio.existe_pelicula?(matrix.contenido_data)).to be true
      end

      it 'devuelve false si la película no existe en el repositorio' do
        expect(repositorio.existe_pelicula?(matrix.contenido_data)).to be false
      end

      it 'distingue películas con el mismo IMDb ID y otros datos diferentes' do
        repositorio.save(matrix)
        otros_datos = ContenidoData.new(
          imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 2002,
          directores: ['Lana Wachowski', 'Lilly Wachowski']
        )

        expect(repositorio.existe_pelicula?(otros_datos)).to be false
      end
    end

    describe '#existe_miniserie?' do
      it 'devuelve true si la miniserie ya existe en el repositorio' do
        repositorio.save(chernobyl)

        expect(repositorio.existe_miniserie?(chernobyl.contenido_data)).to be true
      end

      it 'devuelve false si la miniserie no existe en el repositorio' do
        expect(repositorio.existe_miniserie?(chernobyl.contenido_data)).to be false
      end

      it 'distingue miniseries con el mismo IMDb ID y otro año' do
        repositorio.save(chernobyl)
        otro_anio = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl',
                                      generos: ['Drama'], anio: 2020, directores: ['Johan Renck'])

        expect(repositorio.existe_miniserie?(otro_anio)).to be false
      end
    end

    describe '#existe_serie?' do
      it 'detecta una serie registrada sin confundirla con una miniserie' do
        repositorio.save(Miniserie.new(contenido_data: datos_de_dark, fecha_alta:))
        expect(repositorio.existe_serie?(datos_de_dark)).to be false

        repositorio.save(dark)
        expect(repositorio.existe_serie?(datos_de_dark)).to be true
      end
    end

    describe '#existe_imdb_id?' do
      it 'distingue un IMDb ID registrado de uno libre' do
        repositorio.save(matrix)

        expect(repositorio.existe_imdb_id?('tt0133093')).to be true
        expect(repositorio.existe_imdb_id?('tt9999999')).to be false
      end

      it 'detecta un IMDb ID registrado unicamente como capitulo' do
        repositorio.save(chernobyl)
        repositorio.guardar_capitulo(chernobyl, primer_capitulo)

        expect(repositorio.existe_imdb_id?(primer_capitulo.imdb_id)).to be true
      end
    end

    describe '#buscar_miniseries_por_imdb_id' do
      it 'devuelve todas las miniseries con el IMDb ID y excluye películas' do
        otros_datos = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Otra miniserie',
                                        generos: ['Drama'], anio: 2019,
                                        directores: ['Johan Renck'])
        otra_miniserie = Miniserie.new(contenido_data: otros_datos, fecha_alta:)
        pelicula = Pelicula.new(contenido_data: chernobyl.contenido_data, fecha_alta:)
        [chernobyl, otra_miniserie, pelicula].each { |contenido| repositorio.save(contenido) }

        encontradas = repositorio.buscar_miniseries_por_imdb_id('tt1234567')

        expect(encontradas.map(&:id)).to contain_exactly(chernobyl.id, otra_miniserie.id)
        expect(repositorio.buscar_miniseries_por_imdb_id('tt0000000')).to be_empty
      end
    end

    describe '#buscar_series_por_imdb_id' do
      it 'devuelve la serie con el IMDb ID y excluye miniseries' do
        repositorio.save(dark)
        repositorio.save(Miniserie.new(contenido_data: datos_de_dark, fecha_alta:))

        expect(repositorio.buscar_series_por_imdb_id('tt5753856').map(&:id)).to eq [dark.id]
        expect(repositorio.buscar_series_por_imdb_id('tt0000000')).to be_empty
      end
    end

    describe '#buscar_por_imdb_id' do
      it 'encuentra una película por su IMDb ID' do
        repositorio.save(matrix)

        expect(repositorio.buscar_por_imdb_id('tt0133093').titulo).to eq 'Matrix'
      end

      it 'devuelve nil si el IMDb ID no está cargado' do
        expect(repositorio.buscar_por_imdb_id('tt9999999')).to be_nil
      end

      it 'encuentra un capítulo por su IMDb ID' do
        repositorio.save(chernobyl)
        repositorio.guardar_capitulo(chernobyl, primer_capitulo)

        expect(repositorio.buscar_por_imdb_id('tt8162428').titulo).to eq '1:23:45'
      end
    end

    describe '#buscar_por_imdb_ids' do
      it 'devuelve los contenidos que coinciden con los IMDb IDs pedidos' do
        repositorio.save(matrix)
        repositorio.save(chernobyl)

        encontrados = repositorio.buscar_por_imdb_ids(%w[tt0133093 tt1234567 tt9999999])

        expect(encontrados.map(&:titulo)).to contain_exactly('Matrix', 'Chernobyl')
      end
    end

    describe '#buscar_contenido_de_un_capitulo' do
      it 'busca la miniserie a la que pertenece un capítulo' do
        repositorio.save(chernobyl)
        repositorio.guardar_capitulo(chernobyl, primer_capitulo)

        encontrada = repositorio.buscar_contenido_de_un_capitulo('tt8162428')

        expect(encontrada).to be_a(Miniserie)
        expect(encontrada.id).to eq chernobyl.id
        expect(encontrada.capitulos.map(&:imdb_id)).to eq ['tt8162428']
      end

      it 'recupera la serie y sus capítulos a partir del IMDb ID de un capítulo' do
        repositorio.save(dark)
        repositorio.guardar_capitulo(dark, primer_capitulo)

        encontrada = repositorio.buscar_contenido_de_un_capitulo('tt8162428')

        expect(encontrada).to be_a(Serie)
        expect(encontrada.id).to eq dark.id
        expect(encontrada.capitulos.map(&:imdb_id)).to eq ['tt8162428']
      end

      it 'devuelve nil si el capitulo no esta registrado' do
        expect(repositorio.buscar_contenido_de_un_capitulo('tt9999999')).to be_nil
      end
    end

    describe '#contenidos_cargados_desde' do
      it 'devuelve los contenidos cargados desde la fecha indicada, inclusive' do
        repositorio.save(matrix)
        repositorio.save(chernobyl)

        contenidos = repositorio.contenidos_cargados_desde(Date.new(2026, 11, 10))

        expect(contenidos.map(&:titulo)).to eq ['Chernobyl']
      end

      it 'devuelve los contenidos del más reciente al más antiguo' do
        repositorio.save(matrix)
        repositorio.save(chernobyl)

        contenidos = repositorio.contenidos_cargados_desde(Date.new(2026, 11, 5))

        expect(contenidos.map(&:titulo)).to eq %w[Chernobyl Matrix]
      end
    end

    describe '#del_genero' do
      it 'devuelve los contenidos de un género' do
        repositorio.save(matrix)
        repositorio.save(chernobyl)

        expect(repositorio.del_genero('Acción').map(&:titulo)).to eq ['Matrix']
      end
    end

    describe '#buscar_por_titulo' do
      it 'busca los contenidos con el título pedido' do
        repositorio.save(matrix)
        repositorio.save(chernobyl)

        expect(repositorio.buscar_por_titulo('Matrix').map(&:imdb_id)).to eq ['tt0133093']
      end

      it 'busca los contenidos por título sin distinguir mayúsculas' do
        repositorio.save(matrix)

        expect(repositorio.buscar_por_titulo('matrix').map(&:imdb_id)).to eq ['tt0133093']
      end

      it 'no encuentra contenidos con un título incompleto' do
        repositorio.save(matrix)

        expect(repositorio.buscar_por_titulo('Matri')).to be_empty
      end
    end

    describe '#con_capitulos_cargados_desde' do
      def capitulo(imdb_id, temporada, fecha_alta)
        data = CapituloData.new(imdb_id:, titulo: 'Capítulo 1', anio: 2017,
                                directores: ['Baran bo Odar'])
        Capitulo.new(capitulo_data: data, numero: 1, temporada:, fecha_alta:)
      end

      it 'devuelve los contenidos con capítulos cargados desde la fecha, con todos sus capítulos' do
        [matrix, chernobyl, dark].each { |contenido| repositorio.save(contenido) }
        repositorio.guardar_capitulo(chernobyl, capitulo('tt0000101', 1, Date.new(2026, 11, 1)))
        repositorio.guardar_capitulo(dark, capitulo('tt0000201', 1, Date.new(2026, 11, 1)))
        repositorio.guardar_capitulo(dark, capitulo('tt0000202', 2, Date.new(2026, 11, 10)))

        contenidos = repositorio.con_capitulos_cargados_desde(Date.new(2026, 11, 5))

        expect(contenidos.map(&:titulo)).to eq ['Dark']
        expect(contenidos.first.capitulos.map(&:temporada)).to eq [1, 2]
      end
    end
  end
end
