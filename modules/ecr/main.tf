resource "aws_ecr_repository" "nginx" {
  name                 = "my-nginx-project"
  image_tag_mutability = "MUTABLE" # Permette di caricare versioni aggiornate con lo stesso tag (es. :latest)

  # Scansione automatica per vulnerabilità quando carichi l'immagine
  image_scanning_configuration {
    scan_on_push = true
  }

  # Pulizia: se per il portfolio vuoi cancellare tutto velocemente senza errori
  force_delete = true 
}

output "repository_url" {
  value = aws_ecr_repository.nginx.repository_url
}
