#!/bin/bash

set -e

cd "$(dirname "$0")/.."
mkdir -p errors

create_page() {
    cat > "errors/$1.html" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>$1 - $2</title>
<style>
body {
    background: #0f172a;
    color: #e2e8f0;
    font-family: Arial, sans-serif;
    text-align: center;
    padding-top: 100px;
}
h1 {
    font-size: 100px;
    color: #38bdf8;
    margin-bottom: 10px;
}
h2 {
    font-size: 30px;
}
p {
    color: #94a3b8;
}
footer {
    margin-top: 60px;
    color: #64748b;
}
</style>
</head>
<body>
<h1>$1</h1>
<h2>$2</h2>
<p>$3</p>
<footer>Secure NGINX Reverse Proxy Project</footer>
</body>
</html>
EOF
}

create_page 401 "Unauthorized" "Valid credentials are required."
create_page 403 "Forbidden" "Your IP address is not authorized."
create_page 404 "Not Found" "The requested resource does not exist."
create_page 429 "Too Many Requests" "Request limit exceeded. Please try again later."
create_page 502 "Bad Gateway" "The backend service is currently unavailable."

echo "All error pages generated successfully."
