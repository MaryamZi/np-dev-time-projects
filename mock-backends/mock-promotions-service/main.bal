import ballerina/http;
import ballerina/io;

// Mock data for promotions
type Promotion record {
    string id;
    string productId;
    string title;
    string description;
    decimal discountPercentage;
    string validUntil;
};

Promotion[] mockPromotions = [
    {
        id: "PROMO001",
        productId: "PROD001",
        title: "Electronics Discount",
        description: "20% off on all electronics",
        discountPercentage: 20.0,
        validUntil: "2025-12-31"
    },
    {
        id: "PROMO002",
        productId: "PROD002",
        title: "Appliance Special",
        description: "15% off on kitchen appliances",
        discountPercentage: 15.0,
        validUntil: "2025-11-30"
    },
    {
        id: "PROMO003",
        productId: "PROD003",
        title: "Sports Gear Sale",
        description: "25% off on sports equipment",
        discountPercentage: 25.0,
        validUntil: "2025-10-31"
    },
    {
        id: "PROMO004",
        productId: "PROD004",
        title: "Premium Electronics",
        description: "30% off on premium electronics",
        discountPercentage: 30.0,
        validUntil: "2025-12-15"
    }
];

// HTTP service for Mock Promotions Service
service / on new http:Listener(8081) {

    // Get promotions based on loyalty points
    resource function get promotions(http:Request req) returns json|error {
        string? loyaltyStr = req.getQueryParamValue("loyalty");
        if loyaltyStr is () {
            return error("loyalty query parameter is required");
        }

        int|error loyaltyPoints = int:fromString(loyaltyStr);
        if loyaltyPoints is error {
            return error("Invalid loyalty points value: " + loyaltyStr);
        }

        io:println("Mock Promotions Service: Getting promotions for loyalty points: ", loyaltyPoints);

        // Filter promotions based on loyalty points
        // Higher loyalty points get access to more promotions
        Promotion[] applicablePromotions = [];

        if loyaltyPoints >= 50 {
            applicablePromotions.push(mockPromotions[0]); // Electronics discount
        }

        if loyaltyPoints >= 100 {
            applicablePromotions.push(mockPromotions[1]); // Appliance special
        }

        if loyaltyPoints >= 150 {
            applicablePromotions.push(mockPromotions[2]); // Sports gear sale
        }

        if loyaltyPoints >= 250 {
            applicablePromotions.push(mockPromotions[3]); // Premium electronics
        }

        return applicablePromotions.toJson();
    }

    // Health check endpoint
    resource function get health() returns json {
        return {
            status: "healthy",
            serviceName: "mock-promotions-service",
            port: 8081
        };
    }
}
