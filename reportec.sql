-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 10-05-2026 a las 23:05:38
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.1.25

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `reportec`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `administrador`
--

CREATE TABLE `administrador` (
  `id_usuario` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `administrador`
--

INSERT INTO `administrador` (`id_usuario`) VALUES
(1),
(18);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `aula`
--

CREATE TABLE `aula` (
  `id_aula` int(11) NOT NULL,
  `nombre` varchar(50) DEFAULT NULL,
  `edificio` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `aula`
--

INSERT INTO `aula` (`id_aula`, `nombre`, `edificio`) VALUES
(1, 'B-10', 'B'),
(3, 'A-8', 'A'),
(4, 'E-1', 'E'),
(5, 'B-1', 'B'),
(6, 'E-2', 'E'),
(7, 'A-1', 'A');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `departamento`
--

CREATE TABLE `departamento` (
  `id_departamento` int(11) NOT NULL,
  `nombre` varchar(100) DEFAULT NULL,
  `area` varchar(100) DEFAULT NULL,
  `id_jefe` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `departamento`
--

INSERT INTO `departamento` (`id_departamento`, `nombre`, `area`, `id_jefe`) VALUES
(2, 'Sistemas y Computacion', '', 6),
(3, 'Ciencias Basicas', '', 7),
(4, 'Computo', '', 9),
(5, 'Servicios Escolares', '', 10),
(7, 'Division de Estudios', '', 12),
(8, 'Subdireccion Academica', '', 13),
(9, 'Mantenimiento', '', 14);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `estatus`
--

CREATE TABLE `estatus` (
  `id_estatus` int(11) NOT NULL,
  `estado` varchar(50) DEFAULT NULL,
  `datetime` datetime DEFAULT NULL,
  `id_incidencia` int(11) DEFAULT NULL,
  `id_responsable` int(11) DEFAULT NULL,
  `asignado_por` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `estatus`
--

INSERT INTO `estatus` (`id_estatus`, `estado`, `datetime`, `id_incidencia`, `id_responsable`, `asignado_por`) VALUES
(1, 'Resuelto', '2026-05-09 23:16:22', 1, 14, NULL),
(2, 'Resuelto', '2026-05-10 09:01:35', 2, 9, NULL),
(3, 'Resuelto', '2026-05-10 09:01:37', 3, 9, NULL),
(4, 'Resuelto', '2026-05-10 09:29:49', 4, 13, NULL),
(5, 'Resuelto', '2026-05-10 10:00:33', 6, 14, NULL),
(6, 'Resuelto', '2026-05-10 12:52:13', 8, 9, NULL),
(7, 'En proceso', '2026-05-10 12:52:25', 9, 9, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `evidencia`
--

CREATE TABLE `evidencia` (
  `id_evidencia` int(11) NOT NULL,
  `imagen` varchar(255) DEFAULT NULL,
  `id_incidencia` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `incidencia`
--

CREATE TABLE `incidencia` (
  `id_incidencia` int(11) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `datetime` datetime DEFAULT NULL,
  `id_usuario` int(11) DEFAULT NULL,
  `id_aula` int(11) DEFAULT NULL,
  `id_tipo` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `incidencia`
--

INSERT INTO `incidencia` (`id_incidencia`, `descripcion`, `datetime`, `id_usuario`, `id_aula`, `id_tipo`) VALUES
(1, 'Lampara funcionando de manera incorrecta', '2026-05-09 21:39:54', 10, 1, 9),
(2, 'Proyector mal configurado', '2026-05-10 00:52:47', 16, 4, 1),
(3, 'Pantalla de Proyector mal instalada', '2026-05-10 00:53:31', 15, 7, 3),
(4, 'Un companero acosa verbalmente a otro', '2026-05-10 09:27:01', 16, 7, 17),
(5, 'Aire acondicionado funcionando incorrectamente', '2026-05-10 09:59:15', 15, 3, 11),
(6, 'Pared con grietas', '2026-05-10 10:00:07', 15, 7, 12),
(7, 'Aire acondicionado sin enfriar', '2026-05-10 10:01:45', 17, 6, 11),
(8, 'Proyector sin funcionar', '2026-05-10 10:02:04', 17, 4, 1),
(9, 'Proyector funcionando de manera incorrecta', '2026-05-10 12:51:01', 16, 4, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `jefe_departamento`
--

CREATE TABLE `jefe_departamento` (
  `id_usuario` int(11) NOT NULL,
  `id_departamento` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `jefe_departamento`
--

INSERT INTO `jefe_departamento` (`id_usuario`, `id_departamento`) VALUES
(6, 2),
(7, 3),
(9, 4),
(10, 5),
(12, 7),
(13, 8),
(14, 9);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `profesor`
--

CREATE TABLE `profesor` (
  `id_usuario` int(11) NOT NULL,
  `id_departamento` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `profesor`
--

INSERT INTO `profesor` (`id_usuario`, `id_departamento`) VALUES
(15, NULL),
(16, NULL),
(17, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tipo_incidencia`
--

CREATE TABLE `tipo_incidencia` (
  `id_tipo` int(11) NOT NULL,
  `nombre` varchar(100) DEFAULT NULL,
  `descripcion` text DEFAULT NULL,
  `id_departamento` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `tipo_incidencia`
--

INSERT INTO `tipo_incidencia` (`id_tipo`, `nombre`, `descripcion`, `id_departamento`) VALUES
(1, 'Proyector sin imagen', 'El proyector del aula no muestra imagen o no enciende.', 4),
(2, 'Falla en conexión HDMI', 'El cable o puerto HDMI no funciona correctamente.', 4),
(3, 'Pantalla dañada', 'La pantalla del aula presenta daños físicos o no enciende.', 4),
(4, 'Control remoto de proyector', 'El control remoto del proyector está perdido o no funciona.', 4),
(5, 'Sin conexión a internet', 'El aula no tiene acceso a internet o la señal es muy débil.', 2),
(6, 'Falla en equipo de cómputo', 'Una o varias computadoras del aula presentan fallas.', 2),
(7, 'Red local caída', 'La red interna del aula o edificio no funciona.', 2),
(8, 'Equipo de cómputo bloqueado', 'Un equipo está bloqueado o no permite iniciar sesión.', 2),
(9, 'Lámpara fundida', 'Una o varias lámparas del aula no funcionan.', 9),
(10, 'Falla en interruptor', 'El interruptor de luz del aula no responde.', 9),
(11, 'Aire acondicionado', 'El aire acondicionado no enfría, hace ruido o no enciende.', 9),
(12, 'Daño estructural', 'Daño en paredes, techo, ventanas, puertas o mobiliario del aula.', 9),
(13, 'Falla en instalación eléctrica', 'Problemas con contactos, cables o instalación eléctrica general.', 9),
(14, 'Problema de conducta con alumno', 'El docente reporta un problema de comportamiento con un alumno.', 8),
(15, 'Conflicto entre alumnos', 'Reporte de conflicto o altercado entre estudiantes.', 8),
(16, 'Alumno con falta grave', 'El alumno cometió una falta que requiere atención académica.', 8),
(17, 'Situación de acoso escolar', 'Reporte de posible situación de bullying o acoso entre alumnos.', 8);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario`
--

CREATE TABLE `usuario` (
  `id_usuario` int(11) NOT NULL,
  `nombre` varchar(100) DEFAULT NULL,
  `correo` varchar(100) DEFAULT NULL,
  `contrasena` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuario`
--

INSERT INTO `usuario` (`id_usuario`, `nombre`, `correo`, `contrasena`) VALUES
(1, 'Admin General', 'admin@test.com', '123'),
(6, 'Anastacio Carrillo', 'anastacio@gmial.com', '123'),
(7, 'Javier Teliz', 'teliz@gmail.com', '123'),
(9, 'Ulises', 'ulises@tecnm.com', '123'),
(10, 'Ham', 'ham@tecnm.com', '123'),
(12, 'martin', 'martin@tecnm.com', '123'),
(13, 'Heidi', 'heidi@tecnm.com', '123'),
(14, 'Lorenzo', 'lorenzo@tecnm.com', '123'),
(15, 'Eloisa Vivas', 'eloisa@tecnm.com', '123456'),
(16, 'Enrique Mena', 'enrique@tecnm.com', '123'),
(17, 'Salvador Arizmendi', 'salvador@tecnm.com', '123'),
(18, 'Gerson Morales', 'gerson@tecnm.com', '123');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `administrador`
--
ALTER TABLE `administrador`
  ADD PRIMARY KEY (`id_usuario`);

--
-- Indices de la tabla `aula`
--
ALTER TABLE `aula`
  ADD PRIMARY KEY (`id_aula`);

--
-- Indices de la tabla `departamento`
--
ALTER TABLE `departamento`
  ADD PRIMARY KEY (`id_departamento`),
  ADD KEY `id_jefe` (`id_jefe`);

--
-- Indices de la tabla `estatus`
--
ALTER TABLE `estatus`
  ADD PRIMARY KEY (`id_estatus`),
  ADD KEY `id_incidencia` (`id_incidencia`),
  ADD KEY `id_responsable` (`id_responsable`),
  ADD KEY `asignado_por` (`asignado_por`);

--
-- Indices de la tabla `evidencia`
--
ALTER TABLE `evidencia`
  ADD PRIMARY KEY (`id_evidencia`),
  ADD KEY `id_incidencia` (`id_incidencia`);

--
-- Indices de la tabla `incidencia`
--
ALTER TABLE `incidencia`
  ADD PRIMARY KEY (`id_incidencia`),
  ADD KEY `id_usuario` (`id_usuario`),
  ADD KEY `id_aula` (`id_aula`),
  ADD KEY `id_tipo` (`id_tipo`);

--
-- Indices de la tabla `jefe_departamento`
--
ALTER TABLE `jefe_departamento`
  ADD PRIMARY KEY (`id_usuario`);

--
-- Indices de la tabla `profesor`
--
ALTER TABLE `profesor`
  ADD PRIMARY KEY (`id_usuario`);

--
-- Indices de la tabla `tipo_incidencia`
--
ALTER TABLE `tipo_incidencia`
  ADD PRIMARY KEY (`id_tipo`),
  ADD KEY `id_departamento` (`id_departamento`);

--
-- Indices de la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `correo` (`correo`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `aula`
--
ALTER TABLE `aula`
  MODIFY `id_aula` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `departamento`
--
ALTER TABLE `departamento`
  MODIFY `id_departamento` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `estatus`
--
ALTER TABLE `estatus`
  MODIFY `id_estatus` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `evidencia`
--
ALTER TABLE `evidencia`
  MODIFY `id_evidencia` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `incidencia`
--
ALTER TABLE `incidencia`
  MODIFY `id_incidencia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `tipo_incidencia`
--
ALTER TABLE `tipo_incidencia`
  MODIFY `id_tipo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT de la tabla `usuario`
--
ALTER TABLE `usuario`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `administrador`
--
ALTER TABLE `administrador`
  ADD CONSTRAINT `administrador_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `departamento`
--
ALTER TABLE `departamento`
  ADD CONSTRAINT `departamento_ibfk_1` FOREIGN KEY (`id_jefe`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `estatus`
--
ALTER TABLE `estatus`
  ADD CONSTRAINT `estatus_ibfk_1` FOREIGN KEY (`id_incidencia`) REFERENCES `incidencia` (`id_incidencia`),
  ADD CONSTRAINT `estatus_ibfk_2` FOREIGN KEY (`id_responsable`) REFERENCES `usuario` (`id_usuario`),
  ADD CONSTRAINT `estatus_ibfk_3` FOREIGN KEY (`asignado_por`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `evidencia`
--
ALTER TABLE `evidencia`
  ADD CONSTRAINT `evidencia_ibfk_1` FOREIGN KEY (`id_incidencia`) REFERENCES `incidencia` (`id_incidencia`);

--
-- Filtros para la tabla `incidencia`
--
ALTER TABLE `incidencia`
  ADD CONSTRAINT `incidencia_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`),
  ADD CONSTRAINT `incidencia_ibfk_2` FOREIGN KEY (`id_aula`) REFERENCES `aula` (`id_aula`),
  ADD CONSTRAINT `incidencia_ibfk_3` FOREIGN KEY (`id_tipo`) REFERENCES `tipo_incidencia` (`id_tipo`);

--
-- Filtros para la tabla `jefe_departamento`
--
ALTER TABLE `jefe_departamento`
  ADD CONSTRAINT `jefe_departamento_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `profesor`
--
ALTER TABLE `profesor`
  ADD CONSTRAINT `profesor_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `tipo_incidencia`
--
ALTER TABLE `tipo_incidencia`
  ADD CONSTRAINT `tipo_incidencia_ibfk_1` FOREIGN KEY (`id_departamento`) REFERENCES `departamento` (`id_departamento`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
