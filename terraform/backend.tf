resource "kubernetes_deployment" "backend" {
  metadata {
    name = "notes-api"
    labels = {
      app = "notes-api"
    }
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "notes-api"
      }
    }
    template {
      metadata {
        labels = {
          app = "notes-api"
        }
      }
      spec {
        container {
          # 👇 CHANGE THIS to your Docker Hub username
          image = "helva/notes-api:v1" 
          name  = "notes-api"
          image_pull_policy = "Always"
          
          port {
            container_port = 5000
          }

          # Environment Variables to connect to Postgres
          env {
            name  = "DB_HOST"
            value = "notes-db" # Matches the Postgres Service name
          }
          env {
            name  = "DB_NAME"
            value = "notesdb"
          }
          env {
            name  = "DB_USER"
            value = "postgres"
          }
          env {
            name  = "DB_PASSWORD"
            value = "password"
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "backend_service" {
  metadata {
    name = "notes-api"
  }
  spec {
    selector = {
      app = "notes-api"
    }
    port {
      port        = 5000
      target_port = 5000
    }
  }
}