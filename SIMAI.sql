-- =====================================================================
-- PROYECTO SIMAI: BASE DE DATOS NORMALIZADA (3FN) - SQL SERVER
-- EJECUCIÓN LIMPIA (ELIMINA SI EXISTEN Y RECREA EN ORDEN)
-- =====================================================================

IF OBJECT_ID('dbo.CONTROL_HEMOGLOBINA', 'U') IS NOT NULL
    DROP TABLE dbo.CONTROL_HEMOGLOBINA;

IF OBJECT_ID('dbo.PACIENTE', 'U') IS NOT NULL
    DROP TABLE dbo.PACIENTE;

IF OBJECT_ID('dbo.ESTABLECIMIENTO', 'U') IS NOT NULL
    DROP TABLE dbo.ESTABLECIMIENTO;
GO

-- 1. TABLA DE ESTABLECIMIENTOS
CREATE TABLE dbo.ESTABLECIMIENTO (
    id_estab INT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    distrito VARCHAR(80) NOT NULL
);

-- 2. TABLA DE PACIENTES
CREATE TABLE dbo.PACIENTE (
    dni CHAR(8) PRIMARY KEY,
    nombres_apellidos VARCHAR(120) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    sexo CHAR(1) NOT NULL CHECK (sexo IN ('M', 'F')),
    saneamiento_basico VARCHAR(30) NOT NULL,
    id_estab INT NOT NULL,
    CONSTRAINT fk_paciente_estab
        FOREIGN KEY (id_estab) REFERENCES dbo.ESTABLECIMIENTO(id_estab)
);

-- 3. TABLA DE CONTROLES DE HEMOGLOBINA
CREATE TABLE dbo.CONTROL_HEMOGLOBINA (
    id_control INT PRIMARY KEY,
    dni CHAR(8) NOT NULL,
    fecha_eval DATE NOT NULL,
    edad_meses INT NOT NULL CHECK (edad_meses BETWEEN 1 AND 59),
    hb_gdl DECIMAL(4,1) NOT NULL CHECK (hb_gdl BETWEEN 2.0 AND 25.0),
    diagnostico_oms VARCHAR(25) NOT NULL CHECK (
        diagnostico_oms IN ('Normal', 'Anemia Leve', 'Anemia Moderada', 'Anemia Severa')
    ),
    suplementacion_hierro VARCHAR(60) NOT NULL,
    CONSTRAINT fk_control_paciente
        FOREIGN KEY (dni) REFERENCES dbo.PACIENTE(dni)
);
GO

-- =====================================================================
-- INSERCIÓN DE 6 PACIENTES Y SUS 6 CONTROLES
-- =====================================================================

INSERT INTO dbo.ESTABLECIMIENTO (id_estab, nombre, distrito) VALUES
(1, N'C.S. San Joaquín', N'Ica');

INSERT INTO dbo.PACIENTE (dni, nombres_apellidos, fecha_nacimiento, sexo, saneamiento_basico, id_estab) VALUES
('74829102', N'Mateo Quispe Ramos',    '2025-11-12', 'M', N'Agua y desagüe', 1),
('75930281', N'Lucía Fernández Vega',  '2026-02-15', 'F', N'Agua potable',    1),
('71293847', N'Carlos Mendoza Ruiz',   '2025-04-18', 'M', N'Agua y desagüe', 1),
('78294012', N'Ana Gómez Flores',      '2025-08-20', 'F', N'Pozo / Cisterna', 1),
('73456189', N'Valeria Torres Campos', '2024-10-22', 'F', N'Agua y desagüe', 1),
('76543210', N'Diego Rojas Huamán',    '2025-06-10', 'M', N'Agua potable',    1);

INSERT INTO dbo.CONTROL_HEMOGLOBINA (
    id_control, dni, fecha_eval, edad_meses, hb_gdl, diagnostico_oms, suplementacion_hierro
) VALUES
(101, '74829102', '2026-10-12', 11,  9.2, N'Anemia Moderada', N'Tratamiento con sulfato ferroso y control'),
(102, '75930281', '2026-10-15',  8,  6.8, N'Anemia Severa',   N'Derivación prioritaria a pediatría'),
(103, '71293847', '2026-10-18', 18, 11.5, N'Normal',          N'Control de rutina en 3 meses'),
(104, '78294012', '2026-10-20', 14, 10.1, N'Anemia Leve',     N'Suplementación con hierro y guía nutricional'),
(105, '73456189', '2026-10-22', 24, 12.2, N'Normal',          N'Control de rutina en 3 meses'),
(106, '76543210', '2026-10-25', 16, 11.8, N'Normal',          N'Control de rutina en 3 meses');
GO

-- =====================================================================
-- CONSULTAS ANALÍTICAS
-- =====================================================================

-- 1) Resumen estadístico por diagnóstico OMS
SELECT
    diagnostico_oms,
    COUNT(*) AS total,
    CAST(AVG(hb_gdl) AS DECIMAL(4,2)) AS promedio_hb,
    MIN(hb_gdl) AS minima_hb
FROM dbo.CONTROL_HEMOGLOBINA
GROUP BY diagnostico_oms
ORDER BY promedio_hb ASC;

-- 2) Casos con anemia para seguimiento prioritario
SELECT
    p.dni,
    p.nombres_apellidos,
    c.edad_meses,
    c.hb_gdl,
    c.diagnostico_oms,
    c.suplementacion_hierro,
    e.nombre AS establecimiento
FROM dbo.CONTROL_HEMOGLOBINA c
INNER JOIN dbo.PACIENTE p ON c.dni = p.dni
INNER JOIN dbo.ESTABLECIMIENTO e ON p.id_estab = e.id_estab
WHERE c.diagnostico_oms <> N'Normal'
ORDER BY c.hb_gdl ASC;