# Mock Backends

This directory contains mock implementations of the external services required by the Customer Experience Backend.

## Services

### Mock Core Backend
- **Port**: 8080
- **Endpoints**:
  - `GET /customers/{customerId}` - Returns customer information including loyalty points
  - `GET /products/{productId}` - Returns product details
  - `GET /health` - Health check endpoint

**Sample Customers:**
- CUST001: John Doe (150 loyalty points)
- CUST002: Jane Smith (300 loyalty points)
- CUST003: Bob Johnson (75 loyalty points)

**Sample Products:**
- PROD001: Wireless Headphones ($99.99)
- PROD002: Coffee Maker ($79.99)
- PROD003: Running Shoes ($129.99)
- PROD004: Smart Watch ($199.99)

### Mock Promotions Service
- **Port**: 8081
- **Endpoints**:
  - `GET /promotions?loyalty={points}` - Returns applicable promotions based on loyalty points
  - `GET /health` - Health check endpoint

**Promotion Rules:**
- 50+ points: Electronics discount (20% off)
- 100+ points: Appliance special (15% off)
- 150+ points: Sports gear sale (25% off)
- 250+ points: Premium electronics (30% off)

## Running the Mock Services

### Start Mock Core Backend
```bash
cd mock-core-backend
bal run
```

### Start Mock Promotions Service
```bash
cd mock-promotions-service
bal run
```

### Test the Services
```bash
# Test core backend
curl http://localhost:8080/customers/CUST001
curl http://localhost:8080/products/PROD001

# Test promotions service
curl "http://localhost:8081/promotions?loyalty=150"
```

## Integration with Main Service

The main Customer Experience Backend service expects these mock services to be running on:
- Core Backend: http://localhost:8080
- Promotions Service: http://localhost:8081

Make sure both mock services are running before starting the main service.</content>
<parameter name="filePath">/Users/maryamm/Workspace/Natural Programming/dev-time/projects/np-dev-time-projects/mock-backends/README.md
