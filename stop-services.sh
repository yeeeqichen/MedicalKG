#!/bin/bash

# Stop all services for Medical Knowledge Graph

echo "Stopping Medical Knowledge Graph Services..."
echo ""

# Stop containers
docker stop medicalkg-mongodb 2>/dev/null || true
docker stop medicalkg-neo4j 2>/dev/null || true
docker stop medicalkg-splash 2>/dev/null || true

# Remove containers
docker rm medicalkg-mongodb 2>/dev/null || true
docker rm medicalkg-neo4j 2>/dev/null || true
docker rm medicalkg-splash 2>/dev/null || true

echo "All services stopped."
echo ""
echo "To remove all data, run:"
echo "  rm -rf ./data"
echo ""
