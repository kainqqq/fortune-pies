{ pkgs, lib, config, inputs, ... }:

let
  dbName = "pies";
  dbUser = builtins.getEnv "USER";
  instanceId = builtins.substring 0 12 (builtins.hashString "sha256" config.devenv.root);
  apiHostname = "api.fortune-pies-${instanceId}.localhost";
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
  env.DATABASE_URL = "postgresql://${dbUser}@127.0.0.1:${toString config.env.PGPORT}/${dbName}";
  env.API_URL = "http://${apiHostname}";

  tasks."app:migrate" = {
    exec = "sqlx migrate run";
    after = [ "devenv:processes:postgres@ready" ];
  };

  processes.api = {
    exec = "cargo run";
    after = [ "app:migrate" ];
    ports.http.allocate = 3000;
    env.PORT = toString config.processes.api.ports.http.value;
    proxy.hostname = apiHostname;
  };

  process.proxy.enable = true;
}
