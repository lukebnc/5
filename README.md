# 🎮 Solo Leveling - Sistema de Entrenamiento Real

Una aplicación gamificada de fitness inspirada en el manhwa "Solo Leveling", donde completar entrenamientos te permite subir de nivel, desbloquear sombras y conquistar mazmorras.

## 🚀 Instalación Rápida

### Opción 1: Script Automático (Recomendado)

```bash
# Dar permisos de ejecución
chmod +x setup.sh

# Ejecutar instalador
./setup.sh
```

El script:
- ✅ Verifica requisitos del sistema
- ✅ Configura variables de entorno
- ✅ Instala dependencias de backend y frontend
- ✅ Crea scripts de inicio

### Opción 2: Instalación Manual

#### Requisitos Previos
- Python 3.8+
- Node.js 16+
- MongoDB (local, Docker o Atlas)
- Yarn o npm

#### 1. Configurar MongoDB

**Opción A - Docker (más fácil):**
```bash
docker run -d -p 27017:27017 --name solo-leveling-mongo mongo
```

**Opción B - Instalación local:**
```bash
# Ubuntu/Debian
sudo apt install mongodb
sudo systemctl start mongodb
```

**Opción C - MongoDB Atlas:**
- Crear cuenta en [MongoDB Atlas](https://www.mongodb.com/atlas)
- Crear cluster y obtener connection string

#### 2. Configurar Backend

```bash
cd backend

# Crear archivo .env
cat > .env << EOF
MONGO_URL=mongodb://localhost:27017
DB_NAME=solo_leveling_db
JWT_SECRET=tu-clave-secreta-aqui
CORS_ORIGINS=*
EOF

# Crear entorno virtual
python3 -m venv venv
source venv/bin/activate

# Instalar dependencias
pip install -r requirements.txt

# Iniciar servidor
uvicorn server:app --host 0.0.0.0 --port 8001 --reload
```

#### 3. Configurar Frontend

```bash
cd frontend

# Crear archivo .env
cat > .env << EOF
REACT_APP_BACKEND_URL=http://localhost:8001
PORT=3000
EOF

# Instalar dependencias
yarn install
# o: npm install

# Iniciar servidor
yarn start
# o: npm start
```

## 🎯 Uso

### Iniciar Todos los Servicios

```bash
./start-all.sh
```

### Iniciar Servicios por Separado

```bash
# Terminal 1 - MongoDB (si usas local)
./start-mongodb.sh

# Terminal 2 - Backend
./start-backend.sh

# Terminal 3 - Frontend
./start-frontend.sh
```

### URLs de Acceso

| Servicio | URL |
|----------|-----|
| 🎮 Aplicación | http://localhost:3000 |
| 🔧 API Backend | http://localhost:8001 |
| 📚 Documentación API | http://localhost:8001/docs |

## 🏋️ Características

### Sistema de Entrenamiento
- **Misiones Diarias**: Flexiones, sentadillas, abdominales y correr
- **Progresión Real**: De 10 reps a 100 reps (como Sung Jin-Woo)
- **Cronómetro integrado**: Registra tu tiempo de entrenamiento

### Sistema de Rangos
| Nivel | Rango |
|-------|-------|
| 1-9 | E |
| 10-24 | D |
| 25-39 | C |
| 40-59 | B |
| 60-79 | A |
| 80+ | S |

### Mazmorras y Jefes
- 20+ mazmorras con dificultad progresiva
- 7 jefes épicos (incluyendo Igris, Beru y Antares)
- Recompensas de EXP, oro y sombras

### Ejército de Sombras
- 18 sombras coleccionables
- Raridades: Común → Divino
- Bonificaciones de estadísticas permanentes

### Sistema de Gremios
- Crea o únete a gremios
- Compite en rankings

## 🛠️ Tecnologías

- **Frontend**: React, Tailwind CSS, Shadcn/UI
- **Backend**: FastAPI, Python
- **Base de Datos**: MongoDB
- **Autenticación**: JWT

## 📁 Estructura del Proyecto

```
solo-leveling/
├── backend/
│   ├── server.py          # API FastAPI
│   ├── requirements.txt   # Dependencias Python
│   └── .env               # Variables de entorno
├── frontend/
│   ├── src/
│   │   ├── App.js         # Componente principal
│   │   └── components/    # Componentes UI
│   ├── package.json       # Dependencias Node
│   └── .env               # Variables de entorno
├── setup.sh               # Script de instalación
├── start-all.sh           # Iniciar todos los servicios
├── start-backend.sh       # Iniciar solo backend
├── start-frontend.sh      # Iniciar solo frontend
└── start-mongodb.sh       # Iniciar MongoDB local
```

## 🔧 Solución de Problemas

### Error de conexión a MongoDB
```bash
# Verificar que MongoDB esté corriendo
sudo systemctl status mongodb
# o
docker ps | grep mongo
```

### Error "MONGO_URL not found"
```bash
# Verificar que existe el archivo .env
cat backend/.env

# Recrear si es necesario
echo "MONGO_URL=mongodb://localhost:27017" > backend/.env
echo "DB_NAME=solo_leveling_db" >> backend/.env
```

### Puerto en uso
```bash
# Cambiar puertos en los archivos .env
# backend/.env -> cambiar puerto en uvicorn
# frontend/.env -> PORT=3001
```

### Dependencias faltantes
```bash
# Backend
cd backend && source venv/bin/activate && pip install -r requirements.txt

# Frontend
cd frontend && yarn install
```

## 📝 Variables de Entorno

### Backend (`backend/.env`)
| Variable | Descripción | Ejemplo |
|----------|-------------|---------|
| MONGO_URL | URL de conexión a MongoDB | mongodb://localhost:27017 |
| DB_NAME | Nombre de la base de datos | solo_leveling_db |
| JWT_SECRET | Clave secreta para tokens | mi-clave-secreta |
| CORS_ORIGINS | Orígenes permitidos | * |

### Frontend (`frontend/.env`)
| Variable | Descripción | Ejemplo |
|----------|-------------|---------|
| REACT_APP_BACKEND_URL | URL del backend | http://localhost:8001 |
| PORT | Puerto del frontend | 3000 |

## 🤝 Contribuir

1. Fork el repositorio
2. Crea una rama (`git checkout -b feature/nueva-caracteristica`)
3. Commit cambios (`git commit -m 'Añadir nueva característica'`)
4. Push a la rama (`git push origin feature/nueva-caracteristica`)
5. Abre un Pull Request

## 📜 Licencia

MIT License - Siéntete libre de usar y modificar.

---

**¡Sube de nivel con cada entrenamiento!** 💪
