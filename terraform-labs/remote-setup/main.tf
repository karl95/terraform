terraform {
required_providers {
null = {
source = "hashicorp/null"
version = "~> 3.2"
}
}
}

# ==========================================================
# MUUTUJAD
# ==========================================================

variable "target_host" {
description = "Ubuntu serveri IP"
type = string
default = "10.0.22.104"
}

variable "ssh_user" {
description = "SSH kasutaja"
type = string
default = "kasutaja"
}

variable "ssh_private_key" {
description = "SSH privaatvõti"
type = string
default = "~/.ssh/id_ed25519"
}

# ==========================================================
# NGINX DEPLOY
# ==========================================================

resource "null_resource" "nginx_setup" {

triggers = {
version = "1"
}

connection {
type = "ssh"
host = var.target_host
user = var.ssh_user
private_key = file(pathexpand(var.ssh_private_key))
timeout = "5m"
}

provisioner "remote-exec" {

inline = [

"echo 'Updating packages...'",
"apt-get update -y",

"echo 'Installing nginx...'",
"apt-get install -y nginx",

"echo 'Creating webpage...'",

<<EOF
cat > /var/www/html/index.html <<HTML
<html>
<head>
<title>Terraform Deploy</title>
</head>
<body style="font-family:Arial;text-align:center;padding:50px;">
<h1>Deployed by Terraform</h1>
<p>Server: $(hostname)</p>
<p>Time: $(date)</p>
</body>
</html>
HTML
EOF
,

"echo 'Starting nginx...'",
"systemctl enable nginx",
"systemctl restart nginx",

"echo 'Testing site...'",
"curl -s http://localhost | grep Terraform",

"echo 'Deploy finished'"
]
}
}

# ==========================================================
# OUTPUT
# ==========================================================

output "web_url" {
value = "http://${var.target_host}"
}

output "ssh_command" {
value = "ssh ${var.ssh_user}@${var.target_host}"
}