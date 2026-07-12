#!/bin/bash

# Start all required services for Medical Knowledge Graph

set -e

echo "Starting Medical Knowledge Graph Services..."
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# Create data directories if they don't exist
mkdir -p ./data/mongodb
mkdir -p ./data/neo4j

# Start MongoDB
print_status "Starting MongoDB..."
docker run -d \
  --name medicalkg-mongodb \
  -p 27017:27017 \
  -v "$(pwd)/data/mongodb:/data/db" \
  mongo:latest > /dev/null 2>&1 || true
echo "  MongoDB: mongodb://localhost:27017"

# Start Neo4j
print_status "Starting Neo4j..."
docker run -d \
  --name medicalkg-neo4j \
  -p 7474:7474 \
  -p 7687:7687 \
  -v "$(pwd)/data/neo4j:/data" \
  -e NEO4J_AUTH=neo4j/neo4jpass123 \
  neo4j:3.5 > /dev/null 2>&1 || true
echo "  Neo4j: http://localhost:7474"
echo "  Neo4j Bolt: bolt://localhost:7687"
echo "  Default credentials: neo4j / neo4jpass123"

# Start Splash
print_status "Starting Splash..."
docker run -d \
  --name medicalkg-splash \
  -p 8050:8050 \
  scrapinghub/splash > /dev/null 2>&1 || true
echo "  Splash: http://localhost:8050"

echo ""
print_warning "Waiting for services to start (30 seconds)..."
sleep 30

echo ""
echo "========================================"
echo "All services started!"
echo "========================================"
echo ""
echo "Service Status:"
echo ""

# Check MongoDB
if curl -s http://localhost:27017 > /dev/null 2>&1 || nc -z localhost 27017 > /dev/null 2>&1; then
    print_status "MongoDB is running"
else
    print_warning "MongoDB may still be starting..."
fi

# Check Neo4j
if curl -s http://localhost:7474 > /dev/null 2>&1; then
    print_status "Neo4j is running"
else
    print_warning "Neo4j may still be starting..."
fi

# Check Splash
if curl -s http://localhost:8050 > /dev/null 2>&1; then
    print_status "Splash is running"
else
    print_warning "Splash may still be starting..."
fi

echo ""
echo "You can now run:"
echo "  ${YELLOW}python3 run.py${NC}"
echo ""
