#!/bin/bash
# Inicia SQL Server en background y ejecuta el script de inicializacion

/opt/mssql/bin/sqlservr &
SQL_PID=$!

echo "Esperando que SQL Server inicie..."
sleep 30

echo "Ejecutando script de inicializacion..."
/opt/mssql-tools18/bin/sqlcmd \
    -S localhost \
    -U sa \
    -P "$SA_PASSWORD" \
    -i /init.sql \
    -C \
    -No

echo "Base de datos inicializada correctamente."

# Mantener SQL Server en primer plano
wait $SQL_PID
