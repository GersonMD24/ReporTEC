<?php
$conn = new mysqli("localhost", "root", "", "reportec");

if ($conn->connect_error) {
    die("Error de conexión");
}
?>