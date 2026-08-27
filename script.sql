CREATE TABLE IF NOT EXISTS categorias(
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS autores(
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    nacionalidad VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS editoriales(
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS libros(
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(50) NOT NULL,
    editorial INT NOT NULL,
    categoria_id INT,
    isbn VARCHAR(17) NOT NULL UNIQUE,
    precio DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL,
    fecha_publicacion DATE NOT NULL,
    FOREIGN KEY (editorial) REFERENCES editoriales(id),
    FOREIGN KEY (categoria_id) REFERENCES categorias(id)
);

CREATE TABLE IF NOT EXISTS libros_autores(
    libro_id INT,
    autor_id INT,
    PRIMARY KEY (libro_id, autor_id),
    FOREIGN KEY (libro_id) REFERENCES libros(id),
    FOREIGN KEY (autor_id) REFERENCES autores(id)
);

CREATE TABLE IF NOT EXISTS clientes(
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    correo_electronico VARCHAR(50) NOT NULL UNIQUE,
    telefono VARCHAR(15) NOT NULL,
    direccion VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS estados_pedidos(
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS metodos_pago(
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS pedidos(
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado_id INT,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    FOREIGN KEY (estado_id) REFERENCES estados_pedidos(id)
);

CREATE TABLE IF NOT EXISTS pedidos_libros(
    pedido_id INT,
    libro_id INT,
    cantidad INT NOT NULL,
    PRIMARY KEY (pedido_id, libro_id),
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id),
    FOREIGN KEY (libro_id) REFERENCES libros(id)
);

CREATE TABLE IF NOT EXISTS transacciones(
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT,
    total DECIMAL(10, 2) NOT NULL,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tipo_pago_id INT,
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id),
    FOREIGN KEY (tipo_pago_id) REFERENCES metodos_pago(id)
);

DELIMITER $$

CREATE TRIGGER IF NOT EXISTS actualizar_stock
AFTER INSERT ON pedidos_libros
FOR EACH ROW
BEGIN
    UPDATE libros
    SET stock = stock - NEW.cantidad
    WHERE id = NEW.libro_id;
END$$

DELIMITER ;


-- DROP TABLE IF EXISTS transacciones;
-- DROP TABLE IF EXISTS pedidos_libros;
-- DROP TABLE IF EXISTS pedidos;
-- DROP TABLE IF EXISTS libros_autores;
-- DROP TABLE IF EXISTS libros;
-- DROP TABLE IF EXISTS metodos_pago;
-- DROP TABLE IF EXISTS estados_pedidos;
-- DROP TABLE IF EXISTS clientes;
-- DROP TABLE IF EXISTS editoriales;
-- DROP TABLE IF EXISTS categorias;
-- DROP TABLE IF EXISTS autores;