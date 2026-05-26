/// Cấu hình cho các API keys và services
class AppConfig {
  // Gemini AI API Configuration
  // Lấy API key từ: https://aistudio.google.com/app/apikey
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'YOUR_GEMINI_API_KEY_HERE', // Thay thế bằng API key thực
  );
  
  // AI Classification Settings
  static const bool enableAutoClassification = true;
  static const double minimumConfidenceThreshold = 0.6; // Ngưỡng tin cậy tối thiểu
  
  // Kiểm tra xem API key đã được cấu hình chưa
  static bool get isGeminiConfigured {
    return geminiApiKey.isNotEmpty && 
           geminiApiKey != 'YOUR_GEMINI_API_KEY_HERE';
  }
  
  // App Settings
  static const String appName = 'EHR Blockchain System';
  static const String appVersion = '1.0.0';
  
  // Feature Flags
  static const bool enableAIFeatures = true;
  static const bool enableEncryption = true;
  static const bool enableBlockchain = true;
  
  // Logging
  static const bool enableDebugLogs = true;
  static const bool enableAILogs = true;
}
