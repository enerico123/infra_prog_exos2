# ---------- Étape 1 : builder ----------
# Image avec pip, utilisée uniquement pour installer les dépendances.
# Python 3.11 = même version que l'image distroless Debian 12 finale.
FROM python:3.11-slim AS builder

WORKDIR /build

# On copie d'abord requirements.txt seul : tant qu'il ne change pas,
# Docker réutilise le cache et ne réinstalle pas les paquets.
COPY app/requirements.txt .

# --target : installe les paquets dans un dossier précis (/deps)
# au lieu de l'installation système, pour pouvoir le copier ensuite.
RUN pip install --no-cache-dir --target=/deps -r requirements.txt


# ---------- Étape 2 : image finale ----------
# Distroless : pas de shell, pas de pip, pas d'apt. Tag "nonroot" :
# le processus tourne avec un utilisateur non privilégié (pas root).
FROM gcr.io/distroless/python3-debian12:nonroot

WORKDIR /app

# On ne récupère du builder que les paquets installés (pas pip, pas les outils de build).
COPY --from=builder /deps /deps

# Le code de l'application (pas les tests, voir .dockerignore).
COPY app/app.py .

# ARG = valeur fournie au build (--build-arg APP_VERSION=...), valeur par défaut "dev".
# ENV la rend disponible au runtime : c'est ce que lit os.getenv("APP_VERSION").
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

# Python ne trouve les paquets de --target que si PYTHONPATH pointe dessus.
ENV PYTHONPATH=/deps

# Documentation : l'application écoute sur 8080 (ne publie pas le port).
EXPOSE 8080

# Forme "liste JSON" (exec form) : obligatoire sans shell.
# gunicorn app:app = module app.py, objet Flask "app".
ENTRYPOINT ["/usr/bin/python3", "-m", "gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
