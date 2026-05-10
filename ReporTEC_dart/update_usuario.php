<?php
include 'conexion.php';

$id = $_POST['id_usuario'];
$nombre = $_POST['nombre'];
$correo = $_POST['correo'];
$contrasena = $_POST['contrasena'];
$tipo = $_POST['tipo'];

$conn->query("UPDATE usuario 
SET nombre='$nombre', correo='$correo', contrasena='$contrasena'
WHERE id_usuario=$id");

// limpiar tipos anteriores
$conn->query("DELETE FROM administrador WHERE id_usuario = $id");
$conn->query("DELETE FROM jefe_departamento WHERE id_usuario = $id");
$conn->query("DELETE FROM profesor WHERE id_usuario = $id");
$conn->query("DELETE FROM alumno WHERE id_usuario = $id");

// insertar nuevo tipo
if($tipo == "admin"){
    $conn->query("INSERT INTO administrador (id_usuario) VALUES ($id)");
}
else if($tipo == "jefe"){
    $conn->query("INSERT INTO jefe_departamento (id_usuario) VALUES ($id)");
}
else if($tipo == "profesor"){
    $conn->query("INSERT INTO profesor (id_usuario) VALUES ($id)");
}
else if($tipo == "alumno"){
    $conn->query("INSERT INTO alumno (id_usuario) VALUES ($id)");
}

echo json_encode(["status"=>"success"]);
?>