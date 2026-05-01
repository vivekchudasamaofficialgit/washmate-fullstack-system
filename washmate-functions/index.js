const { onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { onRequest } = require("firebase-functions/v2/https");
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const nodemailer = require("nodemailer");
const cors = require("cors")({ origin: true });

admin.initializeApp();

/////////////////////////////////////////////////////////////
// 📧 MAIL CONFIG (TEMP)
/////////////////////////////////////////////////////////////

const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "vivek.official743@gmail.com",
    pass: "czpofmdjaprwkvrh",
  },
});

exports.approveLaundryOwner = onRequest((req, res) => {
  cors(req, res, async () => {
    if (req.method !== "POST") {
      return res.status(405).send("Only POST allowed");
    }

    try {
      /////////////////////////////////////////////////////////////
      // 🔥 requestId FIX
      /////////////////////////////////////////////////////////////
      const { requestId } = req.body;

      if (!requestId) {
        return res.status(400).send("Missing requestId");
      }

      const db = admin.firestore();

      /////////////////////////////////////////////////////////////
      // 🔍 FETCH REQUEST
      /////////////////////////////////////////////////////////////
      const requestRef = db.collection("laundry_requests").doc(requestId);
      const requestSnap = await requestRef.get();

      if (!requestSnap.exists) {
        return res.status(404).send("Request not found");
      }

      const data = requestSnap.data();

      /////////////////////////////////////////////////////////////
      // 🚫 ALREADY APPROVED
      /////////////////////////////////////////////////////////////
      if (data.status === "Approved") {
        return res.status(200).send("Already approved");
      }

      const { uid, email, first_name, laundry_name } = data;

      /////////////////////////////////////////////////////////////
      // 🔒 UID VALIDATION
      /////////////////////////////////////////////////////////////
      const userRecord = await admin.auth().getUserByEmail(email);

      if (userRecord.uid !== uid) {
        throw new Error("UID mismatch — critical integrity error");
      }

      /////////////////////////////////////////////////////////////
      // 📧 PASSWORD RESET + EMAIL
      /////////////////////////////////////////////////////////////
      const link = await admin.auth().generatePasswordResetLink(email);
      console.log("RESET LINK:", link);

      await transporter.sendMail({
        from: "WashMate <vivek.official743@gmail.com>",
        to: email,
        subject: "WashMate Approved 🎉",
        html: `
  <div style="font-family: Arial, sans-serif; background:#f6f8fb; padding:30px;">
    
    <div style="max-width:500px; margin:auto; background:white; padding:25px; border-radius:10px;">
      
      <h2 style="color:#1e293b; margin-bottom:10px;">
        🎉 Welcome to WashMate!
      </h2>
      
      <p style="color:#475569; font-size:14px;">
        Hi there,
      </p>

      <p style="color:#475569; font-size:14px;">
        Your laundry business has been <b>approved successfully</b> by our team.
        You can now set your password and start managing your orders.
      </p>

      <div style="text-align:center; margin:25px 0;">
        <a href="${link}" 
           style="
             background:#22c55e;
             color:white;
             padding:12px 20px;
             text-decoration:none;
             border-radius:8px;
             font-weight:600;
             display:inline-block;
           ">
           Set Your Password
        </a>
      </div>

      <p style="font-size:13px; color:#64748b;">
        If the button doesn't work, copy and paste this link into your browser:
      </p>

      <p style="font-size:12px; color:#2563eb; word-break:break-all;">
        ${link}
      </p>

      <hr style="margin:20px 0; border:none; border-top:1px solid #e2e8f0;" />

      <p style="font-size:12px; color:#94a3b8;">
        Welcome aboard 🚀<br/>
        <b>Team WashMate</b>
      </p>

    </div>
  </div>
`,
      });

      console.log("EMAIL SENT SUCCESS");

      /////////////////////////////////////////////////////////////
      // 🧺 CREATE OWNER
      /////////////////////////////////////////////////////////////
      await db.collection("laundry_owners").doc(uid).set(
        {
          uid,
          email,
          first_name,
          laundry_name,
          status: "Approved",
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );

      /////////////////////////////////////////////////////////////
      // 🔄 UPDATE REQUEST
      /////////////////////////////////////////////////////////////
      await requestRef.update({
        status: "Approved",
        approvedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      /////////////////////////////////////////////////////////////
      // ✅ RESPONSE
      /////////////////////////////////////////////////////////////
      return res.status(200).json({
        success: true,
        message: "Laundry Owner Approved",
      });
    } catch (err) {
      console.error("ERROR:", err);
      return res.status(500).send(err.message);
    }
  });
});

/////////////////////////////////////////////////////////////
// 🔔 ORDER NOTIFICATION
/////////////////////////////////////////////////////////////

exports.sendOrderNotification = onDocumentUpdated(
  "orders/{orderId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();

    if (!before || !after) return;
    if (before.status === after.status) return;

    try {
      const userDoc = await admin
        .firestore()
        .collection("users")
        .doc(after.userId)
        .get();

      const token = userDoc.data()?.fcmToken;

      if (!token) return;

      await admin.messaging().send({
        token,
        notification: {
          title: "WashMate Update 🧺",
          body: `Order ${after.orderNumber} is now ${after.status}`,
        },
      });

      console.log("✅ Notification sent");
    } catch (e) {
      console.error("❌ Notification error:", e);
    }
  },
);
