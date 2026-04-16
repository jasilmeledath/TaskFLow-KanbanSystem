#!/bin/bash

# ============================================================
#  TaskManagementSystem - Build & Run Script
#  Usage: ./run.sh
# ============================================================

# ── Config ─────────────────────────────────────────────────
TOMCAT_HOME="/Users/jasilm/eclipse-servers/apache-tomcat-9.0.117"
SERVLET_JAR="$TOMCAT_HOME/lib/servlet-api.jar"
MYSQL_JAR="/Users/jasilm/jdbc connector/mysql-connector-j-9.6.0/mysql-connector-j-9.6.0.jar"
APP_NAME="TaskManagementSystem"
DEPLOY_DIR="$TOMCAT_HOME/webapps/$APP_NAME"
SRC_DIR="src/main/java"
WEBAPP_DIR="src/main/webapp"
BUILD_DIR="build/classes"

# ── Colors ─────────────────────────────────────────────────
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

info()    { echo -e "${CYAN}[INFO]${NC}  $1"; }
success() { echo -e "${GREEN}[OK]${NC}    $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $1"; }

echo ""
echo -e "${CYAN}╔══════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     TaskFlow - Build & Deploy        ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════╝${NC}"
echo ""

# ── Step 1: Stop Tomcat if running ─────────────────────────
info "Stopping Tomcat (if running)..."
"$TOMCAT_HOME/bin/shutdown.sh" 2>/dev/null
sleep 2
# Force kill if still running
pkill -f "apache-tomcat" 2>/dev/null
sleep 1
success "Tomcat stopped"

# ── Step 2: Clean old deployment ───────────────────────────
info "Cleaning old deployment..."
rm -rf "$DEPLOY_DIR"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
success "Cleaned"

# ── Step 3: Compile Java sources ───────────────────────────
info "Compiling Java sources..."

# Collect all .java files
JAVA_FILES=$(find "$SRC_DIR" -name "*.java")

if [ -z "$JAVA_FILES" ]; then
    error "No .java files found in $SRC_DIR"
fi

javac -encoding UTF-8 \
      -cp "$SERVLET_JAR:$MYSQL_JAR" \
      -d "$BUILD_DIR" \
      $JAVA_FILES 2>&1

if [ $? -ne 0 ]; then
    error "Compilation failed. Fix the errors above and try again."
fi
success "Compilation successful"

# ── Step 4: Create deployment structure ────────────────────
info "Deploying to Tomcat webapps..."

# Copy webapp files (JSPs, META-INF, WEB-INF)
cp -r "$WEBAPP_DIR/"* "$DEPLOY_DIR/" 2>/dev/null || mkdir -p "$DEPLOY_DIR"
cp -r "$WEBAPP_DIR/"* "$DEPLOY_DIR/"

# Copy compiled classes into WEB-INF/classes
mkdir -p "$DEPLOY_DIR/WEB-INF/classes"
cp -r "$BUILD_DIR/"* "$DEPLOY_DIR/WEB-INF/classes/"

# Copy MySQL connector into WEB-INF/lib
mkdir -p "$DEPLOY_DIR/WEB-INF/lib"
cp "$MYSQL_JAR" "$DEPLOY_DIR/WEB-INF/lib/"

success "Deployed to $DEPLOY_DIR"

# ── Step 5: Start Tomcat ───────────────────────────────────
info "Starting Tomcat..."
"$TOMCAT_HOME/bin/startup.sh" 2>/dev/null

# Wait for Tomcat to start
echo -n "  Waiting for server"
for i in {1..15}; do
    sleep 1
    echo -n "."
    # Check if port 8080 is up
    if curl -s -o /dev/null -w "%{http_code}" "http://localhost:8080/$APP_NAME/login.jsp" | grep -q "200\|302"; then
        break
    fi
done
echo ""

success "Tomcat started!"
echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  App is running at:                                  ║${NC}"
echo -e "${GREEN}║  http://localhost:8080/TaskManagementSystem/login.jsp ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "  ${CYAN}Login credentials:${NC}"
echo -e "  Manager  →  manager / 1234"
echo -e ""
echo -e "  Tomcat logs: $TOMCAT_HOME/logs/catalina.out"
echo ""
