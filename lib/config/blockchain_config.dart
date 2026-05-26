class BlockchainConfig {
  // Ganache local network configuration
  static const String rpcUrl = 'http://127.0.0.1:7545';
  static const int chainId = 1337;
  
  // Admin account from Ganache (first account)
  // ✅ Đã cập nhật từ Ganache account đầu tiên
  static const String privateKey = '0x1f507f4af82e9e00204aee9534d0a89bdec5489047edccd81fbb9d707e4383a4';
  static const String adminAddress = '0xEb2cD51ebd6D85580A1dD3BB871d07058240e8D7';
  
  // Contract addresses (deployed successfully!)
  static const String didRegistryAddress = '0x55cE40a537A8a3FAef25f7347b3ba36E519df98E';
  static const String ehrStorageAddress = '0x399d8aa48F9c326095bc8ABf871A9a6b1f6f01C6';
  static const String accessControlAddress = '0x938416807C93C9Cff475763D0cE41340E6BCB94f';
  
  // Gas configuration
  static const int defaultGasLimit = 6721975;
  static const int defaultGasPrice = 20000000000; // 20 Gwei
  
  // For production/testnet, use environment variables
  static String get effectiveRpcUrl {
    const envRpcUrl = String.fromEnvironment('RPC_URL', defaultValue: rpcUrl);
    return envRpcUrl;
  }
  
  static String get effectivePrivateKey {
    const envPrivateKey = String.fromEnvironment('PRIVATE_KEY', defaultValue: privateKey);
    return envPrivateKey;
  }
}
