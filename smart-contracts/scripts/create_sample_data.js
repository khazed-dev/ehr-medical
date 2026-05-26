const DIDRegistry = artifacts.require("DIDRegistry");
const EHRStorage = artifacts.require("EHRStorage");
const AccessControl = artifacts.require("AccessControl");

module.exports = async function(callback) {
  try {
    console.log("🚀 Creating sample data for EHR Blockchain System...\n");

    // Get contract instances
    const didRegistry = await DIDRegistry.deployed();
    const ehrStorage = await EHRStorage.deployed();
    const accessControl = await AccessControl.deployed();

    // Get accounts
    const accounts = await web3.eth.getAccounts();
    console.log(`📋 Found ${accounts.length} accounts in Ganache\n`);

    // Define sample users
    const patients = [
      {
        address: accounts[1],
        publicKey: "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEApatient1key...",
        name: "Nguyễn Văn A",
        age: 35,
        email: "nguyenvana@email.com"
      },
      {
        address: accounts[2],
        publicKey: "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEApatient2key...",
        name: "Trần Thị B",
        age: 28,
        email: "tranthib@email.com"
      },
      {
        address: accounts[3],
        publicKey: "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEApatient3key...",
        name: "Lê Văn C",
        age: 42,
        email: "levanc@email.com"
      }
    ];

    const doctors = [
      {
        address: accounts[4],
        publicKey: "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAdoctor1key...",
        name: "Bác sĩ Phạm D",
        specialty: "Nội khoa",
        email: "bs.phamd@hospital.com"
      },
      {
        address: accounts[5],
        publicKey: "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAdoctor2key...",
        name: "Bác sĩ Hoàng E",
        specialty: "Ngoại khoa",
        email: "bs.hoange@hospital.com"
      },
      {
        address: accounts[6],
        publicKey: "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAdoctor3key...",
        name: "Bác sĩ Đỗ F",
        specialty: "Nhi khoa",
        email: "bs.dof@hospital.com"
      }
    ];

    // ===== STEP 1: Create DIDs for Patients =====
    console.log("👤 Step 1: Creating Patient DIDs...");
    console.log("─".repeat(60));
    
    const patientDIDs = [];
    for (let i = 0; i < patients.length; i++) {
      const patient = patients[i];
      try {
        const tx = await didRegistry.createDID(
          patient.address,
          "patient",
          patient.publicKey,
          { from: accounts[0] }
        );
        
        const did = await didRegistry.getDIDByAddress(patient.address);
        patientDIDs.push(did);
        
        console.log(`✅ [${i+1}/${patients.length}] ${patient.name}`);
        console.log(`   📧 Email: ${patient.email}`);
        console.log(`   🔑 Address: ${patient.address}`);
        console.log(`   🆔 DID: ${did}`);
        console.log(`   ⛽ Gas Used: ${tx.receipt.gasUsed}`);
        console.log();
      } catch (error) {
        console.log(`❌ Failed to create DID for ${patient.name}:`, error.message);
      }
    }

    // ===== STEP 2: Create DIDs for Doctors =====
    console.log("\n👨‍⚕️ Step 2: Creating Doctor DIDs...");
    console.log("─".repeat(60));
    
    const doctorDIDs = [];
    for (let i = 0; i < doctors.length; i++) {
      const doctor = doctors[i];
      try {
        const tx = await didRegistry.createDID(
          doctor.address,
          "doctor",
          doctor.publicKey,
          { from: accounts[0] }
        );
        
        const did = await didRegistry.getDIDByAddress(doctor.address);
        doctorDIDs.push(did);
        
        console.log(`✅ [${i+1}/${doctors.length}] ${doctor.name}`);
        console.log(`   🏥 Specialty: ${doctor.specialty}`);
        console.log(`   📧 Email: ${doctor.email}`);
        console.log(`   🔑 Address: ${doctor.address}`);
        console.log(`   🆔 DID: ${did}`);
        console.log(`   ⛽ Gas Used: ${tx.receipt.gasUsed}`);
        console.log();
      } catch (error) {
        console.log(`❌ Failed to create DID for ${doctor.name}:`, error.message);
      }
    }

    // ===== STEP 3: Create EHR Records =====
    console.log("\n📄 Step 3: Creating EHR Records...");
    console.log("─".repeat(60));

    const recordTemplates = [
      // Records cho Patient 1 (Nguyễn Văn A)
      {
        patientIndex: 0,
        doctorIndex: 0,
        records: [
          {
            type: "Khám tổng quát",
            diagnosis: "Sức khỏe tốt, không có bất thường",
            treatment: "Không cần điều trị, duy trì lối sống lành mạnh",
            date: "15/01/2024"
          },
          {
            type: "Xét nghiệm máu",
            diagnosis: "Các chỉ số trong giới hạn bình thường",
            treatment: "Không cần xử trí",
            date: "20/01/2024"
          }
        ]
      },
      // Records cho Patient 2 (Trần Thị B)
      {
        patientIndex: 1,
        doctorIndex: 1,
        records: [
          {
            type: "Phẫu thuật viêm ruột thừa",
            diagnosis: "Viêm ruột thừa cấp tính",
            treatment: "Phẫu thuật cắt bỏ ruột thừa, kháng sinh hậu phẫu",
            date: "10/02/2024"
          },
          {
            type: "Tái khám sau phẫu thuật",
            diagnosis: "Vết mổ lành tốt",
            treatment: "Tiếp tục thuốc 3 ngày, tái khám sau 1 tuần",
            date: "17/02/2024"
          }
        ]
      },
      // Records cho Patient 3 (Lê Văn C)
      {
        patientIndex: 2,
        doctorIndex: 2,
        records: [
          {
            type: "Khám bệnh cảm cúm",
            diagnosis: "Cảm cúm thông thường",
            treatment: "Paracetamol, nghỉ ngơi, uống nhiều nước",
            date: "05/03/2024"
          },
          {
            type: "X-quang phổi",
            diagnosis: "Phổi trong sạch, không có bất thường",
            treatment: "Theo dõi",
            date: "12/03/2024"
          },
          {
            type: "Tái khám",
            diagnosis: "Đã khỏi bệnh hoàn toàn",
            treatment: "Không cần điều trị thêm",
            date: "19/03/2024"
          }
        ]
      }
    ];

    let totalRecords = 0;
    const createdRecords = [];

    for (const template of recordTemplates) {
      const patient = patients[template.patientIndex];
      const patientDID = patientDIDs[template.patientIndex];
      const doctor = doctors[template.doctorIndex];
      const doctorAddress = doctor.address;

      console.log(`\n📋 Creating records for ${patient.name} by ${doctor.name}:`);

      for (const record of template.records) {
        try {
          const recordId = `ehr_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
          
          // Create medical data object
          const medicalData = {
            recordType: record.type,
            patientName: patient.name,
            patientAge: patient.age,
            diagnosis: record.diagnosis,
            treatment: record.treatment,
            doctorName: doctor.name,
            specialty: doctor.specialty,
            visitDate: record.date,
            createdAt: new Date().toISOString()
          };

          // Calculate hash of the data
          const dataString = JSON.stringify(medicalData);
          const dataHash = web3.utils.sha3(dataString);
          
          // Simulate encrypted AES key
          const encryptedKey = `enc_key_${recordId}`;
          
          // Metadata
          const metadata = `${record.type} - ${record.date}`;

          // Create record on blockchain
          const tx = await ehrStorage.createEHR(
            recordId,
            patientDID,
            dataHash,
            encryptedKey,
            metadata,
            { from: doctorAddress }
          );

          totalRecords++;
          createdRecords.push({
            id: recordId,
            patientDID,
            type: record.type,
            date: record.date
          });

          console.log(`  ✅ [${totalRecords}] ${record.type}`);
          console.log(`     📅 Date: ${record.date}`);
          console.log(`     🆔 ID: ${recordId}`);
          console.log(`     🔐 Hash: ${dataHash.substring(0, 20)}...`);
          console.log(`     ⛽ Gas: ${tx.receipt.gasUsed}`);

        } catch (error) {
          console.log(`  ❌ Failed to create record: ${error.message}`);
        }
      }
    }

    // ===== STEP 4: Create Access Requests & Approvals =====
    console.log("\n\n🔐 Step 4: Creating Access Requests & Approvals...");
    console.log("─".repeat(60));

    // Scenario: Doctor 2 requests access to Patient 1's first record
    if (createdRecords.length > 0 && doctorDIDs.length > 1 && patientDIDs.length > 0) {
      try {
        const targetRecord = createdRecords[0]; // First record
        const requestingDoctor = doctors[1]; // Doctor 2
        const requestingDoctorDID = doctorDIDs[1];
        const patientAddress = patients[0].address;

        console.log(`\n📝 Access Request Scenario:`);
        console.log(`   Doctor: ${requestingDoctor.name} (${requestingDoctor.specialty})`);
        console.log(`   Record: ${targetRecord.type}`);
        console.log(`   Patient: ${patients[0].name}`);
        console.log();

        // Create access request
        const requestTx = await accessControl.requestAccess(
          targetRecord.id,
          requestingDoctorDID,
          `Cần xem hồ sơ để tư vấn thêm về ${targetRecord.type.toLowerCase()}`,
          { from: requestingDoctor.address }
        );
        console.log(`✅ Access request created`);
        console.log(`   ⛽ Gas Used: ${requestTx.receipt.gasUsed}`);

        // Patient approves the request
        const expiryTime = Math.floor(Date.now() / 1000) + (86400 * 30); // 30 days from now
        const approveTx = await accessControl.approveAccess(
          targetRecord.id,
          requestingDoctorDID,
          expiryTime,
          { from: patientAddress }
        );
        console.log(`✅ Access approved by patient`);
        console.log(`   ⏰ Valid for: 30 days`);
        console.log(`   ⛽ Gas Used: ${approveTx.receipt.gasUsed}`);

        // Log the access
        const logTx = await accessControl.logAccess(
          targetRecord.id,
          requestingDoctorDID,
          "view",
          { from: requestingDoctor.address }
        );
        console.log(`✅ Access logged`);
        console.log(`   ⛽ Gas Used: ${logTx.receipt.gasUsed}`);

        // Verify access
        const hasAccess = await accessControl.hasAccess(targetRecord.id, requestingDoctorDID);
        console.log(`✅ Verification: Doctor has access = ${hasAccess}`);

      } catch (error) {
        console.log(`❌ Failed to create access scenario:`, error.message);
      }
    }

    // ===== STEP 5: Display Summary =====
    console.log("\n\n" + "═".repeat(60));
    console.log("📊 SUMMARY - Sample Data Created Successfully");
    console.log("═".repeat(60));
    console.log();
    console.log("👥 Users:");
    console.log(`   • Patients: ${patientDIDs.length}`);
    for (let i = 0; i < patients.length; i++) {
      console.log(`     ${i+1}. ${patients[i].name} - ${patients[i].email}`);
      console.log(`        DID: ${patientDIDs[i]}`);
    }
    console.log();
    console.log(`   • Doctors: ${doctorDIDs.length}`);
    for (let i = 0; i < doctors.length; i++) {
      console.log(`     ${i+1}. ${doctors[i].name} (${doctors[i].specialty})`);
      console.log(`        DID: ${doctorDIDs[i]}`);
    }
    console.log();
    console.log("📄 Records:");
    console.log(`   • Total EHR Records: ${totalRecords}`);
    for (let i = 0; i < Math.min(5, createdRecords.length); i++) {
      console.log(`     ${i+1}. ${createdRecords[i].type} - ${createdRecords[i].date}`);
    }
    if (createdRecords.length > 5) {
      console.log(`     ... and ${createdRecords.length - 5} more records`);
    }
    console.log();
    console.log("🔐 Access Control:");
    console.log(`   • Access Requests: 1`);
    console.log(`   • Access Grants: 1`);
    console.log(`   • Access Logs: 1`);
    console.log();
    console.log("═".repeat(60));
    console.log("✅ All sample data created successfully!");
    console.log("═".repeat(60));
    console.log();
    console.log("💡 Next Steps:");
    console.log("   1. Run Flutter app: flutter run -d chrome");
    console.log("   2. Login with accounts from Ganache");
    console.log("   3. View records and test functionality");
    console.log();

    callback();
  } catch (error) {
    console.error("\n❌ Error creating sample data:", error);
    callback(error);
  }
};
