terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# -------- Networks --------
resource "docker_network" "public_net" {
  name = "challenge_public"
}

resource "docker_network" "private_net" {
  name     = "challenge_private"
  internal = true
}

# -------- Volume --------
resource "docker_volume" "pgdata" {
  name = "challenge_pgdata"
}

# -------- Images (build) --------
resource "docker_image" "proxy" {
  name = "challenge/proxy:1.0.0"
  build {
    context = "${path.module}/../proxy"
  }
}

resource "docker_image" "frontend" {
  name = "challenge/frontend:1.0.0"
  build {
    context = "${path.module}/../frontend"
  }
}

resource "docker_image" "backend" {
  name = "challenge/backend:1.0.0"
  build {
    context = "${path.module}/../backend"
  }
}

resource "docker_image" "postgres" {
  name = "postgres:15.8"
}

# -------- Database --------
resource "docker_container" "db" {
  name  = "db"
  image = docker_image.postgres.image_id

  restart = "unless-stopped" # suportado: no/on-failure/always/unless-stopped :contentReference[oaicite:3]{index=3}

  env = [
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}",
    "POSTGRES_DB=${var.db_name}",
  ]

  # Persistência
  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  # Script de init (fornecido no desafio)
  volumes {
    host_path      = abspath("${path.module}/../db/init.sql")
    container_path = "/docker-entrypoint-initdb.d/init.sql"
    read_only      = true
  }

  networks_advanced {
    name = docker_network.private_net.name
  }
}

# -------- Backend --------
resource "docker_container" "backend" {
  name    = "backend"
  image   = docker_image.backend.image_id
  restart = "unless-stopped"

  env = [
    "PORT=3000",
    "DB_HOST=db",
    "DB_PORT=5432",
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${var.db_password}",
    "DB_NAME=${var.db_name}",
  ]

  networks_advanced {
    name = docker_network.private_net.name
  }

  depends_on = [docker_container.db]
}

# -------- Frontend --------
resource "docker_container" "frontend" {
  name    = "frontend"
  image   = docker_image.frontend.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.private_net.name
  }
}

# -------- Reverse Proxy --------
resource "docker_container" "proxy" {
  name    = "proxy"
  image   = docker_image.proxy.image_id
  restart = "unless-stopped"

  ports {
  internal = 80
  external = 8080
  ip       = "0.0.0.0"
  protocol = "tcp"
}

  networks_advanced {
    name = docker_network.public_net.name
  }

  networks_advanced {
    name = docker_network.private_net.name
  }

  depends_on = [
    docker_container.frontend,
    docker_container.backend
  ]
}

