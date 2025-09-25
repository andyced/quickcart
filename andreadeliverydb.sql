-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 25-09-2025 a las 04:19:41
-- Versión del servidor: 8.4.3
-- Versión de PHP: 8.3.16

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `andreadeliverydb`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_pedido`
--

CREATE TABLE `detalle_pedido` (
  `id_detalle` int NOT NULL,
  `id_pedido` int DEFAULT NULL,
  `id_producto` int DEFAULT NULL,
  `cantidad` int NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) GENERATED ALWAYS AS ((`cantidad` * `precio_unitario`)) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `detalle_pedido`
--

INSERT INTO `detalle_pedido` (`id_detalle`, `id_pedido`, `id_producto`, `cantidad`, `precio_unitario`) VALUES
(1, 3, 3, 2, 120.00),
(2, 3, 2, 1, 120.00),
(3, 4, 3, 2, 120.00),
(4, 4, 2, 1, 120.00),
(5, 5, 3, 2, 120.00),
(6, 5, 2, 1, 120.00),
(7, 6, 3, 2, 120.00),
(8, 6, 2, 1, 120.00),
(9, 19, 6, 1, 220.00),
(10, 19, 5, 1, 350.00),
(11, 20, 6, 3, 220.00),
(12, 21, 6, 1, 220.00),
(13, 22, 3, 1, 120.00),
(14, 23, 2, 2, 120.00),
(15, 24, 6, 1, 220.00),
(16, 25, 6, 1, 220.00),
(17, 26, 6, 1, 220.00),
(18, 27, 11, 1, 123.00),
(19, 28, 14, 1, 400.00),
(20, 29, 12, 1, 123.00),
(21, 30, 12, 1, 123.00),
(22, 31, 11, 1, 500.00),
(23, 32, 14, 1, 400.00),
(24, 33, 12, 1, 123.00),
(25, 34, 14, 1, 400.00),
(26, 35, 14, 1, 400.00),
(27, 36, 14, 1, 400.00),
(28, 37, 14, 1, 400.00),
(29, 38, 14, 1, 400.00),
(30, 39, 14, 2, 400.00),
(31, 40, 14, 1, 400.00),
(32, 41, 14, 1, 400.00),
(33, 42, 6, 1, 220.00),
(34, 43, 6, 1, 220.00),
(35, 44, 19, 1, 20.00),
(36, 45, 19, 2, 20.00),
(37, 46, 19, 1, 20.00),
(38, 47, 19, 1, 20.00),
(39, 48, 19, 1, 20.00),
(40, 49, 19, 1, 20.00);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `negocios`
--

CREATE TABLE `negocios` (
  `id_negocio` int NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `categoria` varchar(50) DEFAULT NULL,
  `imagen_url` varchar(512) DEFAULT NULL,
  `direccion` text,
  `horario_apertura` time DEFAULT NULL,
  `horario_cierre` time DEFAULT NULL,
  `calificacion` float DEFAULT '0',
  `telefono` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `negocios`
--

INSERT INTO `negocios` (`id_negocio`, `nombre`, `categoria`, `imagen_url`, `direccion`, `horario_apertura`, `horario_cierre`, `calificacion`, `telefono`) VALUES
(1, 'QuickCart Burgers', 'Comida rápida', NULL, 'Av. Central 123', NULL, NULL, 0, NULL),
(2, 'Aura Studio', 'Textiles', NULL, 'Av. Central 123', NULL, NULL, 0, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pagos`
--

CREATE TABLE `pagos` (
  `id_pago` int NOT NULL,
  `id_pedido` int DEFAULT NULL,
  `metodo` varchar(50) DEFAULT NULL,
  `monto` decimal(10,2) NOT NULL,
  `estado_pago` varchar(30) DEFAULT 'pendiente',
  `fecha_pago` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `pagos`
--

INSERT INTO `pagos` (`id_pago`, `id_pedido`, `metodo`, `monto`, `estado_pago`, `fecha_pago`) VALUES
(2, 6, 'tarjeta', 360.00, 'aprobado', '2025-09-12 00:41:27'),
(3, 6, 'tarjeta', 360.00, 'aprobado', '2025-09-12 00:42:24'),
(4, 6, 'tarjeta', 360.00, 'aprobado', '2025-09-12 00:42:32');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedidos`
--

CREATE TABLE `pedidos` (
  `id_pedido` int NOT NULL,
  `id_usuario` int DEFAULT NULL,
  `id_negocio` int DEFAULT NULL,
  `id_repartidor` int DEFAULT NULL,
  `estado` enum('pendiente','aceptado','listo','rechazado') NOT NULL DEFAULT 'pendiente',
  `fecha_pedido` datetime DEFAULT CURRENT_TIMESTAMP,
  `total` decimal(10,2) DEFAULT NULL,
  `nota` text,
  `metodo_pago` enum('efectivo','transferencia') DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `pedidos`
--

INSERT INTO `pedidos` (`id_pedido`, `id_usuario`, `id_negocio`, `id_repartidor`, `estado`, `fecha_pedido`, `total`, `nota`, `metodo_pago`) VALUES
(3, 4, 1, NULL, 'pendiente', '2025-09-12 00:18:54', 360.00, NULL, NULL),
(4, 4, 1, NULL, 'pendiente', '2025-09-12 00:32:21', 360.00, NULL, NULL),
(5, 4, 1, NULL, 'pendiente', '2025-09-12 00:32:32', 360.00, NULL, NULL),
(6, 4, 1, NULL, 'aceptado', '2025-09-12 00:35:06', 360.00, NULL, NULL),
(19, 2, 1, NULL, 'aceptado', '2025-09-16 00:56:55', 570.00, 'Prueba desde app', 'transferencia'),
(20, 2, 1, NULL, 'listo', '2025-09-16 01:02:16', 660.00, NULL, 'efectivo'),
(21, 2, 1, NULL, 'listo', '2025-09-16 01:02:48', 220.00, NULL, 'efectivo'),
(22, 4, 1, NULL, 'pendiente', '2025-09-16 17:20:55', 120.00, NULL, 'efectivo'),
(23, 4, 1, NULL, 'pendiente', '2025-09-16 17:21:20', 240.00, NULL, 'transferencia'),
(24, 5, 1, NULL, 'pendiente', '2025-09-16 23:08:51', 220.00, NULL, 'efectivo'),
(25, 8, 2, NULL, 'listo', '2025-09-17 01:35:19', 220.00, NULL, 'efectivo'),
(26, 2, 2, NULL, 'listo', '2025-09-17 02:38:41', 220.00, NULL, 'efectivo'),
(27, 6, 2, NULL, 'listo', '2025-09-17 07:41:23', 123.00, NULL, 'efectivo'),
(28, 6, 2, NULL, 'listo', '2025-09-18 02:54:23', 400.00, 'que diga happy birthday', 'efectivo'),
(29, 6, 2, NULL, 'rechazado', '2025-09-18 03:27:02', 123.00, NULL, 'efectivo'),
(30, 6, 2, NULL, 'listo', '2025-09-18 03:28:09', 123.00, NULL, 'efectivo'),
(31, 6, 2, NULL, 'rechazado', '2025-09-18 04:11:09', 500.00, NULL, 'efectivo'),
(32, 6, 2, NULL, 'listo', '2025-09-18 05:22:37', 400.00, NULL, 'efectivo'),
(33, 6, 2, NULL, 'rechazado', '2025-09-18 05:25:06', 123.00, NULL, 'efectivo'),
(34, 6, 2, NULL, 'listo', '2025-09-18 07:41:30', 400.00, NULL, 'efectivo'),
(35, 6, 2, NULL, 'rechazado', '2025-09-18 07:55:20', 400.00, NULL, 'efectivo'),
(36, 11, 2, NULL, 'listo', '2025-09-18 07:56:50', 400.00, NULL, 'efectivo'),
(37, 2, 2, NULL, 'listo', '2025-09-18 16:37:57', 400.00, NULL, 'efectivo'),
(38, 12, 2, NULL, 'rechazado', '2025-09-18 16:41:00', 400.00, NULL, 'transferencia'),
(39, 2, 2, NULL, 'listo', '2025-09-18 19:14:18', 800.00, NULL, 'efectivo'),
(40, 2, 2, NULL, 'listo', '2025-09-20 21:25:02', 400.00, NULL, 'efectivo'),
(41, 2, 2, NULL, 'listo', '2025-09-20 21:56:14', 400.00, NULL, 'efectivo'),
(42, 2, 2, NULL, 'listo', '2025-09-20 22:44:08', 220.00, NULL, 'efectivo'),
(43, 2, 2, NULL, 'listo', '2025-09-21 19:46:52', 220.00, NULL, 'efectivo'),
(44, 2, 2, NULL, 'rechazado', '2025-09-21 20:12:37', 20.00, NULL, 'efectivo'),
(45, 2, 2, NULL, 'listo', '2025-09-21 23:10:17', 40.00, 'efhvrwvcsdvfvfvfvfdvef', 'transferencia'),
(46, 13, 2, NULL, 'pendiente', '2025-09-22 00:34:28', 20.00, NULL, 'efectivo'),
(47, 2, 2, NULL, 'aceptado', '2025-09-23 00:29:32', 20.00, NULL, 'efectivo'),
(48, 2, 2, NULL, 'rechazado', '2025-09-23 01:18:09', 20.00, NULL, 'efectivo'),
(49, 2, 2, NULL, 'listo', '2025-09-23 19:25:32', 20.00, NULL, 'transferencia');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedidos_backup`
--

CREATE TABLE `pedidos_backup` (
  `id_pedido` int NOT NULL DEFAULT '0',
  `id_usuario` int DEFAULT NULL,
  `id_negocio` int DEFAULT NULL,
  `id_repartidor` int DEFAULT NULL,
  `estado` varchar(30) DEFAULT 'pendiente',
  `fecha_pedido` datetime DEFAULT CURRENT_TIMESTAMP,
  `total` decimal(10,2) DEFAULT NULL,
  `nota` text,
  `metodo_pago` enum('efectivo','transferencia') DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `pedidos_backup`
--

INSERT INTO `pedidos_backup` (`id_pedido`, `id_usuario`, `id_negocio`, `id_repartidor`, `estado`, `fecha_pedido`, `total`, `nota`, `metodo_pago`) VALUES
(3, 4, 1, NULL, 'pendiente', '2025-09-12 00:18:54', 360.00, NULL, NULL),
(4, 4, 1, NULL, 'pendiente', '2025-09-12 00:32:21', 360.00, NULL, NULL),
(5, 4, 1, NULL, 'pendiente', '2025-09-12 00:32:32', 360.00, NULL, NULL),
(6, 4, 1, NULL, 'en camino', '2025-09-12 00:35:06', 360.00, NULL, NULL),
(19, 2, 1, NULL, 'preparando', '2025-09-16 00:56:55', 570.00, 'Prueba desde app', 'transferencia'),
(20, 2, 1, NULL, 'listo', '2025-09-16 01:02:16', 660.00, NULL, 'efectivo'),
(21, 2, 1, NULL, 'listo', '2025-09-16 01:02:48', 220.00, NULL, 'efectivo'),
(22, 4, 1, NULL, 'pendiente', '2025-09-16 17:20:55', 120.00, NULL, 'efectivo'),
(23, 4, 1, NULL, 'pendiente', '2025-09-16 17:21:20', 240.00, NULL, 'transferencia'),
(24, 5, 1, NULL, 'pendiente', '2025-09-16 23:08:51', 220.00, NULL, 'efectivo'),
(25, 8, 2, NULL, 'listo', '2025-09-17 01:35:19', 220.00, NULL, 'efectivo'),
(26, 2, 2, NULL, 'listo', '2025-09-17 02:38:41', 220.00, NULL, 'efectivo'),
(27, 6, 2, NULL, 'listo', '2025-09-17 07:41:23', 123.00, NULL, 'efectivo'),
(28, 6, 2, NULL, 'listo', '2025-09-18 02:54:23', 400.00, 'que diga happy birthday', 'efectivo'),
(29, 6, 2, NULL, 'pendiente', '2025-09-18 03:27:02', 123.00, NULL, 'efectivo'),
(30, 6, 2, NULL, 'listo', '2025-09-18 03:28:09', 123.00, NULL, 'efectivo'),
(31, 6, 2, NULL, 'pendiente', '2025-09-18 04:11:09', 500.00, NULL, 'efectivo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `productos`
--

CREATE TABLE `productos` (
  `id_producto` int NOT NULL,
  `id_negocio` int DEFAULT NULL,
  `nombre` varchar(100) NOT NULL,
  `descripcion` text,
  `precio` decimal(10,2) NOT NULL,
  `disponibilidad` tinyint(1) DEFAULT '1',
  `categoria` varchar(50) DEFAULT NULL,
  `imagen_url` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `productos`
--

INSERT INTO `productos` (`id_producto`, `id_negocio`, `nombre`, `descripcion`, `precio`, `disponibilidad`, `categoria`, `imagen_url`) VALUES
(2, 2, 'Hamburguesa ', 'Carne, queso, lechuga y tomate', 120.00, 0, NULL, NULL),
(3, 2, 'Hamburguesa Clásica', NULL, 120.00, 0, NULL, NULL),
(5, 2, 'Camiseta Kiana Personalizadas', 'Camisetas Kiana con El diseno o foto de tu eleccion.\nEnvianos tu foto por WhatsApp!', 350.00, 1, '', 'http://10.0.2.2:3000/uploads/1758438444632-888288863.jpg'),
(6, 2, 'Taza Sublimada', 'Tazas Personalizadas.\nEnvianos tu foto por WhatsApp!', 220.00, 1, '', 'http://10.0.2.2:3000/uploads/1758440224646-509507327.jpg'),
(11, 2, 'hkvgj', 'c bv', 500.00, 0, NULL, NULL),
(12, 2, 'foco', 'un foco', 123.00, 0, NULL, NULL),
(14, 2, 'Desayunos Especiales', 'Desayunos Especiales para consentir a tu persona favorita. Personalizala a tu gusto.', 400.00, 1, '', 'http://10.0.2.2:3000/uploads/1758437554935-763942212.jpg'),
(17, 2, 'Agendas Personalizadas', 'Agendas y libretas personalizadas.\nDiseno de tu eleccion!', 400.00, 1, '', 'http://10.0.2.2:3000/uploads/1758437575951-83888895.jpg'),
(18, 2, 'Session Fotografica', 'Sesion de fotos con tematicas, o para eventos Especiales.\nIncluye fotos editadas y seleccionadas.', 1000.00, 1, '', 'http://10.0.2.2:3000/uploads/1758437622917-937200930.webp'),
(19, 2, 'Impresiones Fotograficas', 'Imprime tus Fotografias con nosotros!', 20.00, 1, '', 'http://10.0.2.2:3000/uploads/1758516489370-860569929.png'),
(20, 2, 'x', 'x', 200.00, 1, '', '');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `repartidores`
--

CREATE TABLE `repartidores` (
  `id_repartidor` int NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `vehiculo` varchar(50) DEFAULT NULL,
  `estado` varchar(20) DEFAULT 'disponible',
  `calificacion` float DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `repartidores`
--

INSERT INTO `repartidores` (`id_repartidor`, `nombre`, `telefono`, `vehiculo`, `estado`, `calificacion`) VALUES
(1, 'Carlos', '9999-9999', 'Moto', 'disponible', 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id_usuario` int NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `nombre` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) DEFAULT NULL,
  `rol` enum('customer','business') NOT NULL DEFAULT 'customer',
  `id_negocio` int DEFAULT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `direccion` text,
  `metodo_pago` varchar(50) DEFAULT NULL,
  `fecha_registro` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id_usuario`, `activo`, `nombre`, `email`, `password`, `rol`, `id_negocio`, `telefono`, `direccion`, `metodo_pago`, `fecha_registro`) VALUES
(2, 1, 'Andrea Cedeño', 'andrea@example.com', '$2b$10$xhRUuT2bKwSvcHGdeux9Lexkm6uIpUvFp2cNnXYMcukHA2nkb.Y96', 'customer', NULL, '98985857', 'Col. Centro', NULL, '2025-09-11 23:16:16'),
(4, 1, 'Andrea', 'andrea@gmail.com', NULL, 'customer', NULL, '98989898', 'col pizzaty', NULL, '2025-09-11 23:51:30'),
(5, 0, 'marcos', 'marco@gmail.com', '789456', 'customer', NULL, '98989898', 'na', NULL, '2025-09-16 22:05:26'),
(6, 0, 'fernando ponce', 'fer@gmail.com', '456789', 'customer', NULL, '98785645', 'col mari', NULL, '2025-09-16 23:27:16'),
(7, 0, 'dania cruz', 'dania@gmail.com', '789456', 'customer', NULL, '98758945', 'col san judas', NULL, '2025-09-17 00:26:43'),
(8, 1, 'Dueño Aura', 'dueno@aurastudio.com', '$2b$10$O8/YGeBdt9.P/w80nOpxq.WV53yezoTJLWXFlF31LORwkA8THejRC', 'business', 2, '9999-9999', 'Av. Central 123', NULL, '2025-09-17 01:29:48'),
(11, 1, 'j', 'j@mail.com', '147258', 'customer', NULL, '78945645', 'no', NULL, '2025-09-18 07:56:05'),
(12, 1, 'nohelia', 'noe@gmail.com', '456123', 'customer', NULL, '98754546', 'col. marisol', NULL, '2025-09-18 16:40:36'),
(13, 1, 'Nohelia Ponce', 'nohep@gmail.com', 'todoaqui!', 'customer', NULL, '96857412', 'Col. Marisol', NULL, '2025-09-22 00:26:16'),
(14, 1, 'David Aguero', 'david@gmail.com', 'contrase.a85', 'customer', NULL, '98784546', 'Col. Flores', NULL, '2025-09-22 00:48:58'),
(15, 1, 'elizabeth aguero', 'eli@gmail.com', 'duh!1234', 'customer', NULL, '98587485', 'col. x', NULL, '2025-09-22 01:30:43'),
(16, 1, 'hola', 'hola@gmail.com', '$2b$10$MQJamfaP/pJmfnOIjr8SpOoLn5Pw6ZmikbrQyLLN6FOFVNOizHhDq', 'customer', NULL, NULL, NULL, NULL, '2025-09-22 01:55:25'),
(17, 1, 'joel', 'joel@gmail.com', '$2b$10$A63.zoK/Wnzk3lR8PXmnAOuSkCrfCjKiI/tCVv.KqhP2PWdwxCVtm', 'customer', NULL, '98754841', 'col. b', NULL, '2025-09-23 00:30:28');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  ADD PRIMARY KEY (`id_detalle`),
  ADD KEY `id_pedido` (`id_pedido`),
  ADD KEY `id_producto` (`id_producto`);

--
-- Indices de la tabla `negocios`
--
ALTER TABLE `negocios`
  ADD PRIMARY KEY (`id_negocio`);

--
-- Indices de la tabla `pagos`
--
ALTER TABLE `pagos`
  ADD PRIMARY KEY (`id_pago`),
  ADD KEY `id_pedido` (`id_pedido`);

--
-- Indices de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  ADD PRIMARY KEY (`id_pedido`),
  ADD KEY `id_usuario` (`id_usuario`),
  ADD KEY `id_negocio` (`id_negocio`),
  ADD KEY `id_repartidor` (`id_repartidor`);

--
-- Indices de la tabla `productos`
--
ALTER TABLE `productos`
  ADD PRIMARY KEY (`id_producto`),
  ADD KEY `id_negocio` (`id_negocio`);

--
-- Indices de la tabla `repartidores`
--
ALTER TABLE `repartidores`
  ADD PRIMARY KEY (`id_repartidor`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `uq_usuarios_email` (`email`),
  ADD KEY `fk_usuarios_negocio` (`id_negocio`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  MODIFY `id_detalle` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT de la tabla `negocios`
--
ALTER TABLE `negocios`
  MODIFY `id_negocio` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `pagos`
--
ALTER TABLE `pagos`
  MODIFY `id_pago` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  MODIFY `id_pedido` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=50;

--
-- AUTO_INCREMENT de la tabla `productos`
--
ALTER TABLE `productos`
  MODIFY `id_producto` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT de la tabla `repartidores`
--
ALTER TABLE `repartidores`
  MODIFY `id_repartidor` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuario` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  ADD CONSTRAINT `detalle_pedido_ibfk_1` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`),
  ADD CONSTRAINT `detalle_pedido_ibfk_2` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`);

--
-- Filtros para la tabla `pagos`
--
ALTER TABLE `pagos`
  ADD CONSTRAINT `pagos_ibfk_1` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`);

--
-- Filtros para la tabla `pedidos`
--
ALTER TABLE `pedidos`
  ADD CONSTRAINT `pedidos_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`),
  ADD CONSTRAINT `pedidos_ibfk_2` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`),
  ADD CONSTRAINT `pedidos_ibfk_3` FOREIGN KEY (`id_repartidor`) REFERENCES `repartidores` (`id_repartidor`);

--
-- Filtros para la tabla `productos`
--
ALTER TABLE `productos`
  ADD CONSTRAINT `productos_ibfk_1` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`);

--
-- Filtros para la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD CONSTRAINT `fk_usuarios_negocio` FOREIGN KEY (`id_negocio`) REFERENCES `negocios` (`id_negocio`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
