// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./DIDRegistry.sol";
import "./EHRStorage.sol";

/**
 * @title AccessControl
 * @dev Quản lý quyền truy cập hồ sơ y tế
 */
contract AccessControl {
    
    DIDRegistry public didRegistry;
    EHRStorage public ehrStorage;
    
    enum RequestStatus { PENDING, APPROVED, REJECTED, REVOKED }
    
    struct AccessRequest {
        string requestId;
        string doctorDID;
        string patientDID;
        string recordId;
        string reason;
        RequestStatus status;
        uint256 createdAt;
        uint256 respondedAt;
        uint256 expiresAt; // Thời gian hết hạn quyền truy cập (0 = vô thời hạn)
    }
    
    struct AccessGrant {
        string doctorDID;
        string patientDID;
        string recordId;
        bool isActive;
        uint256 grantedAt;
        uint256 expiresAt;
        string encryptedAESKeyForDoctor; // AES key đã mã hóa lại bằng public key của bác sĩ
    }
    
    // Mapping từ requestId sang AccessRequest
    mapping(string => AccessRequest) public accessRequests;
    
    // Mapping từ (doctorDID, recordId) sang AccessGrant
    mapping(string => mapping(string => AccessGrant)) public accessGrants;
    
    // Mapping lưu danh sách requests của bệnh nhân
    mapping(string => string[]) public patientRequests;
    
    // Mapping lưu danh sách requests của bác sĩ
    mapping(string => string[]) public doctorRequests;
    
    // Mapping lưu lịch sử truy cập
    struct AccessLog {
        string doctorDID;
        string recordId;
        uint256 accessedAt;
        string action; // "view", "download"
    }
    
    mapping(string => AccessLog[]) public accessLogs; // patientDID => logs
    
    // Events
    event AccessRequested(
        string indexed requestId,
        string indexed doctorDID,
        string indexed patientDID,
        string recordId,
        uint256 timestamp
    );
    
    event AccessApproved(
        string indexed requestId,
        string indexed doctorDID,
        string indexed patientDID,
        string recordId,
        uint256 timestamp
    );
    
    event AccessRejected(
        string indexed requestId,
        string indexed doctorDID,
        string indexed patientDID,
        uint256 timestamp
    );
    
    event AccessRevoked(
        string indexed doctorDID,
        string indexed patientDID,
        string indexed recordId,
        uint256 timestamp
    );
    
    event RecordAccessed(
        string indexed doctorDID,
        string indexed patientDID,
        string indexed recordId,
        string action,
        uint256 timestamp
    );
    
    constructor(address _didRegistryAddress, address _ehrStorageAddress) {
        didRegistry = DIDRegistry(_didRegistryAddress);
        ehrStorage = EHRStorage(_ehrStorageAddress);
    }
    
    /**
     * @dev Bác sĩ gửi yêu cầu truy cập hồ sơ
     */
    function requestAccess(
        string memory _requestId,
        string memory _doctorDID,
        string memory _patientDID,
        string memory _recordId,
        string memory _reason
    ) public {
        require(didRegistry.isValidDID(_doctorDID), "Invalid doctor DID");
        require(didRegistry.isValidDID(_patientDID), "Invalid patient DID");
        require(bytes(accessRequests[_requestId].requestId).length == 0, "Request ID already exists");
        
        // Kiểm tra hồ sơ tồn tại
        (string memory patientDID, , , , , , , bool isActive, ) = ehrStorage.getEHR(_recordId);
        require(bytes(patientDID).length > 0, "Record does not exist");
        require(isActive, "Record is not active");
        require(
            keccak256(bytes(patientDID)) == keccak256(bytes(_patientDID)),
            "Record does not belong to this patient"
        );
        
        AccessRequest memory newRequest = AccessRequest({
            requestId: _requestId,
            doctorDID: _doctorDID,
            patientDID: _patientDID,
            recordId: _recordId,
            reason: _reason,
            status: RequestStatus.PENDING,
            createdAt: block.timestamp,
            respondedAt: 0,
            expiresAt: 0
        });
        
        accessRequests[_requestId] = newRequest;
        patientRequests[_patientDID].push(_requestId);
        doctorRequests[_doctorDID].push(_requestId);
        
        emit AccessRequested(_requestId, _doctorDID, _patientDID, _recordId, block.timestamp);
    }
    
    /**
     * @dev Bệnh nhân phê duyệt yêu cầu truy cập
     */
    function approveAccess(
        string memory _requestId,
        string memory _encryptedAESKeyForDoctor,
        uint256 _expiresAt
    ) public {
        AccessRequest storage request = accessRequests[_requestId];
        require(bytes(request.requestId).length > 0, "Request does not exist");
        require(request.status == RequestStatus.PENDING, "Request is not pending");
        
        // Xác minh người gọi là bệnh nhân
        address patientAddress = didRegistry.getAddressByDID(request.patientDID);
        require(msg.sender == patientAddress, "Only patient can approve");
        
        // Cập nhật request status
        request.status = RequestStatus.APPROVED;
        request.respondedAt = block.timestamp;
        request.expiresAt = _expiresAt;
        
        // Tạo access grant
        AccessGrant memory grant = AccessGrant({
            doctorDID: request.doctorDID,
            patientDID: request.patientDID,
            recordId: request.recordId,
            isActive: true,
            grantedAt: block.timestamp,
            expiresAt: _expiresAt,
            encryptedAESKeyForDoctor: _encryptedAESKeyForDoctor
        });
        
        accessGrants[request.doctorDID][request.recordId] = grant;
        
        emit AccessApproved(
            _requestId,
            request.doctorDID,
            request.patientDID,
            request.recordId,
            block.timestamp
        );
    }
    
    /**
     * @dev Bệnh nhân từ chối yêu cầu truy cập
     */
    function rejectAccess(string memory _requestId) public {
        AccessRequest storage request = accessRequests[_requestId];
        require(bytes(request.requestId).length > 0, "Request does not exist");
        require(request.status == RequestStatus.PENDING, "Request is not pending");
        
        // Xác minh người gọi là bệnh nhân
        address patientAddress = didRegistry.getAddressByDID(request.patientDID);
        require(msg.sender == patientAddress, "Only patient can reject");
        
        request.status = RequestStatus.REJECTED;
        request.respondedAt = block.timestamp;
        
        emit AccessRejected(_requestId, request.doctorDID, request.patientDID, block.timestamp);
    }
    
    /**
     * @dev Bệnh nhân thu hồi quyền truy cập
     */
    function revokeAccess(
        string memory _doctorDID,
        string memory _recordId
    ) public {
        AccessGrant storage grant = accessGrants[_doctorDID][_recordId];
        require(grant.isActive, "Access is not active");
        
        // Xác minh người gọi là bệnh nhân
        address patientAddress = didRegistry.getAddressByDID(grant.patientDID);
        require(msg.sender == patientAddress, "Only patient can revoke");
        
        grant.isActive = false;
        
        emit AccessRevoked(_doctorDID, grant.patientDID, _recordId, block.timestamp);
    }
    
    /**
     * @dev Ghi log khi bác sĩ truy cập hồ sơ
     */
    function logAccess(
        string memory _doctorDID,
        string memory _patientDID,
        string memory _recordId,
        string memory _action
    ) public {
        // Kiểm tra quyền truy cập
        require(hasAccess(_doctorDID, _recordId), "No access permission");
        
        AccessLog memory log = AccessLog({
            doctorDID: _doctorDID,
            recordId: _recordId,
            accessedAt: block.timestamp,
            action: _action
        });
        
        accessLogs[_patientDID].push(log);
        
        emit RecordAccessed(_doctorDID, _patientDID, _recordId, _action, block.timestamp);
    }
    
    /**
     * @dev Kiểm tra bác sĩ có quyền truy cập hồ sơ không
     */
    function hasAccess(string memory _doctorDID, string memory _recordId) public view returns (bool) {
        AccessGrant memory grant = accessGrants[_doctorDID][_recordId];
        
        if (!grant.isActive) return false;
        
        // Kiểm tra hết hạn (nếu có thời hạn)
        if (grant.expiresAt > 0 && block.timestamp > grant.expiresAt) {
            return false;
        }
        
        return true;
    }
    
    /**
     * @dev Lấy thông tin access grant
     */
    function getAccessGrant(string memory _doctorDID, string memory _recordId) public view returns (
        bool isActive,
        uint256 grantedAt,
        uint256 expiresAt,
        string memory encryptedAESKeyForDoctor
    ) {
        AccessGrant memory grant = accessGrants[_doctorDID][_recordId];
        return (grant.isActive, grant.grantedAt, grant.expiresAt, grant.encryptedAESKeyForDoctor);
    }
    
    /**
     * @dev Lấy danh sách yêu cầu của bệnh nhân
     */
    function getPatientRequests(string memory _patientDID) public view returns (string[] memory) {
        return patientRequests[_patientDID];
    }
    
    /**
     * @dev Lấy danh sách yêu cầu của bác sĩ
     */
    function getDoctorRequests(string memory _doctorDID) public view returns (string[] memory) {
        return doctorRequests[_doctorDID];
    }
    
    /**
     * @dev Lấy lịch sử truy cập của bệnh nhân
     */
    function getAccessLogs(string memory _patientDID) public view returns (AccessLog[] memory) {
        return accessLogs[_patientDID];
    }
    
    /**
     * @dev Lấy số lượng log truy cập
     */
    function getAccessLogCount(string memory _patientDID) public view returns (uint256) {
        return accessLogs[_patientDID].length;
    }
}
