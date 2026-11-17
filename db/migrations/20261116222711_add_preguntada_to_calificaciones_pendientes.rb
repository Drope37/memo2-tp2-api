Sequel.migration do
  up do
    alter_table(:calificaciones_pendientes) do
      add_column :preguntada, TrueClass, null: false, default: false
    end
  end

  down do
    alter_table(:calificaciones_pendientes) do
      drop_column :preguntada
    end
  end
end
