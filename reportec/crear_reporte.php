<?php
include 'conexion.php';

$descripcion = $_POST['descripcion'];
$id_aula     = $_POST['id_aula'];
$id_tipo     = $_POST['id_tipo'];
$id_usuario  = $_POST['id_usuario'];

$sql = "INSERT INTO incidencia (descripcion, id_aula, id_tipo, id_usuario, datetime)
        VALUES ('$descripcion', '$id_aula', '$id_tipo', '$id_usuario', NOW())";

if ($conn->query($sql) === TRUE) {
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error", "mensaje" => $conn->error]);
}

$conn->close();
?> 