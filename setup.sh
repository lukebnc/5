#!/bin/bash

# ============================================
#  SOLO LEVELING - Script de Instalación
#  Sistema de Entrenamiento Real
# ============================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Banner
echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║   ███████╗ ██████╗ ██╗      ██████╗                      ║"
echo "║   ██╔════╝██╔═══██╗██║     ██╔═══██╗                     ║"
echo "║   ███████╗██║   ██║██║     ██║   ██║                     ║"
echo "║   ╚════██║██║   ██║██║     ██║   ██║                     ║"
echo "║   ███████║╚██████╔╝███████╗╚██████╔╝                     ║"
echo "║   ╚══════╝ ╚═════╝ ╚══════╝ ╚═════╝                      ║"
echo "║                                                           ║"
echo "║   ██╗     ███████╗██╗   ██╗███████╗██╗     ██╗███╗   ██╗ ║"
echo "║   ██║     ██╔════╝██║   ██║██╔════╝██║     ██║████╗  ██║ ║"
echo "║   ██║     █████╗  ██║   ██║█████╗  ██║     ██║██╔██╗ ██║ ║"
echo "║   ██║     ██╔══╝  ╚██╗ ██╔╝██╔══╝  ██║     ██║██║╚██╗██║ ║"
echo "║   ███████╗███████╗ ╚████╔╝ ███████╗███████╗██║██║ ╚████║ ║"
echo "║   ╚══════╝╚══════╝  ╚═══╝  ╚══════╝╚══════╝╚═╝╚═╝  ╚═══╝ ║"
echo "║                                                           ║"
echo "║           Sistema de Entrenamiento Real                   ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Directorio base
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$BASE_DIR/backend"
FRONTEND_DIR="$BASE_DIR/frontend"

# Variables de configuración (modificables)
MONGO_URL="${MONGO_URL:-mongodb://localhost:27017}"
DB_NAME="${DB_NAME:-solo_leveling_db}"
JWT_SECRET="${JWT_SECRET:-solo-leveling-secret-key-$(date +%s)}"
BACKEND_PORT="${BACKEND_PORT:-8001}"
FRONTEND_PORT="${FRONTEND_PORT:-3000}"

# Funciones de utilidad
print_step() {
    echo -e "\n${CYAN}[PASO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

# Verificar si un comando existe
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# ============================================
#  VERIFICACIÓN DE REQUISITOS
# ============================================
check_requirements() {
    print_step "Verificando requisitos del sistema..."
    
    local missing_deps=()
    
    # Verificar Python
    if command_exists python3; then
        PYTHON_VERSION=$(python3 --version 2>&1 | cut -d' ' -f2)
        print_success "Python encontrado: $PYTHON_VERSION"
    else
        missing_deps+=("python3")
        print_error "Python 3 no encontrado"
    fi
    
    # Verificar pip
    if command_exists pip3 || command_exists pip; then
        print_success "pip encontrado"
    else
        missing_deps+=("pip")
        print_error "pip no encontrado"
    fi
    
    # Verificar Node.js
    if command_exists node; then
        NODE_VERSION=$(node --version)
        print_success "Node.js encontrado: $NODE_VERSION"
    else
        missing_deps+=("nodejs")
        print_error "Node.js no encontrado"
    fi
    
    # Verificar npm/yarn
    if command_exists yarn; then
        YARN_VERSION=$(yarn --version)
        print_success "Yarn encontrado: $YARN_VERSION"
        PACKAGE_MANAGER="yarn"
    elif command_exists npm; then
        NPM_VERSION=$(npm --version)
        print_success "npm encontrado: $NPM_VERSION"
        PACKAGE_MANAGER="npm"
    else
        missing_deps+=("yarn o npm")
        print_error "Yarn/npm no encontrado"
    fi
    
    # Verificar MongoDB
    if command_exists mongod; then
        print_success "MongoDB encontrado"
    else
        print_warning "MongoDB no encontrado localmente"
        print_info "Puedes usar MongoDB Atlas o Docker"
    fi
    
    # Si faltan dependencias críticas
    if [ ${#missing_deps[@]} -gt 0 ]; then
        echo ""
        print_error "Faltan las siguientes dependencias: ${missing_deps[*]}"
        echo ""
        echo -e "${YELLOW}Para instalar en Ubuntu/Debian:${NC}"
        echo "  sudo apt update"
        echo "  sudo apt install python3 python3-pip nodejs npm"
        echo "  npm install -g yarn"
        echo ""
        echo -e "${YELLOW}Para instalar MongoDB:${NC}"
        echo "  # Ver: https://www.mongodb.com/docs/manual/installation/"
        echo "  # O usar Docker: docker run -d -p 27017:27017 mongo"
        echo ""
        
        read -p "¿Deseas continuar de todos modos? (s/N): " continue_anyway
        if [[ ! "$continue_anyway" =~ ^[Ss]$ ]]; then
            exit 1
        fi
    fi
}

# ============================================
#  CONFIGURACIÓN DE VARIABLES DE ENTORNO
# ============================================
setup_environment() {
    print_step "Configurando variables de entorno..."
    
    # Preguntar configuración personalizada
    echo ""
    print_info "Configuración actual:"
    echo "  - MongoDB URL: $MONGO_URL"
    echo "  - Base de datos: $DB_NAME"
    echo "  - Puerto Backend: $BACKEND_PORT"
    echo "  - Puerto Frontend: $FRONTEND_PORT"
    echo ""
    
    read -p "¿Deseas personalizar la configuración? (s/N): " customize
    
    if [[ "$customize" =~ ^[Ss]$ ]]; then
        read -p "MongoDB URL [$MONGO_URL]: " input
        MONGO_URL="${input:-$MONGO_URL}"
        
        read -p "Nombre de base de datos [$DB_NAME]: " input
        DB_NAME="${input:-$DB_NAME}"
        
        read -p "Puerto del Backend [$BACKEND_PORT]: " input
        BACKEND_PORT="${input:-$BACKEND_PORT}"
        
        read -p "Puerto del Frontend [$FRONTEND_PORT]: " input
        FRONTEND_PORT="${input:-$FRONTEND_PORT}"
    fi
    
    # Crear archivo .env del backend
    print_info "Creando $BACKEND_DIR/.env..."
    cat > "$BACKEND_DIR/.env" << EOF
# Solo Leveling - Backend Configuration
MONGO_URL=$MONGO_URL
DB_NAME=$DB_NAME
JWT_SECRET=$JWT_SECRET
CORS_ORIGINS=*
EOF
    print_success "Backend .env creado"
    
    # Crear archivo .env del frontend
    print_info "Creando $FRONTEND_DIR/.env..."
    cat > "$FRONTEND_DIR/.env" << EOF
# Solo Leveling - Frontend Configuration
REACT_APP_BACKEND_URL=http://localhost:$BACKEND_PORT
PORT=$FRONTEND_PORT
EOF
    print_success "Frontend .env creado"
}

# ============================================
#  INSTALACIÓN DE DEPENDENCIAS
# ============================================
install_backend_deps() {
    print_step "Instalando dependencias del backend..."
    
    cd "$BACKEND_DIR"
    
    # Crear entorno virtual si no existe
    if [ ! -d "venv" ]; then
        print_info "Creando entorno virtual de Python..."
        python3 -m venv venv
    fi
    
    # Activar entorno virtual
    source venv/bin/activate
    
    # Actualizar pip
    pip install --upgrade pip
    
    # Instalar dependencias
    if [ -f "requirements.txt" ]; then
        print_info "Instalando paquetes desde requirements.txt..."
        pip install -r requirements.txt
        print_success "Dependencias del backend instaladas"
    else
        print_error "requirements.txt no encontrado"
        exit 1
    fi
    
    deactivate
    cd "$BASE_DIR"
}

install_frontend_deps() {
    print_step "Instalando dependencias del frontend..."
    
    cd "$FRONTEND_DIR"
    
    if [ "$PACKAGE_MANAGER" = "yarn" ]; then
        print_info "Ejecutando yarn install..."
        yarn install
    else
        print_info "Ejecutando npm install..."
        npm install
    fi
    
    print_success "Dependencias del frontend instaladas"
    cd "$BASE_DIR"
}

# ============================================
#  CREAR SCRIPTS DE INICIO
# ============================================
create_start_scripts() {
    print_step "Creando scripts de inicio..."
    
    # Script para iniciar el backend
    cat > "$BASE_DIR/start-backend.sh" << EOF
#!/bin/bash
cd "$BACKEND_DIR"
source venv/bin/activate
echo "🚀 Iniciando servidor backend en puerto $BACKEND_PORT..."
uvicorn server:app --host 0.0.0.0 --port $BACKEND_PORT --reload
EOF
    chmod +x "$BASE_DIR/start-backend.sh"
    print_success "start-backend.sh creado"
    
    # Script para iniciar el frontend
    cat > "$BASE_DIR/start-frontend.sh" << EOF
#!/bin/bash
cd "$FRONTEND_DIR"
echo "🚀 Iniciando servidor frontend en puerto $FRONTEND_PORT..."
$PACKAGE_MANAGER start
EOF
    chmod +x "$BASE_DIR/start-frontend.sh"
    print_success "start-frontend.sh creado"
    
    # Script para iniciar MongoDB (si está instalado localmente)
    cat > "$BASE_DIR/start-mongodb.sh" << EOF
#!/bin/bash
echo "🚀 Iniciando MongoDB..."
if command -v mongod &> /dev/null; then
    mongod --dbpath /var/lib/mongodb --bind_ip_all
else
    echo "MongoDB no está instalado. Opciones:"
    echo "1. Instalar MongoDB localmente"
    echo "2. Usar Docker: docker run -d -p 27017:27017 --name solo-leveling-mongo mongo"
    echo "3. Usar MongoDB Atlas (actualizar MONGO_URL en backend/.env)"
fi
EOF
    chmod +x "$BASE_DIR/start-mongodb.sh"
    print_success "start-mongodb.sh creado"
    
    # Script para iniciar todo junto
    cat > "$BASE_DIR/start-all.sh" << EOF
#!/bin/bash
echo "╔═══════════════════════════════════════╗"
echo "║   SOLO LEVELING - Iniciando Todo      ║"
echo "╚═══════════════════════════════════════╝"

# Función para limpiar al salir
cleanup() {
    echo ""
    echo "Deteniendo servicios..."
    kill \$BACKEND_PID 2>/dev/null
    kill \$FRONTEND_PID 2>/dev/null
    exit 0
}
trap cleanup SIGINT SIGTERM

# Verificar MongoDB
echo "Verificando conexión a MongoDB..."
if ! nc -z localhost 27017 2>/dev/null; then
    echo "⚠️  MongoDB no está corriendo en localhost:27017"
    echo "Por favor, inicia MongoDB primero o configura una URL externa en backend/.env"
    read -p "¿Continuar de todos modos? (s/N): " continue
    if [[ ! "\$continue" =~ ^[Ss]$ ]]; then
        exit 1
    fi
fi

# Iniciar Backend
echo ""
echo "🔧 Iniciando Backend..."
cd "$BACKEND_DIR"
source venv/bin/activate
uvicorn server:app --host 0.0.0.0 --port $BACKEND_PORT --reload &
BACKEND_PID=\$!
cd "$BASE_DIR"

# Esperar un momento
sleep 3

# Iniciar Frontend
echo ""
echo "🎨 Iniciando Frontend..."
cd "$FRONTEND_DIR"
$PACKAGE_MANAGER start &
FRONTEND_PID=\$!
cd "$BASE_DIR"

echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                 🎮 SOLO LEVELING                          ║"
echo "╠═══════════════════════════════════════════════════════════╣"
echo "║                                                           ║"
echo "║  Frontend:  http://localhost:$FRONTEND_PORT                       ║"
echo "║  Backend:   http://localhost:$BACKEND_PORT                        ║"
echo "║  API Docs:  http://localhost:$BACKEND_PORT/docs                   ║"
echo "║                                                           ║"
echo "║  Presiona Ctrl+C para detener todos los servicios         ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# Esperar
wait
EOF
    chmod +x "$BASE_DIR/start-all.sh"
    print_success "start-all.sh creado"
}

# ============================================
#  VERIFICAR INSTALACIÓN
# ============================================
verify_installation() {
    print_step "Verificando instalación..."
    
    local errors=0
    
    # Verificar archivos .env
    if [ -f "$BACKEND_DIR/.env" ]; then
        print_success "Backend .env existe"
    else
        print_error "Backend .env no encontrado"
        errors=$((errors + 1))
    fi
    
    if [ -f "$FRONTEND_DIR/.env" ]; then
        print_success "Frontend .env existe"
    else
        print_error "Frontend .env no encontrado"
        errors=$((errors + 1))
    fi
    
    # Verificar venv del backend
    if [ -d "$BACKEND_DIR/venv" ]; then
        print_success "Entorno virtual del backend creado"
    else
        print_error "Entorno virtual no encontrado"
        errors=$((errors + 1))
    fi
    
    # Verificar node_modules del frontend
    if [ -d "$FRONTEND_DIR/node_modules" ]; then
        print_success "Dependencias del frontend instaladas"
    else
        print_error "node_modules no encontrado"
        errors=$((errors + 1))
    fi
    
    return $errors
}

# ============================================
#  MENÚ PRINCIPAL
# ============================================
show_completion() {
    echo ""
    echo -e "${GREEN}"
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║                                                           ║"
    echo "║          ✅ INSTALACIÓN COMPLETADA                        ║"
    echo "║                                                           ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
    echo -e "${CYAN}Para iniciar la aplicación:${NC}"
    echo ""
    echo "  Opción 1 - Todo junto:"
    echo "    ${GREEN}./start-all.sh${NC}"
    echo ""
    echo "  Opción 2 - Por separado (en diferentes terminales):"
    echo "    Terminal 1: ${GREEN}./start-mongodb.sh${NC}   # Si usas MongoDB local"
    echo "    Terminal 2: ${GREEN}./start-backend.sh${NC}"
    echo "    Terminal 3: ${GREEN}./start-frontend.sh${NC}"
    echo ""
    echo -e "${CYAN}URLs de acceso:${NC}"
    echo "  🎮 Aplicación:    http://localhost:$FRONTEND_PORT"
    echo "  🔧 API Backend:   http://localhost:$BACKEND_PORT"
    echo "  📚 API Docs:      http://localhost:$BACKEND_PORT/docs"
    echo ""
    echo -e "${YELLOW}Nota:${NC} Asegúrate de que MongoDB esté ejecutándose antes de iniciar."
    echo ""
}

# ============================================
#  EJECUCIÓN PRINCIPAL
# ============================================
main() {
    echo ""
    print_info "Iniciando instalación de Solo Leveling..."
    echo ""
    
    # Ejecutar pasos
    check_requirements
    setup_environment
    install_backend_deps
    install_frontend_deps
    create_start_scripts
    
    if verify_installation; then
        show_completion
    else
        echo ""
        print_error "La instalación se completó con algunos errores."
        print_info "Por favor, revisa los mensajes anteriores."
    fi
}

# Ejecutar
main "$@"
