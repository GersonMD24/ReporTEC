<?php
header("Content-Type: application/json");

// Evitar que errores internos de PHP se impriman como texto y rompan el JSON
error_reporting(0); 

$conn = new mysqli("localhost", "root", "", "reportec");

// Verificar conexión
if ($conn->connect_error) {
    echo json_encode(["status" => "error", "message" => "Conexión fallida"]);
    exit();
}

$correo = $_POST['correo'];
$contrasena = $_POST['contrasena'];

// Buscar usuario por correo y contraseña
// Nota: En un proyecto real, usa sentencias preparadas para evitar Inyección SQL
$sql = "SELECT * FROM usuario 
        WHERE correo = '$correo' 
        AND contrasena = '$contrasena'";

$result = $conn->query($sql);

if ($result->num_rows > 0) {
    $user = $result->fetch_assoc();
    $id = $user['id_usuario'];

    // Detectar tipo
    $tipo = "desconocido"; // Valor por defecto

    if ($conn->query("SELECT * FROM administrador WHERE id_usuario = $id")->num_rows > 0) {
        $tipo = "admin";
    } 
    else if ($conn->query("SELECT * FROM jefe_departamento WHERE id_usuario = $id")->num_rows > 0) {
        $tipo = "jefe";
    } 
    else if ($conn->query("SELECT * FROM profesor WHERE id_usuario = $id")->num_rows > 0) {
        $tipo = "profesor";
    } 
    else if ($conn->query("SELECT * FROM alumno WHERE id_usuario = $id")->num_rows > 0) {
        $tipo = "alumno";
    }

    // 🔥 ÚNICO ECHO PARA ÉXITO
    echo json_encode([
        "status" => "success",
        "tipo" => $tipo,
        "id_usuario" => $user['id_usuario'],
        "nombre" => $user['nombre'],
        "correo" => $user['correo']
    ]);

} else {
    // 🔥 ÚNICO ECHO PARA ERROR
    echo json_encode([
        "status" => "error",
        "message" => "Credenciales incorrectas"
    ]);
}

// Cerramos conexión
$conn->close();

// 🔥 EXIT para asegurar que no se imprima nada más después de esto
exit();
?> 