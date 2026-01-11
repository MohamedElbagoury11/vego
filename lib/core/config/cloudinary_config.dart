/// Cloudinary Configuration
/// 
/// Replace these values with your actual Cloudinary credentials:
/// - Get your credentials from: https://cloudinary.com/console
/// - cloudName: Your Cloudinary cloud name
/// - apiKey: Your Cloudinary API key
/// - apiSecret: Your Cloudinary API secret
/// - uploadPreset: (Optional) Upload preset name for unsigned uploads
///   If you set an uploadPreset, you can use unsigned uploads which is simpler
///   To create an upload preset: https://cloudinary.com/documentation/upload_presets
class CloudinaryConfig {
  // TODO: Replace with your actual Cloudinary credentials
  static const String cloudName = 'dnss2fusa';
  static const String apiKey = '431234783735539';
  static const String apiSecret = 'otd23XSrVPZmlw6jOsZtvuAezls';
  
  // Optional: If you want to use unsigned uploads (recommended for client-side)
  // Set this to your upload preset name, or leave null to use signed uploads
  static const String? uploadPreset = 'vego_unsigned'; // e.g., 'your_upload_preset_name'
}

