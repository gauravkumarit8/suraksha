import { initializeApp } from "firebase-admin/app";
import { setGlobalOptions } from "firebase-functions/v2";

initializeApp();

// Mumbai: closest to your users. Create the Firestore database in asia-south1 too.
setGlobalOptions({ region: "asia-south1", maxInstances: 10 });

export { approveInvite, createInvite, previewInvite, unlink } from "./family";
export { onSosCreated } from "./sos";
