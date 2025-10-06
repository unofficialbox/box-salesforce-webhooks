/**
 * Data model representing a Box webhook creation request.
 * 
 * This class defines the structure of the JSON payload sent to the Box API
 * when creating a new webhook. It specifies which Box item to monitor,
 * where to send notifications, and which events to trigger on.
 * 
 * The request payload includes:
 * - target: The Box file or folder to monitor
 * - address: The HTTPS URL endpoint to receive webhook notifications
 * - triggers: Array of event types to monitor (e.g., FILE.UPLOADED)
 * 
 * Example JSON payload:
 * {
 *   "target": {
 *     "id": "21322",
 *     "type": "file"
 *   },
 *   "address": "https://example.com/webhooks",
 *   "triggers": ["FILE.UPLOADED", "FILE.PREVIEWED"]
 * }
 * 
 * @author Kyle Adams
 * @since 2024
 */
public class BoxWebhookRequest {
    public Target target; // The Box item to monitor
    public String address; // Webhook endpoint URL (must be HTTPS)
    public List<String> triggers; // List of event types to monitor

    /**
     * Represents the target Box item (file or folder) to monitor.
     */
    public class Target {
        public String id; // Box item ID (e.g., "21322")
        public String type; // Item type: "file" or "folder"
    }

    /**
     * Parses a JSON string into a BoxWebhookRequest object.
     * 
     * This utility method deserializes a JSON webhook request payload
     * into a strongly-typed BoxWebhookRequest object.
     * 
     * @param jsonString The JSON string to parse
     * @return A BoxWebhookRequest object
     */
    public static BoxWebhookRequest parse(String jsonString) {
        return (BoxWebhookRequest) JSON.deserialize(jsonString, BoxWebhookRequest.class);
    }
}
