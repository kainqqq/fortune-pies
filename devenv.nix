{ pkgs, lib, config, inputs, ... }:

let
  dbName = "pies";
  dbUser = builtins.getEnv "USER";
in
{
  languages.rust.enable = true;

  packages = [
    pkgs.sqlx-cli
    pkgs.xh
  ];

  services.postgres.enable = true;
  services.postgres.initialDatabases = [ { name = dbName; } ];
  services.postgres.listen_addresses = "127.0.0.1";
  services.postgres.port = 5432;

  env.PGUSER = dbUser;
  env.PGDATABASE = dbName;
  # Имя пользователя указано явно: sqlx не должен ничего додумывать.
  env.DATABASE_URL = "postgresql://${dbUser}@127.0.0.1:${toString config.env.PGPORT}/${dbName}";

  tasks."app:migrate" = {
    exec = "sqlx migrate run";
    after = [ "devenv:processes:postgres@ready" ];
  };

  processes.api = {
    exec = "cargo run";
    after = [ "app:migrate" ];
    ports.http.allocate = 3000;
    env.PORT = toString config.processes.api.ports.http.value;
  };
}
