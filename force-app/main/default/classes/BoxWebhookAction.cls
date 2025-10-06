/**
 * Invocable action for creating Box webhooks from Salesforce Flows or Process Builder.
 * 
 * This class provides a declarative way to create Box webhooks using Salesforce's
 * Flow Builder or Process Builder. It handles authentication, request construction,
 * and response parsing for Box webhook creation API calls.
 * 
 * Key features:
 * - Invocable method exposed to Flow Builder
 * - Automatic authentication using BoxClient
 * - Support for multiple webhook triggers
 * - Comprehensive error handling and status reporting
 * 
 * Usage Example:
 *   In a Flow, call this action with:
 *   - targetId: "123456" (Box file or folder ID)
 *   - targetType: "file" or "folder"
 *   - address: "https://example.salesforce.com/services/apexrest/webhook/"
 *   - triggers: ["FILE.UPLOADED", "FILE.PREVIEWED"]
 * 
 * @author Kyle Adams
 * @since 2024
 */
public with sharing class BoxWebhookAction {
    // HTTP method and header constants
    public static final String POST_METHOD = 'POST';
    public static final String AUTHORIZATION_HEADER = 'Authorization';
    public static final String CONTENT_TYPE_HEADER = 'Content-Type';
    public static final String APPLICATION_JSON_HEADER = 'application/json';
    
    // Box API endpoint for webhook management
    public static final String WEBHOOK_URL = 'https://api.box.com/2.0/webhooks';

    /**
     * Input parameters for creating a Box webhook.
     * These variables are exposed to Salesforce Flows and Process Builder.
     */
    public class BoxRequest {
        @InvocableVariable(label='Webhook Target Id')
        public String targetId; // Box item ID (e.g., "21322")

        @InvocableVariable(label='Webhook Target Type')
        public String targetType; // "file" or "folder"

        @InvocableVariable(label='Webhook Address')
        public String address; // Webhook endpoint URL (e.g., "https://example.com/webhooks")
        
        @InvocableVariable(label='Webhook Triggers')
        public List<String> triggers; // List of event types (e.g., ["FILE.UPLOADED", "FILE.PREVIEWED"])
    }

    /**
     * Output result from webhook creation.
     * These variables are returned to Salesforce Flows and Process Builder.
     */
    public class BoxResult {
        @InvocableVariable(label='Webhook Id')
        public String webhookId; // The ID of the created webhook

        @InvocableVariable(label='HTTP Status')
        public String httpStatus; // HTTP status message (e.g., "Created")

        @InvocableVariable(label='HTTP Status Code')
        public Integer httpStatusCode; // HTTP status code (e.g., 201)
    }

    /**
     * Invocable method to create Box webhooks.
     * 
     * This method is exposed to Salesforce Flow Builder and Process Builder,
     * allowing declarative webhook creation. It processes a list of webhook
     * requests and returns corresponding results.
     * 
     * @param boxRequestList List of webhook creation requests
     * @return List of results containing webhook IDs and HTTP status information
     */
    @InvocableMethod(label='Box - Create Webhook' category='Box DemoEng')
    public static List<BoxResult> createWebhook(List<BoxRequest> boxRequestList) {
        // Initialize Box API client for authentication
        BoxClient boxClient = new BoxClient();

        // Process each webhook request
        List<BoxResult> boxResultList = new List<BoxResult>();
        for(BoxRequest boxRequest: boxRequestList) {
            BoxResult boxResult = new BoxResult();

            // Call the private method to create the webhook
            BoxWebhookResponse webhookResponse = createWebhook(boxClient, 
                boxRequest.targetId, 
                boxRequest.targetType, 
                boxRequest.address, 
                boxRequest.triggers);

            // Map response to output variables
            boxResult.webhookId = webhookResponse.id;
            boxResult.httpStatus = webhookResponse.status;
            boxResult.httpStatusCode = webhookResponse.statusCode;
            boxResultList.add(boxResult);
        }
        return boxResultList;
    }

    /**
     * Creates a Box webhook using the Box API.
     * 
     * This private helper method constructs the webhook request payload,
     * adds authentication headers, sends the request to Box, and parses
     * the response.
     * 
     * @param boxClient Authenticated Box API client
     * @param targetId Box file or folder ID to monitor
     * @param targetType Type of target ("file" or "folder")
     * @param address Webhook endpoint URL to receive notifications
     * @param triggers Array of event types to monitor (e.g., ["FILE.UPLOADED"])
     * @return BoxWebhookResponse containing the created webhook details
     */
    private static BoxWebhookResponse createWebhook(
        BoxClient boxClient, 
        String targetId, 
        String targetType, 
        String address, 
        String[] triggers){

        // Build the webhook request payload
        BoxWebhookRequest webhookRequest = new BoxWebhookRequest();
        webhookRequest.address = address;
        webhookRequest.triggers = triggers;

        // Set the target Box item (file or folder)
        BoxWebhookRequest.Target target = new BoxWebhookRequest.Target();
        target.id = targetId;
        target.type = targetType;
        webhookRequest.target = target;
        
        // Prepare HTTP headers with authentication
        Map<String, String> headers = new Map<String, String>();
        headers.put(CONTENT_TYPE_HEADER, APPLICATION_JSON_HEADER);
        headers.put(AUTHORIZATION_HEADER, 'Bearer ' + boxClient.getAccessToken());

        // Send POST request to Box API to create the webhook
        HttpResponse response = boxClient.sendRequest(POST_METHOD, WEBHOOK_URL, headers, JSON.serialize(webhookRequest, true));
        System.debug('Found webhook status: ' + response.getStatus());

        // Parse the response if webhook was created successfully
        BoxWebhookResponse webhookResponse;
        if(response.getStatus() == 'Created') {
            String body = response.getBody();
            webhookResponse = BoxWebhookResponse.parse(body);
        }
        
        // Add HTTP status information to the response
        webhookResponse.status = response.getStatus();
        webhookResponse.statusCode = response.getStatusCode();
        return webhookResponse;
    }    
}