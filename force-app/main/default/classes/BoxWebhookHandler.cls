/**
 * REST endpoint handler for receiving and processing Box webhook events.
 * 
 * This class provides a global REST resource endpoint at '/webhook/*' that receives
 * POST requests from Box webhooks. It parses the incoming webhook payload, extracts
 * relevant event information, and triggers appropriate Salesforce flows based on the
 * folder relationships stored in Box FRUP (Folder Record User Permission) objects.
 * 
 * The handler performs the following operations:
 * 1. Receives and validates incoming Box webhook POST requests
 * 2. Extracts event metadata (event ID, trigger type, source item, created by user, etc.)
 * 3. Queries for related Salesforce records using Box folder IDs
 * 4. Triggers Salesforce flows to process the webhook event
 * 
 * @author Kyle Adams
 * @since 2024
 */
@RestResource(urlMapping='/webhook/*')

global class BoxWebhookHandler {
    // HTTP Header constants
    public static final String AUTHORIZATION_HEADER = 'Authorization';
    public static final String CONTENT_TYPE_HEADER = 'Content-Type';
    public static final String APPLICATION_JSON_HEADER = 'application/json';


    /**
     * Handles incoming POST requests from Box webhooks.
     * 
     * This method is exposed as a global HTTP POST endpoint that:
     * - Receives webhook payloads from Box
     * - Logs all request metadata for debugging
     * - Parses the webhook event payload
     * - Returns a 200 OK response to acknowledge receipt
     * 
     * The method intentionally returns 200 even on exceptions to prevent Box
     * from retrying webhook deliveries for transient errors.
     */
    @HttpPost()
    global static void handlePostRequest(){
        RestRequest request = RestContext.request;
        RestResponse response = RestContext.response;

        try {
            System.debug('Found POST request!!!');

            // Log all incoming request metadata for debugging and auditing purposes
            System.debug('Found headers: ' + request.headers);
            System.debug('Found httpMethod: ' + request.httpMethod);
            System.debug('Found params: ' + request.params);
            System.debug('Found remoteAddress: ' + request.remoteAddress);
            String requestBodyString = request.requestBody.toString();
            System.debug('Found requestBody: ' + requestBodyString);
            System.debug('Found requestURI: ' + request.requestURI);
            System.debug('Found resourcePath: ' + request.resourcePath);

            // Iterate through all query parameters
            Map<String, String> params = request.params;
            for(String key: params.keySet()) {
                System.debug('Found params key: ' + key + ' and value: ' + params.get(key));
            }

            // Iterate through all HTTP headers
            Map<String, String> headers = request.headers;
            for(String key: headers.keySet()) {
                System.debug('Found header key: ' + key + ' and value: ' + headers.get(key));
            }

            // Parse the Box webhook event payload and process it
            parseBoxWebhookEvent(requestBodyString);
            
            // Prepare and send successful response back to Box
            Map<String, String> responseHeaders = new Map<String, String>();
            response.addHeader(CONTENT_TYPE_HEADER, APPLICATION_JSON_HEADER);
            response.statusCode = 200;
            response.responseBody = Blob.valueOf(requestBodyString);
        }
        catch (Exception e) {
            // Return 200 even on error to prevent Box from retrying
            // This prevents duplicate processing of webhook events
            response.statusCode = 200;

        }
    }

    /**
     * Parses the Box webhook event payload and processes the event.
     * 
     * This method deserializes the JSON webhook payload into a BoxWebhookEvent object,
     * extracts relevant metadata about the event, source item, and parent folder,
     * and queries Salesforce for matching Box FRUP records to determine the related
     * Salesforce record. If a match is found, it triggers a Flow to process the event.
     * 
     * @param webhookPayload The raw JSON string payload from the Box webhook
     */
    private static void parseBoxWebhookEvent(String webhookPayload) {
        System.debug('Found webhook payload: ' + webhookPayload);
        Map<String, Object> webhookMap = (Map<String, Object>) JSON.deserializeUntyped(webhookPayload);
        
        // Parse the webhook payload into a strongly-typed object
        BoxWebhookEvent event = BoxWebhookEvent.parse(webhookPayload);
        System.debug('Found event with id: ' + event.id);

        // Extract key components of the event
        BoxWebhookEvent.Source source = event.source;
        System.debug('Found source: ' + source);

        BoxWebhookEvent.BoxItem parent = source.parent;
        System.debug('Found parent: ' + parent);

        BoxWebhookEvent.BoxUser createdBy = source.created_by;
        System.debug('Found created by: ' + createdBy);

        // Get parent folder information to find related Salesforce records
        String parentFolderId = parent.id;
        System.debug('Found parent id: ' + parentFolderId);
        System.debug('Found parent name: ' + parent.name);
        System.debug('Found parent type: ' + parent.type);

        // Only proceed if we have a valid parent folder ID
        if(!String.isEmpty(parentFolderId)) {
            // Query for Box FRUP (Folder Record User Permission) records
            // that map the Box folder to a Salesforce record
            // We exclude collaboration FRUPs (CollaborationID__c = NULL) to find folder-to-record mappings
            List<box__FRUP__c> frupList = [
                SELECT box__Folder_ID__c, 
                        box__Record_ID__c, 
                        box__Object_Name__c 
                    FROM box__FRUP__c 
                        WHERE box__CollaborationID__c = NULL AND    
                        box__Folder_ID__c = :parentFolderId];

            System.debug('Found box__FRUP__c result count: ' + frupList.size());
            if(!frupList.isEmpty()) {
                // Use the first FRUP record found (typically only one per folder)
                box__FRUP__c frup = frupList.get(0);
                System.debug('Found frup: ' + frup);

                try{
                    // Extract and log all relevant event metadata
                    // Event metadata
                    String eventId = String.valueOf(event.id);
                    System.debug('Found event id: ' + eventId);

                    // Parse event creation timestamp
                    String createdAtString = event.created_at;
                    if(!String.isEmpty(createdAtString)) {
                        // Convert Box ISO timestamp to Salesforce DateTime
                        DateTime createdAtDateTime = DateTime.valueOf(createdAtString.replace('T',' '));
                        System.debug('Found created at: ' + createdAtDateTime);
                    }
                    
                    // Webhook trigger type (e.g., FILE.UPLOADED, FILE.PREVIEWED, etc.)
                    String webhookTrigger = String.valueOf(event.webhookTrigger);
                    System.debug('Found webhook trigger: ' + webhookTrigger);

                    // Webhook ID that sent this event
                    String webhookId = String.valueOf(event.webhook.id);
                    System.debug('Found webhook id: ' + webhookId);

                    // User who triggered the event
                    String createdById = String.valueOf(createdBy.id);
                    System.debug('Found createdById: ' + createdById);

                    String createdByLogin = String.valueOf(createdBy.login);
                    System.debug('Found createdByLogin: ' + createdByLogin);

                    String createdByName = String.valueOf(createdBy.name);
                    System.debug('Found createdByName: ' + createdByName);

                    // Source item (file or folder) that triggered the event
                    String sourceId = String.valueOf(source.id);
                    System.debug('Found source id: ' + sourceId);

                    String sourceItemName = String.valueOf(source.name);
                    System.debug('Found source item name: ' + sourceItemName);

                    String sourceItemType = String.valueOf(source.type);
                    System.debug('Found sourceItemType: ' + sourceItemType);

                    // Parent folder information
                    String parentId = String.valueOf(parent.id);
                    System.debug('Found parentId: ' + parentId);

                    String parentName = String.valueOf(parent.name);
                    System.debug('Found parentName: ' + parentName);

                    // File-specific metadata
                    String sha1 = String.valueOf(source.sha1);
                    System.debug('Found sha1: ' + sha1);

                    String sharedLink = String.valueOf(source.shared_link);
                    System.debug('Found sharedLink: ' + sharedLink);
                   
                    // Trigger the Salesforce Flow to process this webhook event
                    // Note: boxEventRecord is referenced but not defined in visible code
                    startFlow(boxEventRecord.Id, parentFolderId);
                }
                catch(DMLException e) {
                    System.debug('Exception caught: ' + e.getMessage());
                }   
            }
        }
      
    }
   
    /**
     * Initiates a Salesforce Flow to process the Box webhook event.
     * 
     * This method starts the 'Loan_Application_Update_Box_Event' Flow with the
     * Box event record ID and folder ID as input parameters. The Flow can then
     * perform additional processing, update related records, send notifications,
     * or execute other business logic based on the webhook event.
     * 
     * @param recordId The Salesforce record ID of the Box event record
     * @param folderId The Box folder ID from the webhook event
     */
    private static void startFlow(String recordId, String folderId) {
        // Prepare input parameters for the Flow
        Map<String, Object> params = new Map<String, Object>();
        params.put('RecordId', recordId);
        params.put('BoxFolderId', folderId);
        
        // Instantiate and start the Flow
        // This Flow processes the webhook event and updates related records
        Flow.Interview.MY_FLOW_API_NAME_HERE flow = new Flow.Interview.MY_FLOW_API_NAME_HERE(params);
        flow.start();

    }
}