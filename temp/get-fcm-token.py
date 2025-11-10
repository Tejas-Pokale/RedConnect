import google.auth
import google.auth.transport.requests
import json # Import the json module

# Make sure this path points to your downloaded service account key JSON file
SERVICE_ACCOUNT_FILE = r'C:\Users\tejas\Downloads\redconnect112-firebase-adminsdk-fbsvc-092404da3a.json'

# The scope for Firebase Cloud Messaging
SCOPES = ['https://www.googleapis.com/auth/firebase.messaging']

def get_access_token():
    try:
        # Load credentials from the service account file
        credentials, project_id = google.auth.load_credentials_from_file(
            SERVICE_ACCOUNT_FILE, scopes=SCOPES)

        # Create a request object to refresh the token if necessary
        request = google.auth.transport.requests.Request()

        # Refresh credentials if they are expired or close to expiring
        credentials.refresh(request)

        return credentials.token

    except FileNotFoundError:
        print(f"Error: Service account file not found at '{SERVICE_ACCOUNT_FILE}'")
        print("Please ensure 'service-account.json' is in the same directory or update the path.")
        return None
    except Exception as e:
        print(f"An error occurred: {e}")
        return None

if __name__ == '__main__':
    token = get_access_token()
    if token:
        print("\n----------------------------------------------------")
        print("Your FCM OAuth 2.0 Access Token (Bearer Token):")
        print(token)
        print("----------------------------------------------------")
        print("\nThis token is valid for approximately 1 hour.")
        print("Copy this token and use it in Postman's Authorization header as 'Bearer <token>'.")
    else:
        print("Failed to get access token.")