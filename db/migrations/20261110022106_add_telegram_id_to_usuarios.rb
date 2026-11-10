Sequel.migration do
  up do
    alter_table(:usuarios) do
      add_column :telegram_id, :Bignum
    end
  end

  down do
    alter_table(:usuarios) do
      drop_column :telegram_id
    end
  end
end
