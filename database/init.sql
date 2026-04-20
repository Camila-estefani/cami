-- Script de inicializacion de la base de datos
-- Ejecutar despues de que SQL Server este corriendo

-- Crear base de datos
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'proyecto_db')
BEGIN
    CREATE DATABASE proyecto_db;
END
GO

USE proyecto_db;
GO

-- Crear tabla productos
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='productos' AND xtype='U')
BEGIN
    CREATE TABLE productos (
        id          INT IDENTITY(1,1) PRIMARY KEY,
        nombre      NVARCHAR(100) NOT NULL,
        descripcion NVARCHAR(255),
        precio      DECIMAL(10, 2)
    );
END
GO

-- Insertar datos de prueba
IF NOT EXISTS (SELECT TOP 1 1 FROM productos)
BEGIN
    INSERT INTO productos (nombre, descripcion, precio) VALUES
        ('Laptop Pro',      'Laptop de alto rendimiento 16GB RAM', 1299.99),
        ('Mouse Inalambrico','Mouse ergonomico con receptor USB',    29.99),
        ('Teclado Mecanico', 'Teclado RGB switches blue',            89.99),
        ('Monitor 27"',     'Monitor IPS 4K 144Hz',                 499.99),
        ('Auriculares BT',  'Auriculares Bluetooth cancelacion ruido', 149.99);
END
GO
