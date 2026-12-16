# infra_prog_exos2

Projet DevSecOps : déploiement continu d'une application Flask sur Kubernetes (EKS)
avec GitHub Actions et Argo CD.

## Application

Petite application Flask (`app/app.py`) exposant :

| Route | Réponse |
|---|---|
| `/` | `{"message": "Hello from Flask", "version": "<APP_VERSION>"}` |
| `/healthz` | `{"status": "ok"}` |
| `/version` | `{"version": "<APP_VERSION>"}` |

Tests et contrôles en local :

```
pip install -r app/requirements-dev.txt
pytest app --cov=app --cov-report=term
ruff check app
flask --app app/app run
```

## Image Docker

Build multi-stage : un `builder` (python:3.11-slim) installe les dépendances avec
`pip install --target`, puis l'image finale `gcr.io/distroless/python3-debian12:nonroot`
ne contient que Python, les dépendances et le code. Pas de shell, pas de root.
Le serveur est gunicorn, sur le port 8080. La version est passée au build :

```
docker build -t flask-demo --build-arg APP_VERSION=local .
docker run --rm -p 8080:8080 flask-demo
```

### Taille de l'image

| Image | Taille |
|---|---|
| `flask-demo` (distroless, multi-stage) | 90,5 Mo |
| `python:3.11-slim` | 189 Mo |
