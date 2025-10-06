/**
 * Data model representing a Box webhook event payload.
 * 
 * This class defines the structure of webhook events received from Box when
 * monitored items (files or folders) are modified. It includes comprehensive
 * information about the event, the user who triggered it, and the item that
 * was affected.
 * 
 * The class provides a custom parse method to handle the 'trigger' field,
 * which is a reserved keyword in Apex and must be deserialized separately.
 * 
 * Common webhook triggers include:
 * - FILE.UPLOADED
 * - FILE.PREVIEWED
 * - FILE.DOWNLOADED
 * - FILE.TRASHED
 * - FILE.DELETED
 * - FILE.RESTORED
 * - FILE.COPIED
 * - FILE.MOVED
 * - FILE.LOCKED
 * - FILE.UNLOCKED
 * 
 * @author Kyle Adams
 * @since 2024
 */
public class BoxWebhookEvent {
    public String type; // Event type: "webhook_event"
    public String id; // Unique event ID (e.g., "95aa72f1-3faf-4a14-a0e7-2f9971d3e2d3")
    public String created_at; // Event timestamp (e.g., "2024-11-06T13:23:02-08:00")
    public String webhookTrigger; // Event trigger type (named differently due to 'trigger' being a reserved keyword)
    public Webhook webhook; // Reference to the webhook that sent this event
    public BoxUser created_by; // User who triggered the event
    public Source source; // The file or folder that triggered the event
    public List<String> additional_info; // Additional metadata (Box-specific)

    /**
     * Represents the webhook that sent this event.
     */
    public class Webhook {
        public String id; // Webhook ID (e.g., "3298285426")
        public String type; // Always "webhook"
    }

    /**
     * DEPRECATED: Use BoxUser instead.
     * Kept for backward compatibility.
     */
    public class CreatedBy {
        public String type; // Always "user"
        public String id; // Box user ID
        public String name; // User's display name
        public String login; // User's email/login
    }

    /**
     * Represents the source file or folder that triggered the webhook event.
     * Contains comprehensive metadata about the item including version info,
     * timestamps, creators, and folder path.
     */
    public class Source {
        public String id; // Box item ID (e.g., "1693265692273")
        public String type; // Item type: "file" or "folder"
        public FileVersion file_version; // File version information (for files only)
        public String sequence_id; // Version sequence number
        public String etag; // Entity tag for caching
        public String sha1; // SHA-1 hash of file content (for files only)
        public String name; // Item name (e.g., "Sports Co Athlete Contract.docx")
        public String description; // Item description
        public Integer size; // File size in bytes (for files only)
        public PathCollection path_collection; // Full folder path
        public String created_at; // When item was created in Box
        public String modified_at; // When item was last modified
        public String trashed_at; // When item was trashed (if applicable)
        public String purged_at; // When item will be permanently deleted (if applicable)
        public String content_created_at; // When file content was originally created
        public String content_modified_at; // When file content was last modified
        public BoxUser created_by; // User who created the item
        public BoxUser modified_by; // User who last modified the item
        public BoxUser owned_by; // User who owns the item
        public String shared_link; // Shared link URL (if item is shared)
        public BoxItem parent; // Parent folder information
        public String item_status; // Item status (e.g., "active", "trashed")
        public BoxItem item; // Additional item reference
    }

    /**
     * Represents a specific version of a file.
     */
    public class FileVersion {
        public String type; // Always "file_version"
        public String id; // File version ID (e.g., "1863550302673")
        public String sha1; // SHA-1 hash of this version's content
    }

    /**
     * Represents the full folder path to an item.
     */
    public class PathCollection {
        public Integer total_count; // Number of folders in the path
        public List<BoxItem> entries; // List of folders from root to item
    }

    /**
     * Represents a Box item (file or folder) with minimal metadata.
     */
    public class BoxItem {
        public String type; // Item type: "file" or "folder"
        public String id; // Box item ID (e.g., "0" for root folder)
        public String sequence_id; // Version sequence number
        public String etag; // Entity tag for caching
        public String name; // Item name (e.g., "All Files")
    }

    /**
     * Represents a Box user with basic profile information.
     */
    public class BoxUser {
        public String type; // Always "user"
        public String id; // Box user ID (e.g., "1211718796")
        public String name; // User's display name (e.g., "Michael Scott")
        public String login; // User's email/login (e.g., "kyle.adams@massnerder.io")
    }

    /**
     * Parses a JSON webhook payload into a BoxWebhookEvent object.
     * 
     * This method handles the special case of the 'trigger' field, which is
     * a reserved keyword in Apex. It deserializes the JSON twice: once to
     * the strongly-typed class and once to an untyped map to extract the
     * trigger value separately.
     * 
     * @param jsonString The raw JSON webhook payload from Box
     * @return A fully populated BoxWebhookEvent object
     */
    public static BoxWebhookEvent parse(String jsonString) {
        // First, deserialize to the strongly-typed class
        BoxWebhookEvent webhookEvent = (BoxWebhookEvent) JSON.deserialize(jsonString, BoxWebhookEvent.class);
        
        // Second, deserialize to untyped map to extract the 'trigger' field
        // (can't use 'trigger' directly as it's a reserved keyword in Apex)
        Map<String, Object> webhookMap = (Map<String, Object>) JSON.deserializeUntyped(jsonString);
        webhookEvent.webhookTrigger = String.valueOf(webhookMap.get('trigger'));
        
        return webhookEvent;
    }
}
