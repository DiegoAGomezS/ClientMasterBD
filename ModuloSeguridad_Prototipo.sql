-- Prototipo Modulo seguridad

USE ClientMasterBD;
GO

-- 1. LIMPIEZA DE OBJETOS PREVIOS
IF OBJECT_ID('Seguridad.Usuario', 'U') IS NOT NULL DROP TABLE Seguridad.Usuario;
IF OBJECT_ID('Seguridad.Rol', 'U') IS NOT NULL DROP TABLE Seguridad.Rol;
IF EXISTS (SELECT * FROM sys.schemas WHERE name = 'Seguridad') DROP SCHEMA Seguridad;
GO

-- 2. CREACIÓN DEL ESQUEMA DEDICADO
CREATE SCHEMA Seguridad;
GO

-- 3. ENTIDAD: Rol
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

-- 4. ENTIDAD: Usuario
CREATE TABLE Seguridad.Usuario (
    Id_Usuario INT IDENTITY(1,1),
    Nombre_Usuario NVARCHAR(100) NOT NULL,
    Correo_Usuario VARCHAR(100) NOT NULL,
    Contrasena_Usuario VARBINARY(64) NOT NULL, -- Cifrado HASHBYTES SHA2_256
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