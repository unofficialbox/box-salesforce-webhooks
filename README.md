# Box Salesforce Webhooks Integration

A Salesforce application that receives and processes webhook events from Box, enabling real-time synchronization and workflow automation between Box and Salesforce.

## Overview

This application provides a REST endpoint in Salesforce that receives webhook notifications from Box when events occur (file uploads, previews, downloads, etc.). When a webhook is received, the application:

1. Parses the Box webhook event payload
2. Identifies the related Salesforce record using Box FRUP (Folder Record User Permission) mappings
3. Triggers a Salesforce Flow to process the event and update related records

This enables powerful integrations such as:
- Automatically updating Salesforce records when files are uploaded to Box
- Tracking document activity and maintaining audit trails
- Triggering business processes based on Box file events
- Synchronizing Box folder changes with Salesforce data

## Architecture

The application consists of the following components:

- **BoxWebhookHandler.cls** - REST endpoint that receives POST requests from Box webhooks
- **BoxWebhookEvent.cls** - Data model for parsing Box webhook event payloads
- **BoxWebhookAction.cls** - Supporting class for webhook actions
- **BoxWebhookRequest.cls** - Model for webhook request data
- **BoxWebhookResponse.cls** - Model for webhook response data
- **Box_Webhooks.site** - Salesforce Site configuration to expose the REST endpoint publicly
- **Box Webhooks Profile.profile** - Security profile for the site guest user

## Prerequisites

- Salesforce org with Box for Salesforce managed package installed
- Salesforce CLI (sf) installed
- Box Enterprise account with webhook capabilities
- Access to create Salesforce Sites and configure REST endpoints

## Installation

### 1. Deploy to Salesforce

Using Salesforce CLI:

```bash
# Authenticate to your Salesforce org
sf org login web --alias myorg

# Deploy the metadata
sf project deploy start --source-path force-app --target-org myorg
```

### 2. Required Manual Configuration

After deployment, you **must** manually update the following configuration files:

#### A. Update Site Administrator Email

Edit the file: `force-app/main/default/sites/Box_Webhooks.site-meta.xml`

Update these two fields with a valid Salesforce user email:

```xml
<siteAdmin>your-admin@example.com</siteAdmin>
<siteGuestRecordDefaultOwner>your-admin@example.com</siteGuestRecordDefaultOwner>
```

**Important:** These email addresses must match a valid Salesforce user in your org.

#### B. Update Flow API Name

Edit the file: `force-app/main/default/classes/BoxWebhookHandler.cls`

On line 226, replace `MY_FLOW_API_NAME_HERE` with your actual Flow's API name:

```apex
Flow.Interview.YOUR_FLOW_API_NAME_HERE flow = new Flow.Interview.YOUR_FLOW_API_NAME_HERE(params);
```

For example, if your Flow is named "Process_Box_Event":
```apex
Flow.Interview.Process_Box_Event flow = new Flow.Interview.Process_Box_Event(params);
```

**Note:** Your Flow must accept two input parameters:
- `RecordId` (Text) - The Salesforce record ID associated with the Box event
- `BoxFolderId` (Text) - The Box folder ID from the webhook event

### 3. Activate the Salesforce Site

After deployment and configuration:

1. Go to **Setup** → **Sites and Domains** → **Sites**
2. Find the "Box Webhooks" site
3. Click **Activate** if not already active
4. Note the Site URL (e.g., `https://yourorg.my.site.com/box`)

### 4. Configure Box Webhook

1. Log in to your Box Admin Console
2. Navigate to **Developer Console** → **My Apps**
3. Select or create your Box application
4. Go to **Webhooks** section
5. Create a new webhook with:
   - **Target**: The folder you want to monitor
   - **Triggers**: Select events (e.g., FILE.UPLOADED, FILE.PREVIEWED)
   - **URL**: Your Salesforce Site URL + `/services/apexrest/webhook`
     - Example: `https://yourorg.my.site.com/box/services/apexrest/webhook`

## How It Works

1. **Event Trigger**: A user performs an action in Box (e.g., uploads a file)
2. **Webhook Delivery**: Box sends a POST request to your Salesforce webhook endpoint
3. **Event Parsing**: BoxWebhookHandler receives the request and parses the JSON payload
4. **Record Lookup**: The handler queries Box FRUP records to find the related Salesforce record
5. **Flow Execution**: A Salesforce Flow is triggered with event details
6. **Business Logic**: Your Flow processes the event (update records, send notifications, etc.)
7. **Response**: Salesforce returns a 200 OK response to Box

## Debugging

To troubleshoot webhook events:

1. Enable **Debug Logs** for the Site Guest User:
   - Setup → Debug Logs
   - Add the Box Webhooks Profile guest user
   - Set log level to FINEST for Apex Code

2. Check logs after triggering a Box event to see:
   - Incoming webhook payload
   - Parsed event details
   - FRUP query results
   - Flow execution details

## Security Considerations

- The webhook endpoint is publicly accessible via the Salesforce Site
- The endpoint returns 200 OK even on errors to prevent Box from retrying
- Consider implementing webhook signature validation for production use
- Review and restrict the Box Webhooks Profile permissions as needed

## Project Structure

```
force-app/main/default/
├── classes/
│   ├── BoxWebhookHandler.cls          # Main webhook endpoint handler
│   ├── BoxWebhookEvent.cls            # Event data model
│   ├── BoxWebhookAction.cls           # Supporting classes
│   ├── BoxWebhookRequest.cls
│   └── BoxWebhookResponse.cls
├── profiles/
│   └── Box Webhooks Profile.profile-meta.xml
└── sites/
    └── Box_Webhooks.site-meta.xml
```

Disclaimer
This project is a collection open source examples and should not be treated as an officially supported product. Use at your own risk. If you encounter any problems, please log an issue.

## License

See [LICENSE](LICENSE) file for details.

## Resources

- [Box Webhooks Documentation](https://developer.box.com/guides/webhooks/)
- [Box for Salesforce Documentation](https://support.box.com/hc/en-us/articles/360044195273-Installing-and-Configuring-Box-for-Salesforce)
- [Salesforce REST API Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_rest.htm)
- [Salesforce Sites Documentation](https://help.salesforce.com/s/articleView?id=sf.sites_overview.htm)

## Disclaimer
This project is a collection open source examples and should not be treated as an officially supported product. Use at your own risk. If you encounter any problems, please log an [issue](https://github.com/unofficialbox/box-salesforce-webhooks/issues).

## Support

For issues or questions about this integration, please open an issue in this repository.
