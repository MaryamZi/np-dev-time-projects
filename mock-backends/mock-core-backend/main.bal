import ballerina/http;
import ballerina/io;

// Mock data for customers
type Customer record {
    string id;
    string name;
    int loyaltyPoints;
};

Customer[] mockCustomers = [
    {
        id: "CUST001",
        name: "John Doe",
        loyaltyPoints: 150
    },
    {
        id: "CUST002",
        name: "Jane Smith",
        loyaltyPoints: 300
    },
    {
        id: "CUST003",
        name: "Bob Johnson",
        loyaltyPoints: 75
    }
];

// Mock data for products
type Product record {
    string id;
    string name;
    string category;
    decimal price;
};

Product[] mockProducts = [
    {
        id: "PROD001",
        name: "Wireless Headphones",
        category: "Electronics",
        price: 99.99
    },
    {
        id: "PROD002",
        name: "Coffee Maker",
        category: "Appliances",
        price: 79.99
    },
    {
        id: "PROD003",
        name: "Running Shoes",
        category: "Sports",
        price: 129.99
    },
    {
        id: "PROD004",
        name: "Smart Watch",
        category: "Electronics",
        price: 199.99
    }
];

// HTTP service for Mock Core Backend
service / on new http:Listener(8080) {

    // Get customer by ID
    resource function get customers/[string customerId]() returns json|error {
        io:println("Mock Core Backend: Getting customer with ID: ", customerId);

        foreach Customer customer in mockCustomers {
            if customer.id == customerId {
                return customer.toJson();
            }
        }

        return error("Customer not found: " + customerId);
    }

    // Get product by ID
    resource function get products/[string productId]() returns json|error {
        io:println("Mock Core Backend: Getting product with ID: ", productId);

        foreach Product product in mockProducts {
            if product.id == productId {
                return product.toJson();
            }
        }

        return error("Product not found: " + productId);
    }

    // Health check endpoint
    resource function get health() returns json {
        return {
            status: "healthy",
            serviceName: "mock-core-backend",
            port: 8080
        };
    }
}
