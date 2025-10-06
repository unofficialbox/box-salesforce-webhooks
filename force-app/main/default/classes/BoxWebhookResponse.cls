/**
 * Data model representing a Box webhook creation response.
 * 
 * This class defines the structure of the JSON response received from the
 * Box API after successfully creating a webhook. It includes the webhook ID,
 * configuration details, and HTTP status information.
 * 
 * The response includes:
 * - id: The unique webhook ID assigned by Box
 * - target: The monitored Box item (file or folder)
 * - address: The configured webhook endpoint URL
 * - triggers: The event types being monitored
 * - created_by: The user who created the webhook
 * - created_at: Timestamp when the webhook was created
 * - status/statusCode: HTTP response status (added by our code, not from Box)
 * 
 * Example response:
 * {
 *   "id": "11446498",
 *   "type": "webhook",
 *   "target": {"id": "1231232", "type": "file"},
 *   "address": "https://example.com/webhooks",
 *   "triggers": ["FILE.UPLOADED"],
 *   "created_by": {"id": "11446498", "type": "user", "login": "ceo@example.com", "name": "Aaron Levie"},
 *   "created_at": "2012-12-12T10:53:43-08:00"
 * }
 * 
 * @author Kyle Adams
 * @since 2024
 */
public class BoxWebhookResponse {
    public String id; // Webhook ID assigned by Box (e.g., "11446498")
    public String type; // Always "webhook"
    public String address; // Webhook endpoint URL
    public String created_at; // ISO 8601 timestamp of webhook creation
    public CreatedBy created_by; // User who created the webhook
    public Target target; // The monitored Box item
    public List<String> triggers; // List of monitored event types
    public String status; // HTTP status message (e.g., "Created") - added by our code
    public Integer statusCode; // HTTP status code (e.g., 201) - added by our code

    /**
     * Represents the user who created the webhook.
     */
    public class CreatedBy {
        public String id; // Box user ID (e.g., "11446498")
        public String type; // Always "user"
        public String login; // User's email/login (e.g., "ceo@example.com")
        public String name; // User's display name (e.g., "Aaron Levie")
    }

    /**
     * Represents the target Box item being monitored.
     */
    public class Target {
        public String id; // Box item ID (e.g., "1231232")
        public String type; // Item type: "file" or "folder"
    }

    /**
     * Parses a JSON response string into a BoxWebhookResponse object.
     * 
     * This utility method deserializes the JSON response from Box's
     * webhook creation API into a strongly-typed BoxWebhookResponse object.
     * 
     * @param jsonString The JSON response from Box API
     * @return A BoxWebhookResponse object
     */
    public static BoxWebhookResponse parse(String jsonString) {
        return (BoxWebhookResponse) JSON.deserialize(jsonString, BoxWebhookResponse.class);
    }
}
