{ pkgs, lib, config, inputs, ... }:

let
  dbName = "pies";
in
{
  languages.rust.enable = true;

  packages = [
    pkgs.sqlx-cli
  ];

  services.postgres.enable = true;
  services.postgres.initialDatabases = [ { name = dbName; } ];

  # Unix-сокет конкретного checkout: путь приходит из окружения, не зашит в код.
  env.DATABASE_URL = "postgresql:///${dbName}?host=${config.env.PGHOST}";
  env.APP_ADDR = "127.0.0.1:3000";
}
