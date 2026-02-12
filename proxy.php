<?php
// proxy.php - Simple Proxy for Polymarket API to bypass CORS
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *'); // Allow all origins (or limit to your domain)

// Polymarket Gamma API Endpoint
$url = 'https://gamma-api.polymarket.com/events?limit=20&closed=false';

// Initialize cURL
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $url);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_FOLLOWLOCATION, true);
curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false); // Simplify for now
curl_setopt($ch, CURLOPT_USERAGENT, 'Mozilla/5.0 (ProjectHound/1.0)');

// Execute
$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);

if ($httpCode != 200 || !$response) {
    http_response_code(502);
    echo json_encode(['error' => 'Upstream API failed', 'code' => $httpCode]);
} else {
    echo $response;
}

curl_close($ch);
?>