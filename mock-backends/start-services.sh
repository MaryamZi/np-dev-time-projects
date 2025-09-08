#!/bin/bash

# Script to start all services for the Customer Experience system

echo "Starting Customer Experience Services..."

# Start Mock Core Backend
echo "Starting Mock Core Backend on port 8080..."
cd mock-core-backend
bal run &
CORE_PID=$!
cd ..

# Start Mock Promotions Service
echo "Starting Mock Promotions Service on port 8081..."
cd mock-promotions-service
bal run &
PROMO_PID=$!
cd ..

# Start Main Customer Experience Backend
echo "Starting Customer Experience Backend on port 9090..."
cd ../backend/customer-experience-backend
bal run --experimental &
MAIN_PID=$!
cd ../..

echo "All services started!"
echo "Mock Core Backend PID: $CORE_PID"
echo "Mock Promotions Service PID: $PROMO_PID"
echo "Main Backend PID: $MAIN_PID"
echo ""
echo "To stop all services, run: kill $CORE_PID $PROMO_PID $MAIN_PID"
echo ""
echo "Test the main service:"
echo "curl \"http://localhost:9090/promotions?customerId=CUST001\""</content>
<parameter name="filePath">/Users/maryamm/Workspace/Natural Programming/dev-time/projects/np-dev-time-projects/mock-backends/start-services.sh
