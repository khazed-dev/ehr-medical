// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./DIDRegistry.sol";

/**
 * @title EHRStorage
 * @dev Quản lý metadata và hash của hồ sơ y tế
 */
contract EHRStorage {
    
    DIDRegistry public didRegistry;
    
    struct EHRRecord {
        string recordId;
        string patientDID;
        string doctorDID;
        string dataHash; // SHA-256 hash của dữ liệu mã hóa
        string storageURI; // Firebase Storage URI
        string encryptedAESKey; // AES key đã mã hóa bằng public key của bệnh nhân
        uint256 createdAt;
        uint256 updatedAt;
        bool isActive;
        string metadata; // JSON metadata (loại hồ sơ, tiêu đề, mô tả)
    }
    
    // Mapping từ recordId sang EHR Record
    mapping(string => EHRRecord) public ehrRecords;
    
    // Mapping từ patientDID sang danh sách recordIds
    mapping(string => string[]) public patientRecords;
    
    // Mapping từ doctorDID sang danh sách recordIds đã tạo
    mapping(string => string[]) public doctorCreatedRecords;
    
    // Danh sách tất cả recordIds
    string[] public allRecordIds;
    
    // Events
    event EHRCreated(
        string indexed recordId,
        string indexed patientDID,
        string indexed doctorDID,
        string dataHash,
        uint256 timestamp
    );
    
    event EHRUpdated(
        string indexed recordId,
        string dataHash,
        uint256 timestamp
    );
    
    event EHRDeactivated(
        string indexed recordId,
        uint256 timestamp
    );
    
    constructor(address _didRegistryAddress) {
        didRegistry = DIDRegistry(_didRegistryAddress);
    }
    
    /**
     * @dev Tạo hồ sơ y tế mới
     */
    function createEHR(
        string memory _recordId,
        string memory _patientDID,
        string memory _doctorDID,
        string memory _dataHash,
        string memory _storageURI,
        string memory _encryptedAESKey,
        string memory _metadata
    ) public {
        require(bytes(ehrRecords[_recordId].recordId).length == 0, "Record ID already exists");
        require(didRegistry.isValidDID(_patientDID), "Invalid patient DID");
        require(didRegistry.isValidDID(_doctorDID), "Invalid doctor DID");
        
        EHRRecord memory newRecord = EHRRecord({
            recordId: _recordId,
            patientDID: _patientDID,
            doctorDID: _doctorDID,
            dataHash: _dataHash,
            storageURI: _storageURI,
            encryptedAESKey: _encryptedAESKey,
            createdAt: block.timestamp,
            updatedAt: block.timestamp,
            isActive: true,
            metadata: _metadata
        });
        
        ehrRecords[_recordId] = newRecord;
        patientRecords[_patientDID].push(_recordId);
        doctorCreatedRecords[_doctorDID].push(_recordId);
        allRecordIds.push(_recordId);
        
        emit EHRCreated(_recordId, _patientDID, _doctorDID, _dataHash, block.timestamp);
    }
    
    /**
     * @dev Cập nhật hồ sơ y tế (tạo version mới)
     */
    function updateEHR(
        string memory _recordId,
        string memory _newDataHash,
        string memory _newStorageURI,
        string memory _newEncryptedAESKey,
        string memory _newMetadata
    ) public {
        require(bytes(ehrRecords[_recordId].recordId).length > 0, "Record does not exist");
        require(ehrRecords[_recordId].isActive, "Record is deactivated");
        
        // Chỉ bác sĩ tạo hồ sơ mới được cập nhật
        address doctorAddress = didRegistry.getAddressByDID(ehrRecords[_recordId].doctorDID);
        require(msg.sender == doctorAddress, "Only creator can update");
        
        ehrRecords[_recordId].dataHash = _newDataHash;
        ehrRecords[_recordId].storageURI = _newStorageURI;
        ehrRecords[_recordId].encryptedAESKey = _newEncryptedAESKey;
        ehrRecords[_recordId].metadata = _newMetadata;
        ehrRecords[_recordId].updatedAt = block.timestamp;
        
        emit EHRUpdated(_recordId, _newDataHash, block.timestamp);
    }
    
    /**
     * @dev Vô hiệu hóa hồ sơ
     */
    function deactivateEHR(string memory _recordId) public {
        require(bytes(ehrRecords[_recordId].recordId).length > 0, "Record does not exist");
        require(ehrRecords[_recordId].isActive, "Record already deactivated");
        
        // Chỉ bệnh nhân hoặc bác sĩ tạo hồ sơ mới được vô hiệu hóa
        address patientAddress = didRegistry.getAddressByDID(ehrRecords[_recordId].patientDID);
        address doctorAddress = didRegistry.getAddressByDID(ehrRecords[_recordId].doctorDID);
        require(
            msg.sender == patientAddress || msg.sender == doctorAddress,
            "Only patient or creator can deactivate"
        );
        
        ehrRecords[_recordId].isActive = false;
        ehrRecords[_recordId].updatedAt = block.timestamp;
        
        emit EHRDeactivated(_recordId, block.timestamp);
    }
    
    /**
     * @dev Lấy thông tin hồ sơ
     */
    function getEHR(string memory _recordId) public view returns (
        string memory patientDID,
        string memory doctorDID,
        string memory dataHash,
        string memory storageURI,
        string memory encryptedAESKey,
        uint256 createdAt,
        uint256 updatedAt,
        bool isActive,
        string memory metadata
    ) {
        EHRRecord memory record = ehrRecords[_recordId];
        return (
            record.patientDID,
            record.doctorDID,
            record.dataHash,
            record.storageURI,
            record.encryptedAESKey,
            record.createdAt,
            record.updatedAt,
            record.isActive,
            record.metadata
        );
    }
    
    /**
     * @dev Lấy danh sách hồ sơ của bệnh nhân
     */
    function getPatientRecords(string memory _patientDID) public view returns (string[] memory) {
        return patientRecords[_patientDID];
    }
    
    /**
     * @dev Lấy danh sách hồ sơ đã tạo bởi bác sĩ
     */
    function getDoctorCreatedRecords(string memory _doctorDID) public view returns (string[] memory) {
        return doctorCreatedRecords[_doctorDID];
    }
    
    /**
     * @dev Xác minh hash của hồ sơ
     */
    function verifyEHRHash(string memory _recordId, string memory _hash) public view returns (bool) {
        return keccak256(bytes(ehrRecords[_recordId].dataHash)) == keccak256(bytes(_hash));
    }
    
    /**
     * @dev Lấy tổng số hồ sơ
     */
    function getTotalRecords() public view returns (uint256) {
        return allRecordIds.length;
    }
}
