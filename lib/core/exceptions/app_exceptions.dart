/// User-friendly application exception hierarchy
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const AppException(this.message, {this.code, this.details});

  @override
  String toString() => message;
}

class InvalidUrlException extends AppException {
  const InvalidUrlException([super.message = 'The provided URL is invalid or malformed.']);
}

class UnsupportedSourceException extends AppException {
  const UnsupportedSourceException([super.message = 'This video source or streaming protocol is currently unsupported.']);
}

class DrmProtectedException extends AppException {
  const DrmProtectedException([
    super.message = 'This media stream is protected by DRM or authentication and cannot be downloaded.',
  ]);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Network connection failed. Please check your internet connection.']);
}

class DownloadException extends AppException {
  const DownloadException([super.message = 'Download encountered an unexpected error.']);
}

class StorageException extends AppException {
  const StorageException([super.message = 'Insufficient storage space or directory access error.']);
}

class PermissionException extends AppException {
  const PermissionException([super.message = 'Required device permission was denied.']);
}

class ConversionException extends AppException {
  const ConversionException([super.message = 'Failed to extract or convert audio stream.']);
}

class MediaNotFoundException extends AppException {
  const MediaNotFoundException([super.message = 'Media file was not found or was moved from the device.']);
}
