{ pkgs, lib, config, inputs, ... }:

let
  dbName = "pies";
  dbUser = builtins.getEnv "USER";
in
{
  languages.rust.enable = true;

  packages = [
    pkgs.sqlx-cli
  ];

  services.postgres.enable = true;
  services.postgres.initialDatabases = [ { name = dbName; } ];

  env.PGUSER = dbUser;
  env.PGDATABASE = dbName;
  env.DATABASE_URL = "postgresql:///${dbName}?host=${config.env.PGHOST}";
  env.APP_ADDR = "127.0.0.1:3000";
}
