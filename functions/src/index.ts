import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { setGlobalOptions } from "firebase-functions/v2/options";
import * as admin from "firebase-admin";
import axios from "axios";
import * as logger from "firebase-functions/logger";

setGlobalOptions({ region: "us-central1" });

admin.initializeApp();

const googleMapsApiKey = "YOUR_GOOGLE_MAPS_API_KEY";

export const onSosRequestAdded = onDocumentCreated(
  "sos_requests/{sosId}",
  async (event) => {
    const snap = event.data;
    if (!snap) return;
    const sosId = event.params.sosId;
    const data = snap.data();

    logger.log(`🚨 New SOS Request Added: ${sosId}`);

    const {
      donationType,
      emergencyLevel,
      needFor,
      contact,
      bloodGroup,
      location,
      latitude,
      longitude,
    } = data;

    if (!latitude || !longitude || !bloodGroup) {
      logger.error("Missing essential SOS data (lat/lng/bloodGroup).");
      await snap.ref.update({ status: "failed_missing_data" });
      return;
    }

    // 🗺️ Reverse Geocode to get full address
    let formattedAddress = location || "Unknown location";
    let pincode = "N/A";

    try {
      const geoUrl = `https://maps.googleapis.com/maps/api/geocode/json?latlng=${latitude},${longitude}&key=${googleMapsApiKey}`;
      const geoRes = await axios.get<any>(geoUrl);


      if (geoRes.data.status === "OK" && geoRes.data.results.length > 0) {
        const result = geoRes.data.results[0];
        formattedAddress = result.formatted_address;
        const postal = result.address_components.find((c: any) =>
          c.types.includes("postal_code")
        );
        if (postal) pincode = postal.long_name;
      }
      logger.log(`📍 Geocoded location: ${formattedAddress} (${pincode})`);
    } catch (err) {
      logger.error(`Geocoding failed: ${(err as Error).message}`);
    }

    // 🔔 FCM Topic Logic
    const topic = `donate-${bloodGroup.replace(/\s+/g, "")}`;
    const title = `🚨 ${bloodGroup} Donor Needed (${emergencyLevel})`;
    const body = `${needFor} needs ${donationType} urgently near ${formattedAddress}.`;

    const message: admin.messaging.Message = {
      topic,
      data: {
        title,
        body,
        type:'emergency_alert',
        sosId,
        donationType: donationType || "",
        emergencyLevel: emergencyLevel || "",
        needFor: needFor || "",
        contact: contact || "",
        bloodGroup: bloodGroup || "",
        address: formattedAddress,
        pincode,
        latitude: latitude.toString(),
        longitude: longitude.toString(),
      },
    };

    try {
      const response = await admin.messaging().send(message);
      logger.log(`✅ Sent FCM to topic "${topic}" → Message ID: ${response}`);

      await snap.ref.update({
        status: "fcm_sent",
        fcmTopic: topic,
        fcmMessageId: response,
        geocodedAddress: formattedAddress,
        pincode,
        timestampSent: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (err) {
      logger.error(`❌ Error sending FCM to topic "${topic}":`, err);
      await snap.ref.update({
        status: "fcm_failed",
        fcmTopic: topic,
        error: (err as Error).message,
      });
    }
  }
);
