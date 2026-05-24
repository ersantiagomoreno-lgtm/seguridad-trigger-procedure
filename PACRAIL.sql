CREATE DATABASE parcial_final;
USE parcial_final;

-- Usuarios
CREATE TABLE usuarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100),
    estado ENUM('ACTIVO','BLOQUEADO') DEFAULT 'ACTIVO',
    intentos_fallidos INT DEFAULT 0
);

-- Accesos
CREATE TABLE accesos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuario_id INT,
    resultado ENUM('EXITOSO','FALLIDO'),
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id)
    REFERENCES usuarios(id)
);

-- Auditoria
CREATE TABLE auditoria_bloqueos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    mensaje VARCHAR(200),
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Datos
INSERT INTO usuarios(nombre) VALUES
('Ana'),
('Luis'),
('Carlos');
-- falta crear los usuarios admin,empleado y auditor
CREATE USER 'admin_parcial'@'localhost' IDENTIFIED BY '4321';
CREATE USER 'auditor_parcial'@'localhost' IDENTIFIED BY '54321';
CREATE USER 'empleado_parcial'@'localhost' IDENTIFIED BY '654321';

-- darle permisos al admin a toda la base de dts

-- el primer error es que el empleado no pueded tener todos permisos
GRANT ALL PRIVILEGES ON repasoParcial.* TO 'admin_parcial'@'localhost';

-- empleado cuenta con el permiso de ejecutar procedures y tambien en la tabla productos
GRANT SELECT ON repasoParcial.productos TO 'empleado_parcial'@'localhost';

-- permisos del audir¿tor en tabla auditoria
GRANT SELECT ON repasoParcial.auditoria TO 'auditor_parcial'@'localhost';

-- VER PRIVILEGIOS 
SHOW GRANTS FOR 'admin_parcial'@'localhost';
SHOW GRANTS FOR 'empleado_parcial'@'localhost';
SHOW GRANTS FOR 'auditor_parcial'@'localhost';

DELIMITER //
-- se crreo el procedure de manera acertiva
CREATE DEFINER = 'admin_parcial'@'localhost'
PROCEDURE procesar_acceso(
	IN p_usuario INT,
	IN p_resultado ENUM ('EXITOSO','FALLIDO')
)
SQL SECURITY INVOKER
BEGIN

	DECLARE v_intentos INT;
	DECLARE  v_estado VARCHAR(20);
	
    SELECT intentos_fallidos
    INTO v_intentos
    FROM usuarios;

	 IF p_resultado = 'FALLIDO' THEN

        UPDATE usuarios
        SET intentos_fallidos = intentos_fallidos + 1
        WHERE id = p_usuario;

        SELECT intentos_fallidos, estado
        INTO v_intentos, v_estado
        FROM usuarios
        WHERE id = p_usuario;

      -- NO VALIDA LAS FALLAS
        IF v_intentos >= 3 AND v_estado = 'ACTIVO' THEN
-- EL UPDATE BLKOQEUAFD LOS USUARIOS
            UPDATE usuarios
            SET estado = 'BLOQUEADO'
            WHERE id = p_usuario;

            INSERT INTO auditoria_bloqueos(mensaje)
            VALUES (CONCAT('Usuario ID ', p_usuario, ' bloqueado por intentos fallidos'));

        END IF;

    ELSE
 
        UPDATE usuarios
        SET intentos_fallidos = 0
        WHERE id = p_usuario;
    END IF;

END //

DELIMITER ;

DELIMITER //
-- AUMENTA LOS INTENTOS EXITOSO AUNQUE EL ACCESO SEA EXITOSO
CREATE TRIGGER trg_control_accesos
AFTER INSERT ON accesos
FOR EACH ROW
BEGIN

    IF NEW.resultado = 'FALLIDO' THEN
        UPDATE usuarios
        SET intentos_fallidos = intentos_fallidos + 1
        WHERE id = NEW.usuario_id;
    END IF;
-- NO EXISTE AUDITORIA CUANDO EL USUARIO ES BLOQUEADO
END //
-- FALTABA DELIMIETR ESTABA mal con el end //
DELIMITER ;


/*
devuelve una consulta con multiples filas no debe 
update usuario bloquea usuarios
logica mala
aumenta intentos de usuarios set where id
trigger esta mal en acceso aumenta 
no existe auditoria cuando el usuario es bloqueado
en el procedure despues de la actu cuando insertamos es una correlacionada vimos la propiedad concat
*/