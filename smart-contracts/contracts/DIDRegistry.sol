// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title DIDRegistry
 * @dev Quản lý Decentralized Identifiers (DIDs) cho người dùng
 */
contract DIDRegistry {
    
    struct DIDDocument {
        string did;
        address owner;
        string publicKey;
        string role; // "patient" hoặc "doctor"
        uint256 createdAt;
        uint256 updatedAt;
        bool isActive;
    }
    
    // Mapping từ địa chỉ Ethereum sang DID Document
    mapping(address => DIDDocument) public didDocuments;
    
    // Mapping từ DID string sang địa chỉ owner
    mapping(string => address) public didToAddress;
    
    // Danh sách tất cả DIDs
    string[] public allDIDs;
    
    // Events
    event DIDCreated(string indexed did, address indexed owner, string role);
    event DIDUpdated(string indexed did, address indexed owner);
    event DIDDeactivated(string indexed did, address indexed owner);
    
    /**
     * @dev Tạo DID mới cho người dùng
     */
    function createDID(
        string memory _did,
        string memory _publicKey,
        string memory _role
    ) public {
        require(bytes(didDocuments[msg.sender].did).length == 0, "DID already exists for this address");
        require(didToAddress[_did] == address(0), "DID already registered");
        require(
            keccak256(bytes(_role)) == keccak256(bytes("patient")) || 
            keccak256(bytes(_role)) == keccak256(bytes("doctor")),
            "Invalid role"
        );
        
        DIDDocument memory newDID = DIDDocument({
            did: _did,
            owner: msg.sender,
            publicKey: _publicKey,
            role: _role,
            createdAt: block.timestamp,
            updatedAt: block.timestamp,
            isActive: true
        });
        
        didDocuments[msg.sender] = newDID;
        didToAddress[_did] = msg.sender;
        allDIDs.push(_did);
        
        emit DIDCreated(_did, msg.sender, _role);
    }
    
    /**
     * @dev Cập nhật public key của DID
     */
    function updatePublicKey(string memory _newPublicKey) public {
        require(bytes(didDocuments[msg.sender].did).length > 0, "DID does not exist");
        require(didDocuments[msg.sender].isActive, "DID is deactivated");
        
        didDocuments[msg.sender].publicKey = _newPublicKey;
        didDocuments[msg.sender].updatedAt = block.timestamp;
        
        emit DIDUpdated(didDocuments[msg.sender].did, msg.sender);
    }
    
    /**
     * @dev Vô hiệu hóa DID
     */
    function deactivateDID() public {
        require(bytes(didDocuments[msg.sender].did).length > 0, "DID does not exist");
        require(didDocuments[msg.sender].isActive, "DID already deactivated");
        
        didDocuments[msg.sender].isActive = false;
        didDocuments[msg.sender].updatedAt = block.timestamp;
        
        emit DIDDeactivated(didDocuments[msg.sender].did, msg.sender);
    }
    
    /**
     * @dev Lấy thông tin DID từ địa chỉ
     */
    function getDIDByAddress(address _address) public view returns (
        string memory did,
        string memory publicKey,
        string memory role,
        uint256 createdAt,
        bool isActive
    ) {
        DIDDocument memory doc = didDocuments[_address];
        return (doc.did, doc.publicKey, doc.role, doc.createdAt, doc.isActive);
    }
    
    /**
     * @dev Lấy địa chỉ owner từ DID
     */
    function getAddressByDID(string memory _did) public view returns (address) {
        return didToAddress[_did];
    }
    
    /**
     * @dev Kiểm tra DID có tồn tại và active không
     */
    function isValidDID(string memory _did) public view returns (bool) {
        address owner = didToAddress[_did];
        if (owner == address(0)) return false;
        return didDocuments[owner].isActive;
    }
    
    /**
     * @dev Lấy tổng số DIDs
     */
    function getTotalDIDs() public view returns (uint256) {
        return allDIDs.length;
    }
}
