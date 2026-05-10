<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

include '../conexion.php';

$totalQuery = $conn->query("
    SELECT COUNT(*) AS total
    FROM incidencia
");

$resueltasQuery = $conn->query("
    SELECT COUNT(DISTINCT id_incidencia) AS total
    FROM estatus
    WHERE estado IN (
        'Resuelto',
        'Cerrado',
        'resuelto',
        'cerrado'
    )
");

if (!$totalQuery || !$resueltasQuery) {
    echo json_encode([
        "error" => $conn->error
    ]);
    exit;
}

$total = $totalQuery->fetch_assoc()['total'];

$resueltas = $resueltasQuery
    ->fetch_assoc()['total'];

echo json_encode([
    "total" => (int)$total,
    "resueltas" => (int)$resueltas
]);

$conn->close();

?>