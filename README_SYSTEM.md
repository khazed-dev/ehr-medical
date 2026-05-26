
## 🎯 TỔNG QUAN

Hệ thống quản lý hồ sơ y tế phi tập trung (Decentralized EHR) là một giải pháp bảo mật cao sử dụng công nghệ Blockchain và Flutter, cho phép:

- **Bệnh nhân** toàn quyền kiểm soát và quản lý dữ liệu y tế cá nhân
- **Bác sĩ/Bệnh viện** tạo, cập nhật và truy cập hồ sơ với sự cho phép của bệnh nhân
- **Blockchain** đảm bảo tính minh bạch, bất biến và có thể kiểm toán
- **AI Classification** tự động phân loại hồ sơ y tế bằng Gemini AI


## 🎯 TÍNH NĂNG CHÍNH

### Dành cho Bệnh Nhân

✅ Xem toàn bộ hồ sơ y tế cá nhân  
✅ Quản lý yêu cầu truy cập từ bác sĩ  
✅ Cấp/thu hồi quyền truy cập hồ sơ  
✅ Xem lịch sử truy cập (ai, khi nào, hồ sơ nào)  
✅ Xác minh tính toàn vẹn của hồ sơ  


### Dành cho Bác Sĩ

✅ Tạo hồ sơ y tế mới cho bệnh nhân  
✅ Yêu cầu quyền truy cập hồ sơ  
✅ Xem và cập nhật hồ sơ được phép truy cập  
✅ AI tự động phân loại loại hồ sơ  
✅ Xuất hồ sơ dưới dạng PDF  
✅ Xem danh sách bệnh nhân và lịch sử điều trị  

---

## 🏗️ KIẾN TRÚC HỆ THỐNG

### Mô hình Hybrid Blockchain

```
┌─────────────────────────────────────────────────────────────┐
│                    FLUTTER APPLICATION                       │
│  ┌─────────────────┐              ┌─────────────────┐      │
│  │  Patient App    │              │   Doctor App    │      │
│  │  - View Records │              │  - Create Record│      │
│  │  - Manage Access│              │  - Request Access│     │
│  │  - View Logs    │              │  - View Patients│      │
│  └────────┬────────┘              └────────┬────────┘      │
└───────────┼──────────────────────────────┼────────────────┘
            │                               │
            ├───────────────┬───────────────┤
            │               │               │
┌───────────▼─────┐  ┌──────▼──────┐  ┌────▼───────────┐
│   FIREBASE      │  │  BLOCKCHAIN  │  │  ENCRYPTION    │
│   - Auth        │  │  - Ethereum  │  │  - AES-256     │
│   - Firestore   │  │  - Ganache   │  │  - RSA-2048    │
│   - Storage     │  │  - Solidity  │  │  - SHA-256     │
│   - Functions   │  │  - Web3      │  │                │
└─────────────────┘  └──────────────┘  └────────────────┘
```

### Phân tách dữ liệu On-chain và Off-chain

| Loại dữ liệu | Lưu trữ | Lý do |
|--------------|---------|-------|
| **Hash hồ sơ** | 🔗 Blockchain | Đảm bảo tính toàn vẹn, bất biến |
| **Quyền truy cập** | 🔗 Blockchain | Minh bạch, không thể chỉnh sửa |
| **DID** | 🔗 Blockchain | Danh tính phi tập trung |
| **Audit logs** | 🔗 Blockchain | Lịch sử truy cập bất biến |
| **Dữ liệu mã hóa** | ☁️ Firebase Storage | Tiết kiệm gas, dễ truy xuất |
| **Metadata** | ☁️ Firestore | Query nhanh, real-time |
| **User info** | ☁️ Firestore | Thông tin bổ sung |
| **Private keys** | 📱 Local Device | Bảo mật tối đa |

---

## � CÀI ĐẶT VÀ CHẠY DỰ ÁN

### ✅ Yêu cầu hệ thống

- Node.js >= 18.0
- Flutter SDK >= 3.0
- Ganache >= 2.7.0
- Truffle (`npm install -g truffle`)
- Firebase CLI (`npm install -g firebase-tools`)
- Git

### 📍 BƯỚC 1: Clone và Cài Dependencies 

```powershell
# Clone repository
git clone <repository-url>
cd ehr-blockchain-system

# Cài dependencies cho Smart Contracts
cd smart-contracts
npm install

# Cài dependencies cho Firebase Functions
cd ..\firebase-functions\functions
npm install

# Cài dependencies cho Flutter App
cd ..\..\flutter_application_main
flutter pub get
```

### 📍 BƯỚC 2: Khởi động Ganache 

**Mở Terminal 1 (PowerShell):**

```powershell
# Chạy Ganache trên port 7545
ganache --port 7545 --networkId 1337 --deterministic
```

**⚠️ Quan trọng:** Lưu lại thông tin account đầu tiên:
```
Account (0): 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
Private Key: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```

**💡 Giữ terminal này mở trong suốt quá trình phát triển!**

### 📍 BƯỚC 3: Deploy Smart Contracts

**Mở Terminal 2 (PowerShell):**

```powershell
cd ehr-blockchain-system\smart-contracts

# Compile contracts
truffle compile

# Deploy lên Ganache
truffle migrate --reset --network development
```

**📝 Lưu lại Contract Addresses từ output:**
```
DIDRegistry deployed at:     0x5FbDB2315678afecb367f032d93F642f64180aa3
EHRStorage deployed at:      0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
AccessControl deployed at:   0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0
```

### 📍 BƯỚC 4: Cấu hình Flutter App 

#### A. Copy Contract ABIs

```powershell
cd ..\flutter_application_main

# Tạo thư mục assets/contracts
New-Item -ItemType Directory -Force -Path "assets\contracts"

# Copy ABI files
Copy-Item "..\smart-contracts\build\contracts\DIDRegistry.json" -Destination "assets\contracts\"
Copy-Item "..\smart-contracts\build\contracts\EHRStorage.json" -Destination "assets\contracts\"
Copy-Item "..\smart-contracts\build\contracts\AccessControl.json" -Destination "assets\contracts\"
```

#### B. Cập nhật Blockchain Config

Mở file: `flutter_application_main\lib\config\blockchain_config.dart`

Thay thế thông tin contract addresses:

```dart
class BlockchainConfig {
  // Ganache local network
  static const String rpcUrl = 'http://127.0.0.1:7545';
  static const int chainId = 1337;
  
  // Admin account từ Ganache
  static const String privateKey = '0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80';
  static const String adminAddress = '0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266';
  
  // Contract addresses (lấy từ bước 3)
  static const String didRegistryAddress = '0x5FbDB2315678afecb367f032d93F642f64180aa3';
  static const String ehrStorageAddress = '0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512';
  static const String accessControlAddress = '0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0';
}
```

### 📍 BƯỚC 5: Cấu hình Firebase (5 phút)

#### A. Tạo Firebase Project

1. Truy cập [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" → Nhập tên: `ehr-blockchain-app`
3. Enable Google Analytics (optional)

#### B. Thêm Firebase vào Flutter App

**Trong Firebase Console:**
1. Click ⚙️ → Project Settings → Your apps
2. Click iOS/Android/Web icon để thêm platform
3. Download `google-services.json` (Android) và `GoogleService-Info.plist` (iOS)
4. Copy files vào:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`

**Hoặc sử dụng FlutterFire CLI:**

```powershell
cd flutter_application_main

# Cài FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```

#### C. Enable Firebase Services

**Trong Firebase Console:**

1. **Authentication:**
   - Build → Authentication → Get started
   - Enable "Email/Password"
   - Enable "Google" (optional)

2. **Firestore Database:**
   - Build → Firestore Database → Create database
   - Chọn "Start in test mode"
   - Chọn region gần nhất

3. **Storage:**
   - Build → Storage → Get started
   - Chọn "Start in test mode"

#### D. Deploy Firestore Rules

```powershell
cd ..\firebase-functions

# Login Firebase
firebase login

# Select project
firebase use ehr-blockchain-app

# Deploy rules
firebase deploy --only firestore:rules,storage
```

#### E. Setup Cloud Functions (Optional)

```powershell
cd functions
npm install

# Deploy functions
firebase deploy --only functions
```

### 📍 BƯỚC 6: Chạy Flutter App (2 phút)

**Mở Terminal 3 (PowerShell):**

```powershell
cd ehr-blockchain-system\flutter_application_main

# Chạy trên Chrome (Web)
flutter run -d chrome

# Hoặc chạy trên Android Emulator
flutter run -d emulator-5554

# Hoặc chạy trên iOS Simulator (Mac only)
flutter run -d simulator
```

**✅ App sẽ mở và hiển thị splash screen!**

### 📍 BƯỚC 7: Tạo Dữ Liệu Mẫu (Optional - 2 phút)

Để test app với dữ liệu mẫu:

```powershell
cd ..\smart-contracts

# Chạy script tạo sample data
truffle exec scripts\create_sample_data.js --network development
```

**Kết quả:**
```
✅ Sample data created:
   • 3 Patients
   • 3 Doctors
   • 7 EHR Records
   • Access requests and grants
```

---

## 🎉 HOÀN THÀNH!



### Test App:

1. **Đăng ký tài khoản:** Click "Register" → Chọn role (Patient/Doctor)
2. **Xem demo:** Navigate qua các screens
3. **Test blockchain:** Mọi action sẽ ghi lên Ganache

---

## 📁 CẤU TRÚC DỰ ÁN

```
ehr-blockchain-system/
│
├── 📄 README.md                          # Tài liệu chính (file này)
├── 📄 .gitignore                         # Git ignore rules
├── 📄 firebase.json                      # Firebase configuration
├── 📄 firestore.rules                    # Firestore security rules
├── 📄 storage.rules                      # Storage security rules
│
├── 📁 smart-contracts/                   # Smart Contracts Layer
│   ├── 📁 contracts/                     # Solidity contracts
│   │   ├── DIDRegistry.sol              # Quản lý DIDs
│   │   ├── EHRStorage.sol               # Lưu hash hồ sơ
│   │   └── AccessControl.sol            # Quản lý quyền truy cập
│   ├── 📁 migrations/                    # Deployment scripts
│   │   └── 1_deploy_contracts.js
│   ├── 📁 build/contracts/               # Compiled ABIs (auto-generated)
│   ├── 📁 test/                          # Contract tests
│   ├── 📄 truffle-config.js             # Truffle configuration
│   └── 📄 package.json
│
├── 📁 firebase-functions/                # Backend Layer
│   ├── 📁 functions/
│   │   ├── 📄 index.js                  # Cloud Functions
│   │   └── 📄 package.json
│   ├── 📄 firebase.json
│   ├── 📄 firestore.rules
│   └── 📄 storage.rules
│
└── 📁 flutter_application_main/          # Frontend Layer
    ├── 📁 lib/
    │   ├── 📄 main.dart                 # App entry point
    │   ├── 📄 firebase_options.dart     # Firebase config
    │   │
    │   ├── 📁 config/                    # Configuration
    │   │   └── blockchain_config.dart   # Blockchain settings
    │   │
    │   ├── 📁 models/                    # Data Models
    │   │   ├── user_model.dart
    │   │   ├── ehr_record_model.dart
    │   │   └── access_request_model.dart
    │   │
    │   ├── 📁 services/                  # Business Logic
    │   │   ├── web3_service.dart        # Blockchain interaction
    │   │   ├── firebase_service.dart    # Firebase operations
    │   │   ├── encryption_service.dart  # Encryption/Decryption
    │   │   └── auth_service.dart        # Authentication
    │   │
    │   ├── 📁 providers/                 # State Management (Riverpod)
    │   │   ├── auth_provider.dart
    │   │   ├── user_provider.dart
    │   │   ├── ehr_provider.dart
    │   │   └── access_provider.dart
    │   │
    │   ├── 📁 screens/                   # UI Screens
    │   │   ├── 📁 auth/
    │   │   │   ├── splash_screen.dart
    │   │   │   ├── login_screen.dart
    │   │   │   └── register_screen.dart
    │   │   ├── 📁 patient/
    │   │   │   ├── patient_home_screen.dart
    │   │   │   ├── records_list_screen.dart
    │   │   │   ├── access_management_screen.dart
    │   │   │   └── access_logs_screen.dart
    │   │   └── 📁 doctor/
    │   │       ├── doctor_home_screen.dart
    │   │       ├── create_record_screen.dart
    │   │       ├── patients_list_screen.dart
    │   │       └── request_access_screen.dart
    │   │
    │   ├── 📁 widgets/                   # Reusable Widgets
    │   │   ├── record_card.dart
    │   │   ├── access_request_card.dart
    │   │   └── custom_button.dart
    │   │
    │   └── 📁 utils/                     # Utilities
    │       ├── constants.dart
    │       ├── helpers.dart
    │       └── ai_classification_helper.dart
    │
    ├── 📁 assets/                        # Static Assets
    │   ├── 📁 contracts/                 # Contract ABIs
    │   │   ├── DIDRegistry.json
    │   │   ├── EHRStorage.json
    │   │   └── AccessControl.json
    │   ├── 📁 images/
    │   └── 📁 icons/
    │
    ├── 📁 android/                       # Android platform
    ├── 📁 ios/                           # iOS platform
    ├── 📁 web/                           # Web platform
    ├── 📄 pubspec.yaml                   # Flutter dependencies
    └── 📄 README.md
```

---

## 📖 HƯỚNG DẪN SỬ DỤNG

### 👤 Dành cho Bệnh Nhân

#### 1. Đăng ký và Đăng nhập

```
1. Mở app → Màn hình chào
2. Click "Register" → Chọn "Patient"
3. Nhập email, password
4. Hệ thống tự động:
   - Tạo tài khoản Firebase
   - Generate RSA keypair (2048-bit)
   - Tạo DID trên blockchain
   - Lưu public key trên blockchain
5. Đăng nhập bằng email/password hoặc Google
```

#### 2. Xem Hồ Sơ Y Tế

```
Dashboard → "My Records"
• Xem danh sách tất cả hồ sơ
• Filter theo loại: Khám tổng quát, Xét nghiệm, X-quang, v.v.
• Sort theo ngày
• Search theo tiêu đề
```

**Click vào một hồ sơ để xem chi tiết:**
- Thông tin bệnh nhân
- Chẩn đoán
- Đơn thuốc
- Kết quả xét nghiệm
- Bác sĩ điều trị
- Ngày khám
- Xác minh hash (verify integrity)

#### 3. Quản Lý Quyền Truy Cập

**A. Xem Yêu Cầu Truy Cập:**

```
"Access Requests" Tab
• Xem yêu cầu từ bác sĩ
• Thông tin: Bác sĩ nào, hồ sơ nào, lý do
• Quyết định: Approve / Reject
```

**B. Phê Duyệt Yêu Cầu:**

```
1. Click vào request
2. Xem thông tin chi tiết
3. Chọn thời hạn (optional):
   - 1 ngày
   - 1 tuần
   - 1 tháng
   - Vô thời hạn
4. Click "Approve"
5. Hệ thống:
   - Re-encrypt AES key cho doctor
   - Ghi lên blockchain
   - Notify doctor
```

**C. Thu Hồi Quyền:**

```
"Access Management" Tab
• Xem danh sách bác sĩ đã cấp quyền
• Click "Revoke" để thu hồi
• Confirm → Ghi lên blockchain
```

#### 4. Xem Lịch Sử Truy Cập

```
"Access History" Tab
• Ai: Bác sĩ nào
• Khi nào: Timestamp
• Hồ sơ nào: Record title
• Hành động: View, Download
• Xác minh: Transaction hash trên blockchain
```

#### 5. Chia Sẻ Hồ Sơ (QR Code)

```
Chọn hồ sơ → "Share" → Generate QR
• QR chứa: Record ID + Patient DID
• Bác sĩ quét QR → Tự động request access
```

---

### 👨‍⚕️ Dành cho Bác Sĩ

#### 1. Đăng Ký và Xác Minh

```
1. Register → Chọn "Doctor"
2. Nhập thông tin:
   - Email, Password
   - Họ tên
   - Chứng chỉ hành nghề
   - Chuyên khoa
   - Bệnh viện
3. Chờ admin xác minh (trong production)
4. Đăng nhập sau khi verified
```

#### 2. Tạo Hồ Sơ Y Tế Mới

```
"Create Record" Screen
```

**Bước 1: Thông Tin Bệnh Nhân**
- Nhập DID hoặc quét QR của bệnh nhân
- Hoặc search trong hệ thống
- Xác nhận thông tin bệnh nhân

**Bước 2: Thông Tin Y Tế**
```dart
• Tiêu đề: "Khám tổng quát"
• Loại hồ sơ: Chọn từ dropdown (AI suggest)
  - 🩸 Xét nghiệm máu
  - 🔬 Chẩn đoán hình ảnh
  - 💊 Toa thuốc
  - 🏥 Khám tổng quát
  - 🛏️ Hồ sơ nhập viện
• Ngày khám: Date picker
```

**Bước 3: Nội Dung**
```
• Chẩn đoán: Text area
• Triệu chứng: Text area
• Điều trị: Text area
• Đơn thuốc: List
• Kết quả xét nghiệm: JSON/File upload
• Ghi chú: Text area
```

**Bước 4: Xác Nhận và Lưu**
```
1. Review tất cả thông tin
2. Click "Create Record"
3. Hệ thống:
   - Generate AES key
   - Encrypt data với AES-256
   - Calculate SHA-256 hash
   - Upload encrypted file to Storage
   - Encrypt AES key với patient public key
   - Ghi hash + metadata lên blockchain
   - Save metadata to Firestore
4. Show success với transaction hash
```

#### 3. Yêu Cầu Truy Cập Hồ Sơ

```
"Request Access" Screen
```

**Cách 1: Search Patient**
```
1. Nhập Patient DID hoặc email
2. Hệ thống show danh sách hồ sơ
3. Chọn hồ sơ cần xem
4. Nhập lý do yêu cầu
5. Submit → Ghi lên blockchain
```

**Cách 2: Scan QR Code**
```
1. Click "Scan QR"
2. Quét QR từ patient
3. Tự động điền thông tin
4. Nhập lý do → Submit
```

#### 4. Xem Hồ Sơ Được Cấp Quyền

```
"My Patients" Tab
• Danh sách bệnh nhân đã cấp quyền
• Click patient → Xem records
• Click record → Decrypt và hiển thị
```

**Quá trình xem hồ sơ:**
```
1. Check permission (blockchain + Firestore)
2. Download encrypted file từ Storage
3. Get encrypted AES key (cho doctor)
4. Decrypt AES key bằng doctor private key
5. Decrypt data bằng AES key
6. Verify hash integrity
7. Display data
8. Log access lên blockchain
```

#### 5. Cập Nhật Hồ Sơ

```
Chọn record → "Update" (nếu có quyền)
• Thêm ghi chú mới
• Upload kết quả xét nghiệm bổ sung
• Cập nhật đơn thuốc
• Lưu → Re-encrypt và update blockchain
```

#### 6. Xuất PDF

```
View record → "Export PDF"
• Generate PDF với đầy đủ thông tin
• Include QR code verification
• Watermark với blockchain hash
• Download hoặc share
```

---

## 🔐 API VÀ SMART CONTRACTS

### Smart Contracts API

#### 1. DIDRegistry Contract

**createDID()**
```solidity
function createDID(
    string memory _did,
    string memory _publicKey,
    string memory _role
) public
```
- **Mô tả**: Tạo DID mới cho user
- **Parameters**:
  - `_did`: DID string (e.g., "did:ehr:user123")
  - `_publicKey`: RSA public key (PEM format)
  - `_role`: "patient" hoặc "doctor"
- **Events**: `DIDCreated(did, owner, role)`

**getDIDByAddress()**
```solidity
function getDIDByAddress(address _address) 
    public view returns (
        string memory did,
        string memory publicKey,
        string memory role,
        uint256 createdAt,
        bool isActive
    )
```
- **Mô tả**: Lấy thông tin DID từ address
- **Returns**: DID document

**isValidDID()**
```solidity
function isValidDID(string memory _did) 
    public view returns (bool)
```
- **Mô tả**: Kiểm tra DID có active không

#### 2. EHRStorage Contract

**createEHR()**
```solidity
function createEHR(
    string memory _recordId,
    string memory _patientDID,
    string memory _doctorDID,
    string memory _dataHash,
    string memory _storageURI,
    string memory _encryptedAESKey,
    string memory _metadata
) public
```
- **Mô tả**: Tạo hồ sơ y tế mới
- **Parameters**:
  - `_recordId`: UUID của record
  - `_patientDID`: DID của bệnh nhân
  - `_doctorDID`: DID của bác sĩ
  - `_dataHash`: SHA-256 hash của encrypted data
  - `_storageURI`: Firebase Storage URL
  - `_encryptedAESKey`: AES key encrypted với patient public key
  - `_metadata`: JSON string (title, type, date, etc.)
- **Events**: `EHRCreated(recordId, patientDID, doctorDID)`

**getEHR()**
```solidity
function getEHR(string memory _recordId) 
    public view returns (EHRRecord memory)
```
- **Mô tả**: Lấy thông tin hồ sơ
- **Returns**: EHRRecord struct

**verifyEHRHash()**
```solidity
function verifyEHRHash(
    string memory _recordId,
    string memory _dataHash
) public view returns (bool)
```
- **Mô tả**: Verify tính toàn vẹn của data
- **Returns**: true nếu hash khớp

#### 3. AccessControl Contract

**requestAccess()**
```solidity
function requestAccess(
    string memory _requestId,
    string memory _doctorDID,
    string memory _patientDID,
    string memory _recordId,
    string memory _reason
) public
```
- **Mô tả**: Bác sĩ yêu cầu truy cập hồ sơ
- **Events**: `AccessRequested(requestId, doctorDID, recordId)`

**approveAccess()**
```solidity
function approveAccess(
    string memory _requestId,
    string memory _encryptedAESKeyForDoctor,
    uint256 _expiresAt
) public
```
- **Mô tả**: Bệnh nhân phê duyệt yêu cầu
- **Parameters**:
  - `_encryptedAESKeyForDoctor`: AES key encrypted với doctor public key
  - `_expiresAt`: Timestamp hết hạn (0 = vô thời hạn)
- **Events**: `AccessApproved(requestId, expiresAt)`

**revokeAccess()**
```solidity
function revokeAccess(
    string memory _doctorDID,
    string memory _recordId
) public
```
- **Mô tả**: Thu hồi quyền truy cập
- **Events**: `AccessRevoked(doctorDID, recordId)`

**hasAccess()**
```solidity
function hasAccess(
    string memory _doctorDID,
    string memory _recordId
) public view returns (bool)
```
- **Mô tả**: Kiểm tra bác sĩ có quyền truy cập không
- **Returns**: true nếu có quyền và chưa hết hạn

**logAccess()**
```solidity
function logAccess(
    string memory _doctorDID,
    string memory _patientDID,
    string memory _recordId,
    string memory _action
) public
```
- **Mô tả**: Ghi log khi truy cập hồ sơ
- **Events**: `RecordAccessed(doctorDID, recordId, action, timestamp)`

### Firebase Cloud Functions API

#### createDID(publicKey, role)

**Request:**
```json
POST https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/createDID
Content-Type: application/json
Authorization: Bearer YOUR_FIREBASE_TOKEN

{
  "publicKey": "-----BEGIN PUBLIC KEY-----\nMIIBIjANBg...",
  "role": "patient"
}
```

**Response:**
```json
{
  "success": true,
  "did": "did:ehr:abc123",
  "txHash": "0x1234567890abcdef...",
  "timestamp": "2024-01-15T10:00:00Z"
}
```

#### createEHR(patientDID, ehrData, metadata)

**Request:**
```json
POST https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/createEHR

{
  "patientDID": "did:ehr:patient123",
  "ehrData": {
    "diagnosis": "Cao huyết áp",
    "symptoms": ["Đau đầu", "Chóng mặt"],
    "treatment": "Thuốc hạ huyết áp",
    "prescription": [
      {
        "drug": "Amlodipine",
        "dosage": "5mg",
        "frequency": "1 lần/ngày"
      }
    ],
    "labResults": {
      "bloodPressure": "150/95 mmHg",
      "heartRate": "85 bpm"
    }
  },
  "metadata": {
    "title": "Khám tổng quát",
    "recordType": "general_checkup",
    "visitDate": "2024-01-15",
    "department": "Nội khoa"
  }
}
```

**Response:**
```json
{
  "success": true,
  "recordId": "ehr_uuid_123",
  "dataHash": "7a8b9c1d2e3f...",
  "storageURI": "gs://your-bucket/ehr/patient123/ehr_uuid_123.encrypted",
  "txHash": "0xabcdef...",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

#### getEHRData(recordId)

**Request:**
```json
POST https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/getEHRData

{
  "recordId": "ehr_uuid_123"
}
```

**Response (nếu có quyền):**
```json
{
  "success": true,
  "encryptedData": "U2FsdGVkX1...",
  "encryptedAESKey": "MIIBIjANBg...",
  "dataHash": "7a8b9c1d2e3f...",
  "metadata": {
    "title": "Khám tổng quát",
    "recordType": "general_checkup",
    "visitDate": "2024-01-15"
  }
}
```

---

## 🔒 BẢO MẬT

### Kiến Trúc Bảo Mật Đa Lớp

```
┌─────────────────────────────────────────────────┐
│ Layer 1: AUTHENTICATION (Firebase Auth)         │
│ - Email/Password authentication                  │
│ - Google OAuth                                   │
│ - JWT tokens                                     │
│ - Session management                             │
└────────────────┬────────────────────────────────┘
                 │
┌────────────────▼────────────────────────────────┐
│ Layer 2: AUTHORIZATION (Firestore Rules)        │
│ - Role-based access control (RBAC)              │
│ - Resource-level permissions                     │
│ - Security rules validation                      │
└────────────────┬────────────────────────────────┘
                 │
┌────────────────▼────────────────────────────────┐
│ Layer 3: ENCRYPTION (Client-side)               │
│ - RSA-2048 keypair generation                    │
│ - AES-256-CBC data encryption                    │
│ - Private keys stored locally (encrypted)        │
│ - Public keys on blockchain                      │
└────────────────┬────────────────────────────────┘
                 │
┌────────────────▼────────────────────────────────┐
│ Layer 4: BLOCKCHAIN (Smart Contracts)           │
│ - Immutable audit trail                          │
│ - Hash verification                              │
│ - Decentralized access control                   │
│ - Transparent operations                         │
└────────────────┬────────────────────────────────┘
                 │
┌────────────────▼────────────────────────────────┐
│ Layer 5: TRANSPORT (HTTPS/TLS)                  │
│ - All API calls over HTTPS                       │
│ - Certificate pinning                            │
│ - End-to-end encryption                          │
└──────────────────────────────────────────────────┘
```

### Luồng Mã Hóa Chi Tiết

#### 1. Tạo Hồ Sơ (Encryption Flow)

```
PLAINTEXT DATA (JSON)
        ↓
   [Generate random AES-256 key]
        ↓
AES-256-CBC ENCRYPTION
        ↓
ENCRYPTED DATA → Upload to Firebase Storage
        ↓
   [Calculate SHA-256]
        ↓
HASH → Store on Blockchain (immutable)

Meanwhile:
AES KEY (plaintext)
        ↓
   [Get Patient RSA Public Key]
        ↓
RSA-2048 ENCRYPTION
        ↓
ENCRYPTED AES KEY → Store on Blockchain
```

#### 2. Cấp Quyền Truy Cập (Key Re-encryption)

```
ENCRYPTED AES KEY (for patient)
        ↓
   [Patient decrypts with private key]
        ↓
AES KEY (plaintext) - in secure memory
        ↓
   [Get Doctor RSA Public Key]
        ↓
RSA-2048 ENCRYPTION
        ↓
ENCRYPTED AES KEY (for doctor) → Store on Blockchain
```

#### 3. Truy Cập Hồ Sơ (Decryption Flow)

```
ENCRYPTED AES KEY (for doctor) ← From Blockchain
        ↓
   [Doctor decrypts with private key]
        ↓
AES KEY (plaintext) - in secure memory
        ↓
ENCRYPTED DATA ← Download from Storage
        ↓
AES-256-CBC DECRYPTION
        ↓
PLAINTEXT DATA (JSON)
        ↓
   [Verify hash matches blockchain]
        ↓
DISPLAY to Doctor (if hash valid)
```

### Best Practices Bảo Mật

#### ✅ DO (Nên làm)

1. **Private Keys:**
   - ✅ Generate locally trên device
   - ✅ Encrypt với device PIN/Biometric
   - ✅ Store trong secure storage (KeyChain/KeyStore)
   - ✅ KHÔNG BAO GIỜ gửi lên server

2. **Passwords:**
   - ✅ Minimum 8 characters
   - ✅ Hash với bcrypt/PBKDF2
   - ✅ Salt per user
   - ✅ Rate limiting login attempts

3. **API Calls:**
   - ✅ Always use HTTPS
   - ✅ Validate JWT tokens
   - ✅ Implement request throttling
   - ✅ Log all sensitive operations

4. **Smart Contracts:**
   - ✅ Audit code thoroughly
   - ✅ Use access modifiers correctly
   - ✅ Validate all inputs
   - ✅ Emit events for tracking

5. **Data:**
   - ✅ Encrypt before upload
   - ✅ Verify hash after download
   - ✅ Use secure random generators
   - ✅ Wipe sensitive data from memory

#### ❌ DON'T (Không nên)

1. ❌ Commit private keys to Git
2. ❌ Store passwords in plaintext
3. ❌ Trust client-side validation only
4. ❌ Use weak encryption algorithms
5. ❌ Skip hash verification
6. ❌ Expose admin credentials
7. ❌ Use HTTP instead of HTTPS
8. ❌ Store PII without encryption
9. ❌ Hard-code API keys
10. ❌ Ignore security updates




</div>