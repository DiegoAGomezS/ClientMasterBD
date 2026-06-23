-- ==========================================================================================
-- SCRIPT GENERAL FINAL: ClientMasterBD (CORREGIDO)
-- ARQUITECTURA DE TRES ESQUEMAS: SEGURIDAD, COMERCIAL Y OPERACIONES
-- GRUPO 6 - BASES DE DATOS 1
-- INTEGRANTES: Diego Gómez, Celeste Carrasco, Andy Rueda, Alejandro Zeledón
-- ==========================================================================================

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'ClientMasterBD')
BEGIN
    ALTER DATABASE ClientMasterBD SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ClientMasterBD;
END
GO

CREATE DATABASE ClientMasterBD;
GO

USE ClientMasterBD;
GO

-- ==========================================================================================
-- Paso 1: Definición de esquemas/módulos del sistema
-- ==========================================================================================

CREATE SCHEMA Seguridad;   -- Módulo 1: Control de Acceso y Personal Interno
GO
CREATE SCHEMA Comercial;   -- Módulo 2: Información Maestra y Datos de Contacto de Clientes
GO
CREATE SCHEMA Operaciones; -- Módulo 3: Gestión de Interacciones, Oportunidades, Soporte y Tareas
GO

-- ==========================================================================================
-- Paso 2: Creación de tablas para el módulo de Seguridad
-- ==========================================================================================

-- Entidad 1: Rol
CREATE TABLE Seguridad.Rol (
    Id_Rol INT IDENTITY(1,1),
    Nombre_Rol VARCHAR(50) NOT NULL DEFAULT 'Usuario',
    Permisos_Rol NVARCHAR(150) NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Rol PRIMARY KEY (Id_Rol),
    CONSTRAINT UQ_Nombre_Rol UNIQUE (Nombre_Rol)
);
GO

-- Entidad 2: Usuario
CREATE TABLE Seguridad.Usuario (
    Id_Usuario INT IDENTITY(1,1),
    Nombre_Usuario NVARCHAR(100) NOT NULL,
    Correo_Usuario VARCHAR(100) NOT NULL,
    Contrasena_Usuario VARBINARY(64) NOT NULL, 
    Id_Rol INT NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Usuario PRIMARY KEY (Id_Usuario),
    CONSTRAINT UQ_Correo_Usuario UNIQUE (Correo_Usuario),
    CONSTRAINT CHK_Correo_Usuario CHECK (Correo_Usuario LIKE '%@%.%'),
    CONSTRAINT FK_Usuario_Rol FOREIGN KEY (Id_Rol) REFERENCES Seguridad.Rol(Id_Rol)
);
GO

-- ==========================================================================================
-- Paso 3: Creación de tablas para el módulo Comercial
-- ==========================================================================================

-- Entidad 3: Cliente
CREATE TABLE Comercial.Cliente (
    Identificacion_Cliente VARCHAR(20) NOT NULL,
    Nombre_Cliente NVARCHAR(100) NOT NULL,
    Tipo_Cliente VARCHAR(30) NOT NULL DEFAULT 'Pyme',
    Direccion_Cliente NVARCHAR(150) NULL,
    Estado_Cliente VARCHAR(15) NOT NULL DEFAULT 'Activo',
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Cliente PRIMARY KEY (Identificacion_Cliente),
    CONSTRAINT CHK_Estado_Cliente CHECK (Estado_Cliente IN ('Activo', 'Inactivo'))
);
GO

-- Entidad 4: Contacto_Cliente
CREATE TABLE Comercial.Contacto_Cliente (
    Id_Contacto INT IDENTITY(1,1),
    Identificacion_Cliente VARCHAR(20) NOT NULL,
    Nombre_Contacto NVARCHAR(100) NOT NULL,
    Telefono_Contacto VARCHAR(20) NOT NULL,
    Correo_Contacto VARCHAR(100) NULL,
    Cargo_Contacto NVARCHAR(50) NULL,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Contacto_Cliente PRIMARY KEY (Id_Contacto),
    CONSTRAINT UQ_Correo_Contacto UNIQUE (Correo_Contacto),
    CONSTRAINT CHK_Correo_Contacto CHECK (Correo_Contacto LIKE '%@%.%'),
    CONSTRAINT FK_Contacto_Cliente_Cliente FOREIGN KEY (Identificacion_Cliente) 
        REFERENCES Comercial.Cliente(Identificacion_Cliente) ON DELETE CASCADE
);
GO

-- Entidad 5: Telefono_Cliente
CREATE TABLE Comercial.Telefono_Cliente (
    Id_Telefono INT IDENTITY(1,1),
    Identificacion_Cliente VARCHAR(20) NOT NULL,
    Numero_Telefono VARCHAR(20) NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Telefono_Cliente PRIMARY KEY (Id_Telefono),
    CONSTRAINT FK_Telefono_Cliente_Cliente FOREIGN KEY (Identificacion_Cliente) 
        REFERENCES Comercial.Cliente(Identificacion_Cliente) ON DELETE CASCADE
);
GO

-- Entidad 6: Correo_Cliente
CREATE TABLE Comercial.Correo_Cliente (
    Id_Correo INT IDENTITY(1,1),
    Identificacion_Cliente VARCHAR(20) NOT NULL,
    Correo_Electronico VARCHAR(100) NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Correo_Cliente PRIMARY KEY (Id_Correo),
    CONSTRAINT UQ_Correo_Electronico UNIQUE (Correo_Electronico),
    CONSTRAINT CHK_Correo_Cliente CHECK (Correo_Electronico LIKE '%@%.%'),
    CONSTRAINT FK_Correo_Cliente_Cliente FOREIGN KEY (Identificacion_Cliente) 
        REFERENCES Comercial.Cliente(Identificacion_Cliente) ON DELETE CASCADE
);
GO

-- ==========================================================================================
-- Paso 4: Creación de tablas para el módulo de Operaciones 
-- ==========================================================================================

-- Entidad 7: Interaccion
CREATE TABLE Operaciones.Interaccion (
    Id_Interaccion INT IDENTITY(1,1),
    Identificacion_Cliente VARCHAR(20) NOT NULL,
    Id_Usuario INT NOT NULL,                     
    Fecha_Interaccion DATE NOT NULL DEFAULT GETDATE(),
    Descripcion_Interaccion NVARCHAR(MAX) NOT NULL,
    Tipo_Interaccion VARCHAR(30) NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Interaccion PRIMARY KEY (Id_Interaccion),
    CONSTRAINT CHK_Fecha_Interaccion CHECK (Fecha_Interaccion <= CAST(GETDATE() AS DATE)),
    CONSTRAINT FK_Interaccion_Cliente FOREIGN KEY (Identificacion_Cliente) REFERENCES Comercial.Cliente(Identificacion_Cliente),
    CONSTRAINT FK_Interaccion_Usuario FOREIGN KEY (Id_Usuario) REFERENCES Seguridad.Usuario(Id_Usuario)
);
GO

-- Entidad 8: Oportunidad_Venta
CREATE TABLE Operaciones.Oportunidad_Venta (
    Id_Oportunidad INT IDENTITY(1,1),
    Identificacion_Cliente VARCHAR(20) NOT NULL,
    Monto_Oportunidad DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Etapa_Oportunidad VARCHAR(30) NOT NULL DEFAULT 'Prospeccion',
    Resultado_Oportunidad VARCHAR(30) NOT NULL DEFAULT 'En progreso',
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Oportunidad_Venta PRIMARY KEY (Id_Oportunidad),
    CONSTRAINT CHK_Monto_Oportunidad CHECK (Monto_Oportunidad >= 0),
    CONSTRAINT FK_Oportunidad_Cliente FOREIGN KEY (Identificacion_Cliente) REFERENCES Comercial.Cliente(Identificacion_Cliente)
);
GO

-- Entidad 9: Ticket_Soporte
CREATE TABLE Operaciones.Ticket_Soporte (
    Id_Ticket INT IDENTITY(1,1),
    Identificacion_Cliente VARCHAR(20) NOT NULL,
    Ticket_Problema NVARCHAR(MAX) NOT NULL,
    Prioridad_Ticket VARCHAR(15) NOT NULL DEFAULT 'Media',
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Ticket_Soporte PRIMARY KEY (Id_Ticket),
    CONSTRAINT CHK_Prioridad_Ticket CHECK (Prioridad_Ticket IN ('Alta', 'Media', 'Baja')),
    CONSTRAINT FK_Ticket_Cliente FOREIGN KEY (Identificacion_Cliente) REFERENCES Comercial.Cliente(Identificacion_Cliente)
);
GO

-- Entidad 10: Tarea_Seguimiento (CORREGIDA)
CREATE TABLE Operaciones.Tarea_Seguimiento (
    Id_Tarea INT IDENTITY(1,1),
    Id_Interaccion INT NOT NULL,                 
    Tarea_Seguimiento NVARCHAR(150) NOT NULL,
    Fecha_Limite_Tarea DATE NOT NULL DEFAULT GETDATE(),
    Estado_Tarea VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,
    CONSTRAINT PK_Tarea_Seguimiento PRIMARY KEY (Id_Tarea),
    CONSTRAINT CHK_Fecha_Limite_Tarea CHECK (Fecha_Limite_Tarea >= CAST(GETDATE() AS DATE)),
    CONSTRAINT FK_Tarea_Interaccion FOREIGN KEY (Id_Interaccion) REFERENCES Operaciones.Interaccion(Id_Interaccion) ON DELETE CASCADE
);
GO

-- ==========================================================================================
-- Paso 5: Inserción de datos de prueba para cada tabla
-- ==========================================================================================

-- Inserciones en Seguridad
INSERT INTO Seguridad.Rol (Nombre_Rol, Permisos_Rol) VALUES
('Administrador', N'Control total del sistema'),
('Vendedor', N'Gestión de clientes y ventas'),
('Soporte', N'Gestión de tickets y seguimiento'),
('Gerente', N'Gestión y supervisión');

INSERT INTO Seguridad.Usuario (Nombre_Usuario, Correo_Usuario, Contrasena_Usuario, Id_Rol) VALUES
(N'María Celeste Carrasco Obando', 'maria@crm.com', HASHBYTES('SHA2_256', '123456'), 1),
(N'Diego Alexander Gómez Solís', 'diego@crm.com', HASHBYTES('SHA2_256', '123456'), 2),
(N'Andy Josué Rueda Sánchez', 'andy@crm.com', HASHBYTES('SHA2_256', '123456'), 1),
(N'Alejandro Enrique Zeledón Del Cid', 'alejandro@crm.com', HASHBYTES('SHA2_256', '123456'), 3);

-- Inserciones en Comercial
INSERT INTO Comercial.Cliente (Identificacion_Cliente, Nombre_Cliente, Tipo_Cliente, Direccion_Cliente, Estado_Cliente) VALUES
('001-010101-0001A', N'Tech Solutions', 'Corporativo', N'Managua', 'Activo'),
('001-020202-0002B', N'Innovatech', 'Pyme', N'León', 'Activo'),
('001-030303-0003C', N'Digital Services', 'Corporativo', N'Masaya', 'Activo'),
('001-040404-0004D', N'Comercial Alpha', 'Pyme', N'Granada', 'Inactivo');

INSERT INTO Comercial.Contacto_Cliente (Identificacion_Cliente, Nombre_Contacto, Telefono_Contacto, Correo_Contacto, Cargo_Contacto) VALUES
('001-010101-0001A', N'María Carrasco', '88887777', 'maria@tech.com', N'Gerente'),
('001-020202-0002B', N'Diego Gómez', '88886666', 'diego@innovatech.com', N'Supervisor'),
('001-030303-0003C', N'Andy Rueda', '88885555', 'andy@digital.com', N'Director Comercial'),
('001-040404-0004D', N'Alejandro Zeledón', '88884444', 'alejandro@alpha.com', N'Administrador');

INSERT INTO Comercial.Telefono_Cliente (Identificacion_Cliente, Numero_Telefono) VALUES
('001-010101-0001A', '22770001'),
('001-020202-0002B', '22770002'),
('001-030303-0003C', '22770003'),
('001-040404-0004D', '22770004');

INSERT INTO Comercial.Correo_Cliente (Identificacion_Cliente, Correo_Electronico) VALUES
('001-010101-0001A', 'contacto@techsolutions.com'),
('001-020202-0002B', 'ventas@innovatech.com'),
('001-030303-0003C', 'info@digitalservices.com'),
('001-040404-0004D', 'admin@comercialalpha.com');

-- Inserciones en Operaciones
INSERT INTO Operaciones.Interaccion (Identificacion_Cliente, Id_Usuario, Fecha_Interaccion, Descripcion_Interaccion, Tipo_Interaccion) VALUES
('001-010101-0001A', 1, CAST(GETDATE() AS DATE), N'Llamada de seguimiento comercial', 'Llamada'),
('001-020202-0002B', 2, CAST(GETDATE() AS DATE), N'Reunión para propuesta de venta', 'Reunion'),
('001-030303-0003C', 3, CAST(GETDATE() AS DATE), N'Correo enviado con cotización', 'Correo'),
('001-040404-0004D', 4, CAST(GETDATE() AS DATE), N'Soporte técnico solicitado', 'Soporte');

INSERT INTO Operaciones.Oportunidad_Venta (Identificacion_Cliente, Monto_Oportunidad, Etapa_Oportunidad, Resultado_Oportunidad) VALUES
('001-010101-0001A', 5000.00, 'Propuesta', 'En progreso'),
('001-020202-0002B', 12000.00, 'Negociacion', 'En progreso'),
('001-030303-0003C', 8500.00, 'Cierre', 'Ganada'),
('001-040404-0004D', 3000.00, 'Prospeccion', 'En progreso');

INSERT INTO Operaciones.Ticket_Soporte (Identificacion_Cliente, Ticket_Problema, Prioridad_Ticket) VALUES
('001-010101-0001A', N'Error en acceso al sistema', 'Alta'),
('001-020202-0002B', N'Problema de sincronización', 'Media'),
('001-030303-0003C', N'Fallo en reportes del sistema', 'Alta'),
('001-040404-0004D', N'Consulta sobre configuración', 'Baja');

INSERT INTO Operaciones.Tarea_Seguimiento (Id_Interaccion, Tarea_Seguimiento, Fecha_Limite_Tarea, Estado_Tarea) VALUES
(1, N'Enviar propuesta comercial', CAST(GETDATE() AS DATE), 'Pendiente'),
(2, N'Dar seguimiento al cliente', DATEADD(day, 2, CAST(GETDATE() AS DATE)), 'En proceso'),
(3, N'Confirmar recepción de cotización', DATEADD(day, 1, CAST(GETDATE() AS DATE)), 'Pendiente'),
(4, N'Resolver problema técnico', CAST(GETDATE() AS DATE), 'Completada');
GO

-- ==========================================================================================
-- Paso 6: EVIDENCIA DE FUNCIONAMIENTO DEL CRUD (DEMOSTRACIÓN PASO A PASO)
-- ==========================================================================================

-- ------------------------------------------------------------------------------------------
-- 1. OPERACIÓN: CREAR (Registro de nueva información)
-- ------------------------------------------------------------------------------------------
INSERT INTO Comercial.Cliente (Identificacion_Cliente, Nombre_Cliente, Tipo_Cliente, Direccion_Cliente, Estado_Cliente)
VALUES ('002-555555-0005X', N'Sistemas Globales S.A.', 'Corporativo', N'Estelí', 'Activo');

INSERT INTO Comercial.Telefono_Cliente (Identificacion_Cliente, Numero_Telefono) 
VALUES ('002-555555-0005X', '2713-9999');

INSERT INTO Comercial.Correo_Cliente (Identificacion_Cliente, Correo_Electronico)
VALUES ('002-555555-0005X', 'soporte@sistemasglobales.com');
GO

-- ------------------------------------------------------------------------------------------
-- 2. OPERACIÓN: CONSULTAR (Visualización de datos almacenados)
-- ------------------------------------------------------------------------------------------
SELECT 
    CLI.Identificacion_Cliente AS [ID Cliente],
    CLI.Nombre_Cliente AS [Nombre Empresa],
    CLI.Tipo_Cliente AS [Tipo],
    CLI.Direccion_Cliente AS [Dirección],
    TEL.Numero_Telefono AS [Teléfono Principal],
    COR.Correo_Electronico AS [Correo Corporativo],
    CLI.Estado_Cliente AS [Estado Actual]
FROM Comercial.Cliente CLI
INNER JOIN Comercial.Telefono_Cliente TEL ON CLI.Identificacion_Cliente = TEL.Identificacion_Cliente
INNER JOIN Comercial.Correo_Cliente COR ON CLI.Identificacion_Cliente = COR.Identificacion_Cliente
WHERE CLI.Identificacion_Cliente = '002-555555-0005X';
GO

-- ------------------------------------------------------------------------------------------
-- 3. OPERACIÓN: ACTUALIZAR (Modificación de registros existentes)
-- ------------------------------------------------------------------------------------------
UPDATE Comercial.Cliente 
SET Direccion_Cliente = N'Estelí, del Parque Central 2 cuadras al Norte', 
    Estado_Cliente = 'Inactivo',
    updated_at = GETDATE()
WHERE Identificacion_Cliente = '002-555555-0005X';

SELECT 
    Identificacion_Cliente AS [ID Cliente],
    Nombre_Cliente AS [Cliente],
    Direccion_Cliente AS [Nueva Dirección],
    Estado_Cliente AS [Nuevo Estado],
    updated_at AS [Fecha Modificación]
FROM Comercial.Cliente 
WHERE Identificacion_Cliente = '002-555555-0005X';
GO

-- ------------------------------------------------------------------------------------------
-- 4. OPERACIÓN: ELIMINAR (Gestión de eliminación de información)
-- ------------------------------------------------------------------------------------------
DELETE FROM Comercial.Cliente 
WHERE Identificacion_Cliente = '002-555555-0005X';

SELECT 
    COUNT(*) AS [Registros en Cliente],
    (SELECT COUNT(*) FROM Comercial.Telefono_Cliente WHERE Identificacion_Cliente = '002-555555-0005X') AS [Registros en Teléfonos],
    (SELECT COUNT(*) FROM Comercial.Correo_Cliente WHERE Identificacion_Cliente = '002-555555-0005X') AS [Registros en Correos]
FROM Comercial.Cliente 
WHERE Identificacion_Cliente = '002-555555-0005X';
GO