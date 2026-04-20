# SQL Server con script de inicializacion automatica
FROM mcr.microsoft.com/mssql/server:2022-latest

ENV ACCEPT_EULA=Y
ENV SA_PASSWORD=TuPassword123
ENV MSSQL_PID=Express

USER root

# Copiar script de inicializacion y script de entrypoint
COPY init.sql /init.sql
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER mssql

EXPOSE 1433
ENTRYPOINT ["/entrypoint.sh"]
