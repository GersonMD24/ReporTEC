<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

include '../conexion.php';

$sql = "
    SELECT 
        d.nombre,
        COUNT(i.id_incidencia) AS total
    FROM incidencia i
    JOIN tipo_incidencia ti ON i.id_tipo = ti.id_tipo
    JOIN departamento d ON ti.id_departamento = d.id_departamento
    GROUP BY d.id_departamento, d.nombre
    ORDER BY total DESC
    LIMIT 8
";

$result = $conn->query($sql);

if (!$result) {
    echo json_encode([
        "error" => $conn->error
    ]);
    exit;
}

$data = [];

while ($row = $result->fetch_assoc()) {
    $data[] = $row;
}

echo json_encode($data);

$conn->close();

?>