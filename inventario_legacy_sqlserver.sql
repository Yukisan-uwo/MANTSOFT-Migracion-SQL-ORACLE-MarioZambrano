USE master;
GO
CREATE DATABASE inventario_legacy COLLATE Modern_Spanish_CI_AI;
GO
USE inventario_legacy;
GO

CREATE TABLE categorias(
    id_categoria INT IDENTITY(1,1) PRIMARY KEY,
    nombre       NVARCHAR(100) NOT NULL UNIQUE,
    descripcion  NVARCHAR(MAX)
);
GO

CREATE TABLE proveedores(
    id_proveedor INT IDENTITY(1,1) PRIMARY KEY,
    nombre       NVARCHAR(150) NOT NULL,
    telefono     VARCHAR(20),
    correo       VARCHAR(100)
);
GO

CREATE TABLE clientes(
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    nombre     NVARCHAR(150) NOT NULL,
    cedula     VARCHAR(10),
    correo     VARCHAR(100),
    activo     BIT NOT NULL DEFAULT 1
);
GO

CREATE UNIQUE INDEX uq_clientes_cedula ON clientes(cedula) WHERE cedula IS NOT NULL;
GO

CREATE TABLE productos(
    id_producto    INT IDENTITY(1,1) PRIMARY KEY,
    id_categoria   INT NOT NULL,
    id_proveedor   INT NOT NULL,
    nombre         NVARCHAR(150) NOT NULL,
    precio         DECIMAL(10,2) NOT NULL CHECK(precio>=0),
    stock          INT NOT NULL DEFAULT 0 CHECK(stock>=0),
    estado         VARCHAR(10) NOT NULL DEFAULT 'ACTIVO' CHECK(estado IN ('ACTIVO','INACTIVO')),
    fecha_registro DATETIME2(0) DEFAULT SYSDATETIME(),
    CONSTRAINT fk_productos_categorias  FOREIGN KEY(id_categoria) REFERENCES categorias(id_categoria),
    CONSTRAINT fk_productos_proveedores FOREIGN KEY(id_proveedor) REFERENCES proveedores(id_proveedor)
);
GO

CREATE INDEX idx_producto_nombre ON productos(nombre);
GO

CREATE TABLE ventas(
    id_venta   INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha      DATETIME2(0) DEFAULT SYSDATETIME(),
    total      DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_ventas_clientes FOREIGN KEY(id_cliente) REFERENCES clientes(id_cliente)
);
GO

CREATE INDEX idx_venta_fecha ON ventas(fecha);
GO

CREATE TABLE detalle_venta(
    id_detalle      INT IDENTITY(1,1) PRIMARY KEY,
    id_venta        INT NOT NULL,
    id_producto     INT NOT NULL,
    cantidad        INT NOT NULL CHECK(cantidad>0),
    precio_unitario DECIMAL(10,2) NOT NULL CHECK(precio_unitario>=0),
    subtotal        AS CAST(cantidad*precio_unitario AS DECIMAL(12,2)) PERSISTED,
    CONSTRAINT fk_detalle_ventas    FOREIGN KEY(id_venta)    REFERENCES ventas(id_venta),
    CONSTRAINT fk_detalle_productos FOREIGN KEY(id_producto) REFERENCES productos(id_producto)
);
GO

INSERT INTO categorias(nombre,descripcion) VALUES
(N'Computación',N'Equipos'),
(N'Periféricos',N'Accesorios'),
(N'Redes',N'Conectividad'),
(N'Almacenamiento',N'Discos'),
(N'Oficina',N'Suministros');

INSERT INTO proveedores(nombre,telefono,correo) VALUES
(N'Proveedor Andino','0990000001','p1@example.com'),
(N'Tecnología Costa','0990000002','p2@example.com'),
(N'Red Digital','0990000003','p3@example.com'),
(N'Discos Ecuador','0990000004','p4@example.com'),
(N'Oficina Central','0990000005',NULL);

INSERT INTO clientes(nombre,cedula,correo,activo) VALUES
(N'Cliente 01','0000000001','cliente1@example.com',1),
(N'Cliente 02','0000000002','cliente2@example.com',1),
(N'Cliente 03','0000000003','cliente3@example.com',1),
(N'Cliente 04','0000000004','cliente4@example.com',1),
(N'Cliente 05','0000000005','cliente5@example.com',1),
(N'Cliente 06','0000000006','cliente6@example.com',1),
(N'Cliente 07','0000000007','cliente7@example.com',1),
(N'Cliente 08','0000000008','cliente8@example.com',1),
(N'Cliente 09','0000000009','cliente9@example.com',1),
(N'Cliente 10','0000000010','cliente10@example.com',0);

INSERT INTO productos(id_categoria,id_proveedor,nombre,precio,stock,estado) VALUES
(1,1,N'Laptop',650,30,'ACTIVO'),
(1,1,N'Monitor',150,31,'ACTIVO'),
(1,1,N'Mini PC',350,32,'ACTIVO'),
(1,1,N'Tablet',220,33,'ACTIVO'),
(2,2,N'Teclado',25,34,'ACTIVO'),
(2,2,N'Ratón',15,35,'ACTIVO'),
(2,2,N'Cámara web',40,36,'ACTIVO'),
(2,2,N'Audífonos',35,37,'ACTIVO'),
(3,3,N'Router',60,38,'ACTIVO'),
(3,3,N'Switch',45,39,'ACTIVO'),
(3,3,N'Cable de red',5,40,'ACTIVO'),
(3,3,N'Adaptador WiFi',20,41,'ACTIVO'),
(4,4,N'SSD 500 GB',55,42,'ACTIVO'),
(4,4,N'SSD 1 TB',90,43,'ACTIVO'),
(4,4,N'Disco externo',75,44,'ACTIVO'),
(4,4,N'Memoria USB',12,45,'ACTIVO'),
(5,5,N'Papel A4',6,46,'ACTIVO'),
(5,5,N'Grapadora',8,47,'ACTIVO'),
(5,5,N'Calculadora',18,48,'ACTIVO'),
(5,5,N'Carpeta',3,49,'INACTIVO');

INSERT INTO ventas(id_cliente,fecha) VALUES
(1,'2026-12-01T10:00:00'),
(2,'2026-12-02T10:00:00'),
(3,'2026-12-03T10:00:00'),
(4,'2026-12-04T10:00:00'),
(5,'2026-12-05T10:00:00'),
(6,'2026-12-06T10:00:00'),
(7,'2026-12-07T10:00:00'),
(8,'2026-12-08T10:00:00'),
(9,'2026-12-09T10:00:00'),
(10,'2026-12-10T10:00:00');

INSERT INTO detalle_venta(id_venta,id_producto,cantidad,precio_unitario) VALUES
(1,1,1,650),
(2,2,2,150),
(3,3,3,350),
(4,4,1,220),
(5,5,2,25),
(6,6,3,15),
(7,7,1,40),
(8,8,2,35),
(9,9,3,60),
(10,10,1,45),
(1,11,2,5),
(2,12,3,20),
(3,13,1,55),
(4,14,2,90),
(5,15,3,75),
(6,16,1,12),
(7,17,2,6),
(8,18,3,8),
(9,19,1,18),
(10,20,2,3),
(1,1,3,650),
(2,2,1,150),
(3,3,2,350),
(4,4,3,220),
(5,5,1,25);
GO

UPDATE v
SET total=(SELECT COALESCE(SUM(d.subtotal),0) FROM detalle_venta d WHERE d.id_venta=v.id_venta)
FROM ventas v;
GO

CREATE VIEW vista_inventario AS
SELECT p.id_producto,p.nombre,c.nombre AS categoria,p.stock,p.precio,p.stock*p.precio AS valor
FROM productos p
JOIN categorias c ON p.id_categoria=c.id_categoria;
GO

CREATE PROCEDURE consultar_ventas_cliente
    @p_cliente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM ventas WHERE id_cliente=@p_cliente ORDER BY fecha;
END;
GO

CREATE TRIGGER trg_detalle_insert ON detalle_venta AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v SET total=v.total+i.suma
    FROM ventas v
    JOIN (SELECT id_venta,SUM(subtotal) AS suma FROM inserted GROUP BY id_venta) i ON i.id_venta=v.id_venta;
END;
GO

CREATE TRIGGER trg_detalle_delete ON detalle_venta AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v SET total=v.total-d.suma
    FROM ventas v
    JOIN (SELECT id_venta,SUM(subtotal) AS suma FROM deleted GROUP BY id_venta) d ON d.id_venta=v.id_venta;
END;
GO

CREATE TRIGGER trg_detalle_update ON detalle_venta AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v SET total=v.total-d.suma
    FROM ventas v
    JOIN (SELECT id_venta,SUM(subtotal) AS suma FROM deleted GROUP BY id_venta) d ON d.id_venta=v.id_venta;
    UPDATE v SET total=v.total+i.suma
    FROM ventas v
    JOIN (SELECT id_venta,SUM(subtotal) AS suma FROM inserted GROUP BY id_venta) i ON i.id_venta=v.id_venta;
END;
GO

SELECT 'categorias' AS tabla,COUNT(*) AS registros FROM categorias
UNION ALL SELECT 'proveedores',COUNT(*) FROM proveedores
UNION ALL SELECT 'clientes',COUNT(*) FROM clientes
UNION ALL SELECT 'productos',COUNT(*) FROM productos
UNION ALL SELECT 'ventas',COUNT(*) FROM ventas
UNION ALL SELECT 'detalle_venta',COUNT(*) FROM detalle_venta;

SELECT SUM(total) AS total_ventas FROM ventas;
SELECT SUM(stock*precio) AS valor_inventario FROM productos;
GO
