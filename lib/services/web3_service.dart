import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../config/blockchain_config.dart';

class Web3Service {
  late Web3Client _web3client;
  late String _rpcUrl;
  late String _privateKey;
  
  // Contract instances
  DeployedContract? _didRegistryContract;
  DeployedContract? _ehrStorageContract;
  DeployedContract? _accessControlContract;
  
  // Contract addresses
  String? _didRegistryAddress;
  String? _ehrStorageAddress;
  String? _accessControlAddress;
  
  static final Web3Service _instance = Web3Service._internal();
  factory Web3Service() => _instance;
  Web3Service._internal();
  
  /// Initialize Web3 connection
  Future<void> initialize() async {
    _rpcUrl = BlockchainConfig.rpcUrl;
    _privateKey = BlockchainConfig.privateKey;
    
    _web3client = Web3Client(
      _rpcUrl,
      http.Client(),
    );
    
    // Load contract addresses
    _didRegistryAddress = BlockchainConfig.didRegistryAddress;
    _ehrStorageAddress = BlockchainConfig.ehrStorageAddress;
    _accessControlAddress = BlockchainConfig.accessControlAddress;
    
    // Load and initialize contracts
    await _loadContracts();
  }
  
  /// Load smart contract ABIs and create contract instances
  Future<void> _loadContracts() async {
    try {
      // Load DIDRegistry contract
      final didRegistryAbi = await rootBundle.loadString('assets/contracts/DIDRegistry.json');
      final didRegistryJson = json.decode(didRegistryAbi);
      _didRegistryContract = DeployedContract(
        ContractAbi.fromJson(json.encode(didRegistryJson['abi']), 'DIDRegistry'),
        EthereumAddress.fromHex(_didRegistryAddress!),
      );
      
      // Load EHRStorage contract
      final ehrStorageAbi = await rootBundle.loadString('assets/contracts/EHRStorage.json');
      final ehrStorageJson = json.decode(ehrStorageAbi);
      _ehrStorageContract = DeployedContract(
        ContractAbi.fromJson(json.encode(ehrStorageJson['abi']), 'EHRStorage'),
        EthereumAddress.fromHex(_ehrStorageAddress!),
      );
      
      // Load AccessControl contract
      final accessControlAbi = await rootBundle.loadString('assets/contracts/AccessControl.json');
      final accessControlJson = json.decode(accessControlAbi);
      _accessControlContract = DeployedContract(
        ContractAbi.fromJson(json.encode(accessControlJson['abi']), 'AccessControl'),
        EthereumAddress.fromHex(_accessControlAddress!),
      );
    } catch (e) {
      print('Error loading contracts: $e');
      rethrow;
    }
  }
  
  /// Get credentials from private key
  Credentials _getCredentials() {
    return EthPrivateKey.fromHex(_privateKey);
  }
  
  // ==================== DID Registry Functions ====================
  
  /// Create DID on blockchain
  Future<String> createDID({
    required String did,
    required String publicKey,
    required String role,
  }) async {
    final function = _didRegistryContract!.function('createDID');
    final credentials = _getCredentials();
    
    final transaction = Transaction.callContract(
      contract: _didRegistryContract!,
      function: function,
      parameters: [did, publicKey, role],
    );
    
    final txHash = await _web3client.sendTransaction(
      credentials,
      transaction,
      chainId: BlockchainConfig.chainId,
    );
    
    return txHash;
  }
  
  /// Get DID by address
  Future<Map<String, dynamic>> getDIDByAddress(String address) async {
    final function = _didRegistryContract!.function('getDIDByAddress');
    
    final result = await _web3client.call(
      contract: _didRegistryContract!,
      function: function,
      params: [EthereumAddress.fromHex(address)],
    );
    
    return {
      'did': result[0] as String,
      'publicKey': result[1] as String,
      'role': result[2] as String,
      'createdAt': (result[3] as BigInt).toInt(),
      'isActive': result[4] as bool,
    };
  }
  
  /// Check if DID is valid
  Future<bool> isValidDID(String did) async {
    final function = _didRegistryContract!.function('isValidDID');
    
    final result = await _web3client.call(
      contract: _didRegistryContract!,
      function: function,
      params: [did],
    );
    
    return result[0] as bool;
  }
  
  // ==================== EHR Storage Functions ====================
  
  /// Get EHR record from blockchain
  Future<Map<String, dynamic>> getEHR(String recordId) async {
    final function = _ehrStorageContract!.function('getEHR');
    
    final result = await _web3client.call(
      contract: _ehrStorageContract!,
      function: function,
      params: [recordId],
    );
    
    return {
      'patientDID': result[0] as String,
      'doctorDID': result[1] as String,
      'dataHash': result[2] as String,
      'storageURI': result[3] as String,
      'encryptedAESKey': result[4] as String,
      'createdAt': (result[5] as BigInt).toInt(),
      'updatedAt': (result[6] as BigInt).toInt(),
      'isActive': result[7] as bool,
      'metadata': result[8] as String,
    };
  }
  
  /// Verify EHR hash
  Future<bool> verifyEHRHash(String recordId, String hash) async {
    final function = _ehrStorageContract!.function('verifyEHRHash');
    
    final result = await _web3client.call(
      contract: _ehrStorageContract!,
      function: function,
      params: [recordId, hash],
    );
    
    return result[0] as bool;
  }
  
  /// Get patient records
  Future<List<String>> getPatientRecords(String patientDID) async {
    final function = _ehrStorageContract!.function('getPatientRecords');
    
    final result = await _web3client.call(
      contract: _ehrStorageContract!,
      function: function,
      params: [patientDID],
    );
    
    return (result[0] as List).cast<String>();
  }
  
  /// Get doctor created records
  Future<List<String>> getDoctorCreatedRecords(String doctorDID) async {
    final function = _ehrStorageContract!.function('getDoctorCreatedRecords');
    
    final result = await _web3client.call(
      contract: _ehrStorageContract!,
      function: function,
      params: [doctorDID],
    );
    
    return (result[0] as List).cast<String>();
  }
  
  // ==================== Access Control Functions ====================
  
  /// Check if doctor has access to record
  Future<bool> hasAccess(String doctorDID, String recordId) async {
    final function = _accessControlContract!.function('hasAccess');
    
    final result = await _web3client.call(
      contract: _accessControlContract!,
      function: function,
      params: [doctorDID, recordId],
    );
    
    return result[0] as bool;
  }
  
  /// Get access grant details
  Future<Map<String, dynamic>> getAccessGrant(String doctorDID, String recordId) async {
    final function = _accessControlContract!.function('getAccessGrant');
    
    final result = await _web3client.call(
      contract: _accessControlContract!,
      function: function,
      params: [doctorDID, recordId],
    );
    
    return {
      'isActive': result[0] as bool,
      'grantedAt': (result[1] as BigInt).toInt(),
      'expiresAt': (result[2] as BigInt).toInt(),
      'encryptedAESKeyForDoctor': result[3] as String,
    };
  }
  
  /// Get patient access requests
  Future<List<String>> getPatientRequests(String patientDID) async {
    final function = _accessControlContract!.function('getPatientRequests');
    
    final result = await _web3client.call(
      contract: _accessControlContract!,
      function: function,
      params: [patientDID],
    );
    
    return (result[0] as List).cast<String>();
  }
  
  /// Get doctor access requests
  Future<List<String>> getDoctorRequests(String doctorDID) async {
    final function = _accessControlContract!.function('getDoctorRequests');
    
    final result = await _web3client.call(
      contract: _accessControlContract!,
      function: function,
      params: [doctorDID],
    );
    
    return (result[0] as List).cast<String>();
  }
  
  /// Get access logs
  Future<List<Map<String, dynamic>>> getAccessLogs(String patientDID) async {
    final function = _accessControlContract!.function('getAccessLogs');
    
    final result = await _web3client.call(
      contract: _accessControlContract!,
      function: function,
      params: [patientDID],
    );
    
    final logs = result[0] as List;
    return logs.map((log) {
      return {
        'doctorDID': log[0] as String,
        'recordId': log[1] as String,
        'accessedAt': (log[2] as BigInt).toInt(),
        'action': log[3] as String,
      };
    }).toList();
  }
  
  /// Get current block number
  Future<int> getBlockNumber() async {
    final blockNumber = await _web3client.getBlockNumber();
    return blockNumber;
  }
  
  /// Listen to contract events
  Stream<FilterEvent> listenToEvents(String eventName) {
    // Implementation for listening to specific events
    // This can be used for real-time updates
    final event = _didRegistryContract!.event(eventName);
    return _web3client.events(FilterOptions.events(
      contract: _didRegistryContract!,
      event: event,
    ));
  }
  
  /// Dispose resources
  void dispose() {
    _web3client.dispose();
  }
}
