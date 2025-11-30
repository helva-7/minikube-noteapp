# --- DOOR #1: For the API (with rewrite) ---
resource "kubernetes_ingress_v1" "api_ingress" {
  metadata {
    name = "notes-ingress-api"
    annotations = {
      # This removes "/api" from the URL before sending it to Python
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
      "nginx.ingress.kubernetes.io/use-regex"      = "true"
    }
  }

  spec {
    ingress_class_name = "nginx"
    rule {
      host = var.ingress_host
      http {
        path {
          path      = "/api(/|$)(.*)"
          path_type = "ImplementationSpecific"
          backend {
            service {
              name = "notes-api"
              port {
                number = 5000
              }
            }
          }
        }
      }
    }
  }
}

# --- DOOR #2: For the Frontend (Simple Hosting, No rewrite for frontend) ---
resource "kubernetes_ingress_v1" "frontend_ingress" {
  metadata {
    name = "notes-ingress-frontend"
  }

  spec {
    ingress_class_name = "nginx"
    rule {
      host = var.ingress_host
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "notes-frontend"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }
}