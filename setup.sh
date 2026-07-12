#!/bin/bash

# Medical Knowledge Graph - Automated Setup Script
# This script automates the setup of MongoDB, Neo4j, and Python dependencies

set -e

echo "========================================"
echo "Medical Knowledge Graph - Setup Script"
echo "========================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    echo "Visit: http://get.daocloud.io/#install-docker-for-mac-windows"
    exit 1
fi
print_status "Docker is installed"

# Check if Python 3 is installed
if ! command -v python3 &> /dev/null; then
    print_error "Python 3 is not installed. Please install Python 3.7 or higher."
    exit 1
fi
print_status "Python 3 is installed"

# Install Python dependencies
print_status "Installing Python dependencies..."
pip install -r requirements.txt
print_status "Python dependencies installed"

# Create directories for MongoDB and Neo4j data
mkdir -p ./data/mongodb
mkdir -p ./data/neo4j
print_status "Data directories created"

# Pull Splash Docker image
print_status "Pulling Splash Docker image..."
docker pull scrapinghub/splash
print_status "Splash Docker image pulled"

echo ""
echo "========================================"
echo "Setup Complete!"
echo "========================================"
echo ""
echo "Next steps:"
echo ""
echo "1. Start MongoDB:"
echo "   ${YELLOW}./start-services.sh${NC}"
echo ""
echo "2. Wait for all services to start (about 30 seconds)"
echo ""
echo "3. Run the crawler:"
echo "   ${YELLOW}python3 run.py${NC}"
echo ""
echo "4. Build the knowledge graph:"
echo "   ${YELLOW}python3 create_KG.py --neo4j_name neo4j --neo4j_password <your-neo4j-password>${NC}"
echo ""
echo "5. View the graph at:"
echo "   ${YELLOW}http://localhost:7474${NC}"
echo ""
