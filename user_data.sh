#!/bin/bash
# Bootstraps the web server on first boot.
# Rendered by Terraform templatefile(): ${project_name} and ${environment} are filled in at plan time.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y apache2
systemctl enable --now apache2

cat > /var/www/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${project_name} (${environment})</title>
  <style>
    body { font-family: Segoe UI, Arial, sans-serif; background: #0b1f33; color: #ffffff; display: grid; place-items: center; min-height: 100vh; margin: 0; }
    .card { text-align: center; padding: 40px 56px; border-radius: 12px; background: #0e3a5c; }
    .tag { display: inline-block; margin-top: 12px; padding: 4px 12px; border-radius: 999px; background: #41d1c4; color: #0b1f33; font-weight: 600; }
  </style>
</head>
<body>
  <div class="card">
    <h1>${project_name}</h1>
    <p>Deployed with Terraform on AWS EC2 · Ubuntu 24.04 · Apache</p>
    <span class="tag">${environment}</span>
  </div>
</body>
</html>
HTML
