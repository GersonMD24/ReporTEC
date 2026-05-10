<?php
include 'conexion.php';

$sql = "SELECT d.*, u.nombre AS nombre_jefe
        FROM departamento d
        LEFT JOIN usuario u
        ON d.id_jefe = u.id_usuario";

$result = $conn->query($sql);

$data = [];

while($row = $result->fetch_assoc()){
    $data[] = $row;
}

echo json_encode($data);
?>