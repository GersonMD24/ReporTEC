<?php
include 'conexion.php';

$sql = "SELECT id_tipo, nombre FROM tipo_incidencia";
$result = $conn->query($sql);

$tipos = [];
while ($row = $result->fetch_assoc()) {
    $tipos[] = $row;
}

echo json_encode($tipos);
$conn->close();
?>