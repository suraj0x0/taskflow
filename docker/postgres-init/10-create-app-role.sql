\getenv app_username TASKFLOW_DB_USERNAME
\getenv app_password TASKFLOW_DB_PASSWORD
\getenv database_name POSTGRES_DB

CREATE ROLE :"app_username" LOGIN PASSWORD :'app_password';
GRANT CONNECT ON DATABASE :"database_name" TO :"app_username";
GRANT USAGE, CREATE ON SCHEMA public TO :"app_username";
