<?php
include 'conexion.php';

// 🔥 VALIDAR QUE LLEGA EL DATO
if (isset($_POST['id_usuario']) && $_POST['id_usuario'] != "") {

    $id = $_POST['id_usuario'];

    $conn->query("DELETE FROM administrador WHERE id_usuario = $id");
    $conn->query("DELETE FROM jefe_departamento WHERE id_usuario = $id");
    $conn->query("DELETE FROM profesor WHERE id_usuario = $id");
    $conn->query("DELETE FROM alumno WHERE id_usuario = $id");

    $conn->query("DELETE FROM usuario WHERE id_usuario = $id");

    echo json_encode([
        "status" => "success",
        "id" => $id
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "mensaje" => "No se recibió id_usuario"
    ]);
}
?>