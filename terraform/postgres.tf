resource "kubernetes_persistent_volume_claim" "postgres_pvc" {
  metadata {
    name = "postgres-pvc"
  }
  spec {
    access_modes = ["ReadWriteOnce"]
    resources {
      requests = {
        storage = "1Gi"
      }
    }
  }
}

# 2. The Deployment (The actual Pod)
resource "kubernetes_deployment" "postgres" {
  metadata {
    name = "notes-db"
    labels = {
      app = "notes-db"
    }
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "notes-db"
      }
    }
    template {
      metadata {
        labels = {
          app = "notes-db"
        }
      }
      spec {
        container {
          image = "postgres:13"
          name  = "postgres"
          env {
            name  = "POSTGRES_DB"
            value = "notesdb"
          }
          env {
            name  = "POSTGRES_USER"
            value = "postgres"
          }
          env {
            name  = "POSTGRES_PASSWORD"
            value = "password"
          }
          volume_mount {
            name       = "db-data"
            mount_path = "/var/lib/postgresql/data"
          }
        }
        volume {
          name = "db-data"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim.postgres_pvc.metadata.0.name
          }
        }
      }
    }
  }
}

# 3. The Service (Stable Internal IP)
resource "kubernetes_service" "postgres_service" {
  metadata {
    name = "notes-db"
  }
  spec {
    selector = {
      app = "notes-db"
    }
    port {
      port        = 5432
      target_port = 5432
    }
  }
}