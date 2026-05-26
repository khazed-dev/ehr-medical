const functions = require('firebase-functions');
const admin = require('firebase-admin');
const Web3 = require('web3');
const crypto = require('crypto');
const CryptoJS = require('crypto-js');
const NodeRSA = require('node-rsa');
const { v4: uuidv4 } = require('uuid');

// Initialize Firebase Admin
admin.initializeApp();
const db = admin.firestore();
const storage = admin.storage();

// Initialize Web3
const web3 = new Web3(process.env.BLOCKCHAIN_RPC_URL || 'http://127.0.0.1:7545');

// Import contract ABIs (you'll need to copy these from compiled contracts)
const DIDRegistryABI = require('./abis/DIDRegistry.json');
const EHRStorageABI = require('./abis/EHRStorage.json');
const AccessControlABI = require('./abis/AccessControl.json');

// Contract addresses (update after deployment)
const CONTRACT_ADDRESSES = {
  didRegistry: process.env.DID_REGISTRY_ADDRESS,
  ehrStorage: process.env.EHR_STORAGE_ADDRESS,
  accessControl: process.env.ACCESS_CONTROL_ADDRESS
};

// Initialize contracts
const didRegistryContract = new web3.eth.Contract(DIDRegistryABI, CONTRACT_ADDRESSES.didRegistry);
const ehrStorageContract = new web3.eth.Contract(EHRStorageABI, CONTRACT_ADDRESSES.ehrStorage);
const accessControlContract = new web3.eth.Contract(AccessControlABI, CONTRACT_ADDRESSES.accessControl);

// Admin account for sending transactions
const ADMIN_ACCOUNT = {
  address: process.env.ADMIN_ADDRESS,
  privateKey: process.env.ADMIN_PRIVATE_KEY
};

/**
 * Helper: Generate AES key
 */
function generateAESKey() {
  return crypto.randomBytes(32).toString('hex');
}

/**
 * Helper: Encrypt data with AES
 */
function encryptAES(data, key) {
  return CryptoJS.AES.encrypt(JSON.stringify(data), key).toString();
}

/**
 * Helper: Decrypt data with AES
 */
function decryptAES(encryptedData, key) {
  const bytes = CryptoJS.AES.decrypt(encryptedData, key);
  return JSON.parse(bytes.toString(CryptoJS.enc.Utf8));
}

/**
 * Helper: Encrypt AES key with RSA public key
 */
function encryptWithPublicKey(data, publicKey) {
  const key = new NodeRSA();
  key.importKey(publicKey, 'public');
  return key.encrypt(data, 'base64');
}

/**
 * Helper: Calculate SHA-256 hash
 */
function calculateHash(data) {
  return crypto.createHash('sha256').update(data).digest('hex');
}

/**
 * Helper: Send blockchain transaction
 */
async function sendTransaction(contract, method, params, from) {
  const gasEstimate = await method.estimateGas({ from });
  const gasPrice = await web3.eth.getGasPrice();
  
  const tx = {
    from,
    to: contract.options.address,
    gas: gasEstimate,
    gasPrice: gasPrice,
    data: method.encodeABI()
  };
  
  const signedTx = await web3.eth.accounts.signTransaction(tx, ADMIN_ACCOUNT.privateKey);
  return await web3.eth.sendSignedTransaction(signedTx.rawTransaction);
}

// ==================== CLOUD FUNCTIONS ====================

/**
 * Function: Create DID for new user
 */
exports.createDID = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }
    
    const { publicKey, role } = data;
    const userId = context.auth.uid;
    
    // Generate DID
    const did = `did:ehr:${userId}`;
    
    // Create DID on blockchain
    const method = didRegistryContract.methods.createDID(did, publicKey, role);
    const receipt = await sendTransaction(didRegistryContract, method, [did, publicKey, role], ADMIN_ACCOUNT.address);
    
    // Save to Firestore
    await db.collection('users').doc(userId).set({
      did,
      publicKey,
      role,
      address: context.auth.uid,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      blockchainTxHash: receipt.transactionHash
    }, { merge: true });
    
    return {
      success: true,
      did,
      txHash: receipt.transactionHash
    };
  } catch (error) {
    console.error('Error creating DID:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Function: Create EHR (Electronic Health Record)
 */
exports.createEHR = functions.https.onCall(async (data, context) => {
  try {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }
    
    const { patientDID, ehrData, metadata } = data;
    const doctorUserId = context.auth.uid;
    
    // Get doctor DID
    const doctorDoc = await db.collection('users').doc(doctorUserId).get();
    if (!doctorDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Doctor not found');
    }
    const doctorDID = doctorDoc.data().did;
    
    // Get patient's public key
    const patientQuery = await db.collection('users').where('did', '==', patientDID).get();
    if (patientQuery.empty) {
      throw new functions.https.HttpsError('not-found', 'Patient not found');
    }
    const patientPublicKey = patientQuery.docs[0].data().publicKey;
    
    // Generate record ID
    const recordId = `ehr_${uuidv4()}`;
    
    // Generate AES key and encrypt data
    const aesKey = generateAESKey();
    const encryptedData = encryptAES(ehrData, aesKey);
    
    // Calculate hash
    const dataHash = calculateHash(encryptedData);
    
    // Upload encrypted data to Firebase Storage
    const bucket = storage.bucket();
    const fileName = `ehr/${patientDID}/${recordId}.encrypted`;
    const file = bucket.file(fileName);
    
    await file.save(encryptedData, {
      metadata: {
        contentType: 'application/octet-stream',
        metadata: {
          recordId,
          patientDID,
          doctorDID,
          hash: dataHash
        }
      }
    });
    
    const storageURI = `gs://${bucket.name}/${fileName}`;
    
    // Encrypt AES key with patient's public key
    const encryptedAESKey = encryptWithPublicKey(aesKey, patientPublicKey);
    
    // Store on blockchain
    const method = ehrStorageContract.methods.createEHR(
      recordId,
      patientDID,
      doctorDID,
      dataHash,
      storageURI,
      encryptedAESKey,
      JSON.stringify(metadata)
    );
    
    const receipt = await sendTransaction(
      ehrStorageContract,
      method,
      [recordId, patientDID, doctorDID, dataHash, storageURI, encryptedAESKey, JSON.stringify(metadata)],
      ADMIN_ACCOUNT.address
    );
    
    // Save metadata to Firestore
    await db.collection('ehr_records').doc(recordId).set({
      recordId,
      patientDID,
      doctorDID,
      dataHash,
      storageURI,
      metadata,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      blockchainTxHash: receipt.transactionHash,
      isActive: true
    });
    
    return {
      success: true,
      recordId,
      dataHash,
      txHash: receipt.transactionHash
    };
  } catch (error) {
    console.error('Error creating EHR:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Function: Request access to EHR
 */
exports.requestAccess = functions.https.onCall(async (data, context) => {
  try {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }
    
    const { recordId, reason } = data;
    const doctorUserId = context.auth.uid;
    
    // Get doctor DID
    const doctorDoc = await db.collection('users').doc(doctorUserId).get();
    if (!doctorDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Doctor not found');
    }
    const doctorDID = doctorDoc.data().did;
    
    // Get record info
    const recordDoc = await db.collection('ehr_records').doc(recordId).get();
    if (!recordDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Record not found');
    }
    const patientDID = recordDoc.data().patientDID;
    
    // Generate request ID
    const requestId = `req_${uuidv4()}`;
    
    // Create request on blockchain
    const method = accessControlContract.methods.requestAccess(
      requestId,
      doctorDID,
      patientDID,
      recordId,
      reason
    );
    
    const receipt = await sendTransaction(
      accessControlContract,
      method,
      [requestId, doctorDID, patientDID, recordId, reason],
      ADMIN_ACCOUNT.address
    );
    
    // Save to Firestore
    await db.collection('access_requests').doc(requestId).set({
      requestId,
      doctorDID,
      patientDID,
      recordId,
      reason,
      status: 'PENDING',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      blockchainTxHash: receipt.transactionHash
    });
    
    // Send notification to patient
    const patientQuery = await db.collection('users').where('did', '==', patientDID).get();
    if (!patientQuery.empty) {
      const patientUserId = patientQuery.docs[0].id;
      await db.collection('notifications').add({
        userId: patientUserId,
        type: 'ACCESS_REQUEST',
        title: 'New Access Request',
        message: `Doctor ${doctorDID} requested access to your medical record`,
        data: { requestId, recordId },
        read: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp()
      });
    }
    
    return {
      success: true,
      requestId,
      txHash: receipt.transactionHash
    };
  } catch (error) {
    console.error('Error requesting access:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Function: Approve access request
 */
exports.approveAccess = functions.https.onCall(async (data, context) => {
  try {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }
    
    const { requestId, expiresAt } = data;
    const patientUserId = context.auth.uid;
    
    // Get request info
    const requestDoc = await db.collection('access_requests').doc(requestId).get();
    if (!requestDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Request not found');
    }
    
    const requestData = requestDoc.data();
    const { doctorDID, recordId } = requestData;
    
    // Verify patient owns this request
    const patientDoc = await db.collection('users').doc(patientUserId).get();
    if (patientDoc.data().did !== requestData.patientDID) {
      throw new functions.https.HttpsError('permission-denied', 'Not authorized');
    }
    
    // Get record from blockchain to get encrypted AES key
    const recordInfo = await ehrStorageContract.methods.getEHR(recordId).call();
    const encryptedAESKeyForPatient = recordInfo.encryptedAESKey;
    
    // Get doctor's public key
    const doctorQuery = await db.collection('users').where('did', '==', doctorDID).get();
    if (doctorQuery.empty) {
      throw new functions.https.HttpsError('not-found', 'Doctor not found');
    }
    const doctorPublicKey = doctorQuery.docs[0].data().publicKey;
    
    // For demo: In production, patient would decrypt with their private key and re-encrypt with doctor's public key
    // Here we simulate by storing a reference that doctor can use
    const encryptedAESKeyForDoctor = `encrypted_for_${doctorDID}_${encryptedAESKeyForPatient.substring(0, 20)}`;
    
    // Approve on blockchain
    const method = accessControlContract.methods.approveAccess(
      requestId,
      encryptedAESKeyForDoctor,
      expiresAt || 0
    );
    
    const receipt = await sendTransaction(
      accessControlContract,
      method,
      [requestId, encryptedAESKeyForDoctor, expiresAt || 0],
      ADMIN_ACCOUNT.address
    );
    
    // Update Firestore
    await db.collection('access_requests').doc(requestId).update({
      status: 'APPROVED',
      respondedAt: admin.firestore.FieldValue.serverTimestamp(),
      expiresAt: expiresAt || null,
      blockchainTxHash: receipt.transactionHash
    });
    
    // Create access grant document
    await db.collection('access_grants').doc(`${doctorDID}_${recordId}`).set({
      doctorDID,
      patientDID: requestData.patientDID,
      recordId,
      encryptedAESKeyForDoctor,
      isActive: true,
      grantedAt: admin.firestore.FieldValue.serverTimestamp(),
      expiresAt: expiresAt || null
    });
    
    return {
      success: true,
      txHash: receipt.transactionHash
    };
  } catch (error) {
    console.error('Error approving access:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Function: Revoke access
 */
exports.revokeAccess = functions.https.onCall(async (data, context) => {
  try {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }
    
    const { doctorDID, recordId } = data;
    const patientUserId = context.auth.uid;
    
    // Verify patient owns this record
    const recordDoc = await db.collection('ehr_records').doc(recordId).get();
    if (!recordDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Record not found');
    }
    
    const patientDoc = await db.collection('users').doc(patientUserId).get();
    if (patientDoc.data().did !== recordDoc.data().patientDID) {
      throw new functions.https.HttpsError('permission-denied', 'Not authorized');
    }
    
    // Revoke on blockchain
    const method = accessControlContract.methods.revokeAccess(doctorDID, recordId);
    const receipt = await sendTransaction(
      accessControlContract,
      method,
      [doctorDID, recordId],
      ADMIN_ACCOUNT.address
    );
    
    // Update Firestore
    await db.collection('access_grants').doc(`${doctorDID}_${recordId}`).update({
      isActive: false,
      revokedAt: admin.firestore.FieldValue.serverTimestamp()
    });
    
    return {
      success: true,
      txHash: receipt.transactionHash
    };
  } catch (error) {
    console.error('Error revoking access:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Function: Get EHR data (for authorized users)
 */
exports.getEHRData = functions.https.onCall(async (data, context) => {
  try {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }
    
    const { recordId } = data;
    const userId = context.auth.uid;
    
    // Get user DID
    const userDoc = await db.collection('users').doc(userId).get();
    if (!userDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'User not found');
    }
    const userDID = userDoc.data().did;
    
    // Get record info
    const recordDoc = await db.collection('ehr_records').doc(recordId).get();
    if (!recordDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Record not found');
    }
    const recordData = recordDoc.data();
    
    // Check if user is patient or has access
    let hasPermission = false;
    let aesKey = null;
    
    if (userDID === recordData.patientDID) {
      // User is the patient
      hasPermission = true;
      // Patient would decrypt with their private key (handled client-side)
    } else {
      // Check if doctor has access
      const accessGrantDoc = await db.collection('access_grants').doc(`${userDID}_${recordId}`).get();
      if (accessGrantDoc.exists && accessGrantDoc.data().isActive) {
        hasPermission = true;
      }
    }
    
    if (!hasPermission) {
      throw new functions.https.HttpsError('permission-denied', 'No access to this record');
    }
    
    // Log access on blockchain
    const method = accessControlContract.methods.logAccess(
      userDID,
      recordData.patientDID,
      recordId,
      'view'
    );
    
    await sendTransaction(
      accessControlContract,
      method,
      [userDID, recordData.patientDID, recordId, 'view'],
      ADMIN_ACCOUNT.address
    );
    
    // Get encrypted data from storage
    const bucket = storage.bucket();
    const file = bucket.file(recordData.storageURI.replace(`gs://${bucket.name}/`, ''));
    const [contents] = await file.download();
    
    return {
      success: true,
      recordId,
      encryptedData: contents.toString(),
      dataHash: recordData.dataHash,
      metadata: recordData.metadata
    };
  } catch (error) {
    console.error('Error getting EHR data:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Function: Verify EHR integrity
 */
exports.verifyEHRIntegrity = functions.https.onCall(async (data, context) => {
  try {
    const { recordId, dataHash } = data;
    
    // Verify on blockchain
    const isValid = await ehrStorageContract.methods.verifyEHRHash(recordId, dataHash).call();
    
    return {
      success: true,
      isValid,
      recordId,
      providedHash: dataHash
    };
  } catch (error) {
    console.error('Error verifying integrity:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Function: Get access logs for patient
 */
exports.getAccessLogs = functions.https.onCall(async (data, context) => {
  try {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }
    
    const userId = context.auth.uid;
    
    // Get patient DID
    const userDoc = await db.collection('users').doc(userId).get();
    if (!userDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'User not found');
    }
    const patientDID = userDoc.data().did;
    
    // Get logs from blockchain
    const logs = await accessControlContract.methods.getAccessLogs(patientDID).call();
    
    return {
      success: true,
      logs: logs.map(log => ({
        doctorDID: log.doctorDID,
        recordId: log.recordId,
        accessedAt: log.accessedAt,
        action: log.action
      }))
    };
  } catch (error) {
    console.error('Error getting access logs:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});
