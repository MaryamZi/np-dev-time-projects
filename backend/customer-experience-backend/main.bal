import ballerina/http;
import ballerina/io;
import ballerina/ai;
import ballerinax/googleapis.gmail as gmail;
import ballerinax/mysql;
import ballerina/sql;

// Configurable variables for Gmail
configurable string gmailClientId = ?;
configurable string gmailClientSecret = ?;
configurable string gmailRefreshToken = ?;
configurable string supportEmail = ?;

// Configurable variables for MySQL
configurable string dbHost = ?;
configurable int dbPort = ?;
configurable string dbName = ?;
configurable string dbUsername = ?;
configurable string dbPassword = ?;

// Data models
type Customer record {
    string id;
    string name;
    int loyaltyPoints;
};

type Promotion record {
    string id;
    string productId;
    string title;
    string description;
    decimal discountPercentage;
    string validUntil;
};

type Product record {
    string id;
    string name;
    string category;
    decimal price;
};

type PromotionWithProduct record {
    *Promotion;
    Product product;
};

type Feedback record {
    string orderId;
    string feedback;
};

type Sentiment "POSITIVE"|"NEGATIVE"|"NEUTRAL";

type FeedbackAnalysis record {|
    Sentiment sentiment;
    string categories;
    string products;
|};

// HTTP clients for external services
http:Client coreBackendClient = check new ("http://localhost:8080"); // Core backend URL
http:Client promotionsServiceClient = check new ("http://localhost:8081"); // Promotions service URL

// Gmail client for sending feedback notifications
gmail:Client gmailClient = check new ({
    auth: {
        clientId: gmailClientId,
        clientSecret: gmailClientSecret,
        refreshToken: gmailRefreshToken
    }
});

// MySQL client for database operations
mysql:Client dbClient = check new (dbHost, dbUsername, dbPassword, dbName, dbPort);

// AI model provider for natural expressions
final ai:ModelProvider model = check ai:getDefaultModelProvider();

// Initialize database
function initDatabase() returns error? {
    sql:ParameterizedQuery createTableQuery = `
        CREATE TABLE IF NOT EXISTS feedback (
            id INT AUTO_INCREMENT PRIMARY KEY,
            order_id VARCHAR(255) NOT NULL,
            feedback_text TEXT NOT NULL,
            sentiment ENUM('POSITIVE', 'NEGATIVE', 'NEUTRAL') NOT NULL,
            categories TEXT,
            products TEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    `;
    sql:ExecutionResult|error result = dbClient->execute(createTableQuery);
    if result is error {
        return result;
    }
}

// HTTP service
service / on new http:Listener(9090) {

    // CORS preflight handler
    resource function options .(http:Request req) returns http:Response {
        http:Response response = new;
        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Content-Type");
        return response;
    }

    // Promotions endpoint
    resource function get promotions(http:Request req) returns http:Response|error {
        // Extract customerId from query parameters
        string? customerId = req.getQueryParamValue("customerId");
        if customerId is () {
            return error("BadRequest: customerId query parameter is required");
        }

        // Step 1: Get customer details from core backend
        Customer|error customer = getCustomer(customerId);
        if customer is error {
            io:println("Error getting customer: ", customer.message());
            return error("InternalServerError: Failed to retrieve customer information");
        }

        // Step 2: Get promotions based on loyalty points
        Promotion[]|error promotions = getPromotions(customer.loyaltyPoints);
        if promotions is error {
            io:println("Error getting promotions: ", promotions.message());
            return error("InternalServerError: Failed to retrieve promotions");
        }

        // Step 3: Enrich promotions with product details
        PromotionWithProduct[] enrichedPromotions = [];
        foreach Promotion promotion in promotions {
            Product|error product = getProduct(promotion.productId);
            if product is error {
                io:println("Error getting product: ", product.message());
                // Continue with other promotions even if one fails
                continue;
            }
            enrichedPromotions.push({
                id: promotion.id,
                productId: promotion.productId,
                title: promotion.title,
                description: promotion.description,
                discountPercentage: promotion.discountPercentage,
                validUntil: promotion.validUntil,
                product: product
            });
        }

        // Return the enriched promotions
        http:Response response = new;
        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Content-Type");
        response.setPayload(enrichedPromotions.toJson());
        return response;
    }

    // Feedback endpoint
    resource function post feedback(http:Request req) returns http:Response|error {
        // Parse the request payload
        json|error payload = req.getJsonPayload();
        if payload is error {
            return error("BadRequest: Invalid JSON payload");
        }

        Feedback|error feedback = payload.cloneWithType(Feedback);
        if feedback is error {
            return error("BadRequest: Invalid feedback format");
        }

        // Analyze the feedback using natural expressions
        FeedbackAnalysis|error analysis = natural (model) {
            Analyze this customer feedback: ${feedback.feedback}.
            Classify the sentiment as POSITIVE, NEGATIVE, or NEUTRAL.
            Identify relevant categories and any specific products mentioned.
        };

        if analysis is error {
            return error("InternalServerError: Failed to analyze feedback");
        }

        // Send email notification via Gmail
        string subject = "New Customer Feedback Received";
        string body = string `Order ID: ${feedback.orderId}
Feedback: ${feedback.feedback}
Sentiment: ${analysis.sentiment}
Categories: ${analysis.categories}
Products: ${analysis.products}`;

        gmail:MessageRequest emailMessage = {
            to: [supportEmail],
            subject: subject,
            bodyInText: body
        };

        gmail:Message|error emailResult = gmailClient->/users/["me"]/messages/send.post(emailMessage);
        if emailResult is error {
            io:println("Error sending email: ", emailResult.message());
            // Continue, as analysis is done
        }

        // Persist feedback to database
        sql:ParameterizedQuery insertQuery = `INSERT INTO feedback (order_id, feedback_text, sentiment, categories, products) VALUES (${feedback.orderId}, ${feedback.feedback}, ${analysis.sentiment}, ${analysis.categories}, ${analysis.products})`;
        sql:ExecutionResult|error result = dbClient->execute(insertQuery);
        if result is error {
            io:println("Error persisting feedback: ", result.message());
            // Continue, as analysis is done
        }

        // Return the analysis
        http:Response response = new;
        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Content-Type");
        response.setPayload({
            orderId: feedback.orderId,
            originalFeedback: feedback.feedback,
            sentiment: analysis.sentiment,
            categories: analysis.categories,
            products: analysis.products
        });
        return response;
    }
}

// Helper functions for external service calls
function getCustomer(string customerId) returns Customer|error {
    string path = "/customers/" + customerId;
    http:Response|error response = coreBackendClient->get(path);
    if response is error {
        return response;
    }

    json|error jsonPayload = response.getJsonPayload();
    if jsonPayload is error {
        return jsonPayload;
    }

    // Parse the JSON response into Customer record
    Customer|error customer = jsonPayload.cloneWithType(Customer);
    return customer;
}

function getPromotions(int loyaltyPoints) returns Promotion[]|error {
    string path = "/promotions?loyalty=" + loyaltyPoints.toString();
    http:Response|error response = promotionsServiceClient->get(path);
    if response is error {
        return response;
    }

    json|error jsonPayload = response.getJsonPayload();
    if jsonPayload is error {
        return jsonPayload;
    }

    // Parse the JSON response into Promotion array
    json[] jsonArray = check jsonPayload.ensureType();
    Promotion[] promotions = [];
    foreach json item in jsonArray {
        Promotion|error promotion = item.cloneWithType(Promotion);
        if promotion is error {
            return promotion;
        }
        promotions.push(promotion);
    }
    return promotions;
}

function getProduct(string productId) returns Product|error {
    string path = "/products/" + productId;
    http:Response|error response = coreBackendClient->get(path);
    if response is error {
        return response;
    }

    // Assuming the product response is in JSON format
    json|error jsonPayload = response.getJsonPayload();
    if jsonPayload is error {
        return jsonPayload;
    }

    // Parse the JSON response into Product record
    Product|error product = jsonPayload.cloneWithType(Product);
    return product;
}
