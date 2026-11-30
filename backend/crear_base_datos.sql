USE master;
GO

IF DB_ID(N'EmiliaRescataWeb') IS NULL
    CREATE DATABASE EmiliaRescataWeb;
GO

USE EmiliaRescataWeb;
GO

IF DB_NAME() <> N'EmiliaRescataWeb'
    THROW 50001, 'No se pudo seleccionar la base EmiliaRescataWeb.', 1;

SET XACT_ABORT ON;
BEGIN TRANSACTION;

/* ------------------------------------------------------------------
   Tablas base
   ------------------------------------------------------------------ */

IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
CREATE TABLE dbo.Usuarios (
    id int IDENTITY PRIMARY KEY,
    nombre nvarchar(max) NOT NULL,
    correo nvarchar(320) NOT NULL,
    correoNormalizado nvarchar(320) COLLATE Latin1_General_100_BIN2 NOT NULL UNIQUE,
    claveHash varchar(255) NOT NULL,
    rol nvarchar(30) NOT NULL
);

IF OBJECT_ID(N'dbo.Sesiones', N'U') IS NULL
CREATE TABLE dbo.Sesiones (
    id char(64) PRIMARY KEY,
    usuarioId int NOT NULL REFERENCES dbo.Usuarios(id) ON DELETE CASCADE,
    vence datetime2 NOT NULL
);

IF OBJECT_ID(N'dbo.Mascotas', N'U') IS NULL
CREATE TABLE dbo.Mascotas (
    id int IDENTITY PRIMARY KEY,
    publicadoPorId int NULL,
    nombre nvarchar(max) NOT NULL,
    raza nvarchar(max) NOT NULL,
    especie nvarchar(50) NOT NULL DEFAULT N'Perro',
    edad bigint NOT NULL CHECK (edad >= 0),
    sexo varchar(6) NOT NULL,
    tamano varchar(7) NOT NULL,
    historia nvarchar(max) NOT NULL,
    vacunado bit NOT NULL,
    desparasitado bit NOT NULL,
    esterilizado bit NOT NULL,
    amigable bit NOT NULL,
    jugueton bit NOT NULL,
    timido bit NOT NULL,
    carinoso bit NOT NULL,
    protector bit NOT NULL,
    obediente bit NOT NULL,
    tranquilo bit NOT NULL,
    inteligente bit NOT NULL
);

IF OBJECT_ID(N'dbo.FotosMascota', N'U') IS NULL
CREATE TABLE dbo.FotosMascota (
    mascotaId int NOT NULL REFERENCES dbo.Mascotas(id) ON DELETE CASCADE,
    posicion tinyint NOT NULL CHECK (posicion BETWEEN 0 AND 3),
    tipo varchar(16) NOT NULL,
    contenido varbinary(max) NOT NULL,
    PRIMARY KEY (mascotaId, posicion)
);

IF OBJECT_ID(N'dbo.Productos', N'U') IS NULL
CREATE TABLE dbo.Productos (
    id varchar(16) PRIMARY KEY,
    orden tinyint NOT NULL,
    nombre nvarchar(100) NOT NULL,
    cantidadInicial int NOT NULL,
    unidad nvarchar(20) NOT NULL,
    plural nvarchar(20) NOT NULL,
    kgPorUnidad float NULL,
    minimo int NOT NULL,
    detalle nvarchar(200) NOT NULL,
    consumos bigint NOT NULL DEFAULT 0
);

IF OBJECT_ID(N'dbo.Ingresos', N'U') IS NULL
CREATE TABLE dbo.Ingresos (
    ingreso_id int IDENTITY PRIMARY KEY,
    productoId varchar(16) NOT NULL REFERENCES dbo.Productos(id),
    usuarioId int NULL,
    cantidad float NOT NULL CHECK (cantidad > 0),
    unidad varchar(6) NOT NULL CHECK (unidad IN ('envase', 'kg'))
);

IF OBJECT_ID(N'dbo.Contactos', N'U') IS NULL
CREATE TABLE dbo.Contactos (
    id int IDENTITY PRIMARY KEY,
    usuarioId int NULL,
    nombre nvarchar(max) NOT NULL,
    ciudad nvarchar(max) NOT NULL,
    correo nvarchar(320) NOT NULL,
    telefono nvarchar(max) NOT NULL,
    mensaje nvarchar(max) NOT NULL
);

IF OBJECT_ID(N'dbo.Solicitudes', N'U') IS NULL
CREATE TABLE dbo.Solicitudes (
    id int IDENTITY PRIMARY KEY,
    mascotaId int NULL,
    usuarioId int NULL,
    nombre nvarchar(max) NOT NULL,
    celular nvarchar(18) NOT NULL,
    distrito nvarchar(max) NOT NULL,
    tipoVivienda nvarchar(max) NOT NULL,
    propiedadVivienda nvarchar(max) NOT NULL,
    hayNinos nvarchar(max) NOT NULL,
    otrasMascotas nvarchar(max) NOT NULL,
    motivo nvarchar(max) NOT NULL,
    tiempoDisponible nvarchar(max) NOT NULL,
    compromiso nvarchar(3) NOT NULL CONSTRAINT CK_Solicitudes_compromiso
        CHECK (compromiso = N'Sí')
);

IF OBJECT_ID(N'dbo.Donaciones', N'U') IS NULL
CREATE TABLE dbo.Donaciones (
    id int IDENTITY PRIMARY KEY,
    usuarioId int NULL,
    monto float NOT NULL CHECK (monto > 0),
    metodoPago nvarchar(max) NOT NULL,
    nombre nvarchar(max) NOT NULL,
    apellidos nvarchar(max) NOT NULL,
    correo nvarchar(max) NOT NULL,
    telefono nvarchar(max) NOT NULL,
    direccion nvarchar(max) NOT NULL,
    ciudad nvarchar(max) NOT NULL,
    provincia nvarchar(max) NOT NULL,
    codigoPostal nvarchar(max) NOT NULL,
    fecha datetime2 NOT NULL,
    estado nvarchar(10) NOT NULL CHECK (estado IN (N'Pendiente', N'Confirmada', N'Rechazada'))
);

/* ------------------------------------------------------------------
   Migración para bases creadas con la versión anterior del script.
   Agrega las columnas nuevas sin borrar información.
   ------------------------------------------------------------------ */

IF COL_LENGTH(N'dbo.Mascotas', N'publicadoPorId') IS NULL
    ALTER TABLE dbo.Mascotas ADD publicadoPorId int NULL;

IF COL_LENGTH(N'dbo.Solicitudes', N'mascotaId') IS NULL
    ALTER TABLE dbo.Solicitudes ADD mascotaId int NULL;

IF COL_LENGTH(N'dbo.Solicitudes', N'usuarioId') IS NULL
    ALTER TABLE dbo.Solicitudes ADD usuarioId int NULL;

IF COL_LENGTH(N'dbo.Donaciones', N'usuarioId') IS NULL
    ALTER TABLE dbo.Donaciones ADD usuarioId int NULL;

IF COL_LENGTH(N'dbo.Contactos', N'usuarioId') IS NULL
    ALTER TABLE dbo.Contactos ADD usuarioId int NULL;

IF COL_LENGTH(N'dbo.Ingresos', N'usuarioId') IS NULL
    ALTER TABLE dbo.Ingresos ADD usuarioId int NULL;

/* ------------------------------------------------------------------
   Migración: compromiso pasa de bit (1/0) a texto (N'Sí').
   Conserva las solicitudes existentes.
   ------------------------------------------------------------------ */

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = N'dbo'
      AND TABLE_NAME = N'Solicitudes'
      AND COLUMN_NAME = N'compromiso'
      AND DATA_TYPE = N'bit'
)
BEGIN
    DECLARE @restriccionCompromiso sysname;
    DECLARE @sqlCompromiso nvarchar(max);

    SELECT @restriccionCompromiso = cc.name
    FROM sys.check_constraints AS cc
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.Solicitudes')
      AND cc.definition LIKE N'%compromiso%';

    IF @restriccionCompromiso IS NOT NULL
    BEGIN
        SET @sqlCompromiso = N'ALTER TABLE dbo.Solicitudes DROP CONSTRAINT '
            + QUOTENAME(@restriccionCompromiso);
        EXEC sp_executesql @sqlCompromiso;
    END;

    ALTER TABLE dbo.Solicitudes ADD compromisoTexto nvarchar(3) NULL;

    EXEC sp_executesql N'UPDATE dbo.Solicitudes
        SET compromisoTexto = CASE WHEN compromiso = 1 THEN N''Sí'' ELSE N''No'' END;';

    EXEC sp_executesql N'ALTER TABLE dbo.Solicitudes DROP COLUMN compromiso;';

    EXEC sp_executesql N'EXEC sp_rename N''dbo.Solicitudes.compromisoTexto'', N''compromiso'', N''COLUMN'';';

    EXEC sp_executesql N'ALTER TABLE dbo.Solicitudes ALTER COLUMN compromiso nvarchar(3) NOT NULL;';

    EXEC sp_executesql N'ALTER TABLE dbo.Solicitudes ADD CONSTRAINT CK_Solicitudes_compromiso
        CHECK (compromiso = N''Sí'');';
END;

/* ------------------------------------------------------------------
   Relaciones con sentido de negocio
   - Usuario publica mascotas.
   - Usuario registra ingresos de inventario.
   - Una solicitud es para una mascota y puede pertenecer a un usuario.
   - Una donación o un contacto puede pertenecer a un usuario registrado.
   - Al eliminar un usuario se conserva el historial y solo se quita la referencia.
   ------------------------------------------------------------------ */

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Mascotas_PublicadoPor')
    ALTER TABLE dbo.Mascotas WITH CHECK
    ADD CONSTRAINT FK_Mascotas_PublicadoPor
        FOREIGN KEY (publicadoPorId) REFERENCES dbo.Usuarios(id) ON DELETE SET NULL;

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Ingresos_Usuario')
    ALTER TABLE dbo.Ingresos WITH CHECK
    ADD CONSTRAINT FK_Ingresos_Usuario
        FOREIGN KEY (usuarioId) REFERENCES dbo.Usuarios(id) ON DELETE SET NULL;

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Solicitudes_Mascota')
    ALTER TABLE dbo.Solicitudes WITH CHECK
    ADD CONSTRAINT FK_Solicitudes_Mascota
        FOREIGN KEY (mascotaId) REFERENCES dbo.Mascotas(id) ON DELETE SET NULL;

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Solicitudes_Usuario')
    ALTER TABLE dbo.Solicitudes WITH CHECK
    ADD CONSTRAINT FK_Solicitudes_Usuario
        FOREIGN KEY (usuarioId) REFERENCES dbo.Usuarios(id) ON DELETE SET NULL;

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Donaciones_Usuario')
    ALTER TABLE dbo.Donaciones WITH CHECK
    ADD CONSTRAINT FK_Donaciones_Usuario
        FOREIGN KEY (usuarioId) REFERENCES dbo.Usuarios(id) ON DELETE SET NULL;

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Contactos_Usuario')
    ALTER TABLE dbo.Contactos WITH CHECK
    ADD CONSTRAINT FK_Contactos_Usuario
        FOREIGN KEY (usuarioId) REFERENCES dbo.Usuarios(id) ON DELETE SET NULL;

/* ------------------------------------------------------------------
   Índices para las claves foráneas
   ------------------------------------------------------------------ */

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Sesiones_usuarioId' AND object_id = OBJECT_ID(N'dbo.Sesiones'))
    CREATE INDEX IX_Sesiones_usuarioId ON dbo.Sesiones(usuarioId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Mascotas_publicadoPorId' AND object_id = OBJECT_ID(N'dbo.Mascotas'))
    CREATE INDEX IX_Mascotas_publicadoPorId ON dbo.Mascotas(publicadoPorId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Ingresos_productoId' AND object_id = OBJECT_ID(N'dbo.Ingresos'))
    CREATE INDEX IX_Ingresos_productoId ON dbo.Ingresos(productoId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Ingresos_usuarioId' AND object_id = OBJECT_ID(N'dbo.Ingresos'))
    CREATE INDEX IX_Ingresos_usuarioId ON dbo.Ingresos(usuarioId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Solicitudes_mascotaId' AND object_id = OBJECT_ID(N'dbo.Solicitudes'))
    CREATE INDEX IX_Solicitudes_mascotaId ON dbo.Solicitudes(mascotaId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Solicitudes_usuarioId' AND object_id = OBJECT_ID(N'dbo.Solicitudes'))
    CREATE INDEX IX_Solicitudes_usuarioId ON dbo.Solicitudes(usuarioId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Donaciones_usuarioId' AND object_id = OBJECT_ID(N'dbo.Donaciones'))
    CREATE INDEX IX_Donaciones_usuarioId ON dbo.Donaciones(usuarioId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Contactos_usuarioId' AND object_id = OBJECT_ID(N'dbo.Contactos'))
    CREATE INDEX IX_Contactos_usuarioId ON dbo.Contactos(usuarioId);

/* ------------------------------------------------------------------
   Datos iniciales del inventario
   ------------------------------------------------------------------ */

INSERT INTO dbo.Productos
    (id, orden, nombre, cantidadInicial, unidad, plural, kgPorUnidad, minimo, detalle)
SELECT datos.*
FROM (VALUES
    ('adultos', 1, N'Comida Perros Adultos', 12, N'saco', N'sacos', 20, 3, N'Alimento para perros adultos'),
    ('cachorros', 2, N'Comida Cachorros (Puppy)', 3, N'saco', N'sacos', 20, 3, N'Alimento para cachorros'),
    ('especial', 3, N'Comida Especial / Hipoalergénica', 5, N'saco', N'sacos', 24, 2, N'Para perritos con dieta delicada'),
    ('latas', 4, N'Latas de Comida Húmeda / Paté', 48, N'lata', N'latas', NULL, 10, N'Para premios y medicamentos'),
    ('desinfectante', 5, N'Desinfectante de Caniles', 2, N'bidón', N'bidones', NULL, 2, N'Para el lavado de patios')
) AS datos (id, orden, nombre, cantidadInicial, unidad, plural, kgPorUnidad, minimo, detalle)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Productos WHERE id = datos.id);

COMMIT;
