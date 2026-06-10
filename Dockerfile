# Imagen única que sirve el frontend compilado y el backend FastAPI (un solo origen).
# Etapa 1: compilar el frontend (Vite) apuntando al mismo origen (rutas relativas).
FROM node:20-slim AS frontend
WORKDIR /fe
COPY frontend/package.json frontend/package-lock.json* ./
RUN npm install
COPY frontend/ ./
ENV VITE_API_URL=""
RUN npm run build

# Etapa 2: backend FastAPI + frontend estático.
FROM python:3.11-slim
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
 && rm -rf /var/lib/apt/lists/*

COPY backend/pyproject.toml backend/README.md* ./
RUN pip install --no-cache-dir hatchling
COPY backend/app ./app
RUN pip install --no-cache-dir .

# Frontend compilado servido por el backend.
COPY --from=frontend /fe/dist ./frontend/dist
ENV FRONTEND_DIST=/app/frontend/dist

# Carpeta de datos persistentes (montar volumen aquí).
RUN mkdir -p data

EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
