<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

include '../conexion.php';

$sql = "
    SELECT 
        a.edificio,
        COUNT(i.id_incidencia) AS total
    FROM incidencia i
    JOIN aula a ON i.id_aula = a.id_aula
    GROUP BY a.edificio
    ORDER BY total DESC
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