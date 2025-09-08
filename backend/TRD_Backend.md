# Technical Requirements Document - Backend

## Overview
This document specifies the technical requirements for implementing the backend component of the Customer Experience Service. The backend will be a REST API service built using Ballerina, integrating with external services for customer data, promotions, product details, LLM analysis, database storage, and email notifications.

## Architecture
- **Type**: Microservice architecture.
- **Deployment**: Containerized (e.g., Docker) for easy deployment in cloud environments.
- **Communication**: RESTful APIs for internal and external integrations.
- **Data Flow**:
  - Promotions: Client → Backend → Core Backend (customers) → Promotions Service → Core Backend (products) → Client
  - Feedback: Client → Backend → LLM Service → Database → Email Service (if negative)

## Technologies and Tools
- **Programming Language**: Ballerina (as indicated by the provided type definitions).
- **Framework**: Ballerina HTTP module for REST API.
- **Database**: Relational database (e.g., MySQL or PostgreSQL) for feedback storage. Table: `feedback` with columns: `order_id`, `feedback`, `sentiment`, `categories`, `products`.
- **LLM Integration**: API call to an LLM service (e.g., OpenAI GPT) for feedback analysis.
- **Email Service**: SMTP or cloud email service (e.g., SendGrid) for notifications.
- **External Services**:
  - Core Backend: REST API for customers and products.
  - Promotions Service: As per provided OpenAPI spec.
- **Build and Deployment**: Ballerina build tools, Docker for containerization.
- **Version Control**: Git.

## API Specifications
### Promotions Endpoint
- **Method**: GET
- **Path**: `/promotions`
- **Query Parameters**:
  - `customerId`: string (required)
- **Responses**:
  - 200: JSON array of promotions
  - 400: Bad Request (invalid customerId)
  - 500: Internal Server Error
- **Integration Calls**:
  - GET `/customers/{customerId}` (core backend)
  - GET `/promotions?loyalty={points}` (promotions service)
  - GET `/products/{productId}` (core backend, for each promotion)

### Feedback Endpoint
- **Method**: POST
- **Path**: `/feedback`
- **Request Body**: JSON
  ```json
  {
    "orderId": "string",
    "feedback": "string"
  }
  ```
- **Responses**:
  - 200: Success
  - 400: Bad Request (invalid payload)
  - 500: Internal Server Error
- **Integration Calls**:
  - LLM API for analysis
  - Database INSERT
  - Email send (conditional)

## Data Models
- **FeedbackAnalysis** (Ballerina record):
  ```ballerina
  type FeedbackAnalysis record {|
      Sentiment sentiment;
      string categories;
      string products;
  |};
  ```
- **Sentiment**: Enum (e.g., POSITIVE, NEGATIVE, NEUTRAL)
- **Promotion Response**: As per provided JSON schema.
- **Customer Response**: As per provided JSON.
- **Product Response**: XML as provided.

## Security
- API authentication (e.g., API keys or OAuth for external calls).
- Input sanitization to prevent SQL injection and XSS.
- HTTPS for all communications.
- Secure storage of API keys and credentials.

## Performance and Scalability
- Asynchronous processing for LLM calls and email sending.
- Caching for product details if possible.
- Load balancing for high traffic.

## Testing
- Unit tests for business logic.
- Integration tests for external service calls.
- Load testing for performance benchmarks.

## Deployment and Monitoring
- CI/CD pipeline for automated builds and deployments.
- Logging for API requests, errors, and integrations.
- Monitoring with tools like Prometheus and Grafana.

## Assumptions
- Ballerina runtime is available in the deployment environment.
- External services are stable and have SLAs.
- Database schema is pre-created.
