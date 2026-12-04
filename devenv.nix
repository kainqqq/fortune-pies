{ pkgs, lib, config, inputs, ... }:

let
  dbName = "pies";
in
{
  languages.rust.enable = true;

  packages = [
    pkgs.sqlx-cli
    pkgs.xh
  ];

  services.postgres.enable = true;
  services.postgres.initialDatabases = [ { name = dbName; } ];

  env.DATABASE_URL = "postgresql:///${dbName}?host=${config.env.PGHOST}";
  env.APP_ADDR = "127.0.0.1:3000";
}
