import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:healora/services/storage_service.dart';

class ServerConfig {
  // Default server configurations for different environments
  static const Map<String, String> _defaultConfigs = {
    'android_emulator': 'http://10.0.2.2:3000', // Android emulator default
    'ios_simulator': 'http://localhost:3000', // iOS simulator default
    'physical_device':
        'http://192.168.80.96:3000', // Updated with your hotspot IP
    'web': 'http://localhost:3000',
    'windows': 'http://localhost:3000', // Windows default
  };

  // Common ports to try
  static const List<String> _commonPorts = ['3000', '5000', '8000', '8080'];

  // Storage keys
  static const String _serverUrlKey = 'server_url';
  static const String _serverDiscoveryAttemptedKey =
      'server_discovery_attempted';

  // Get the stored server URL
  static Future<String?> getServerUrl() async {
    try {
      return await StorageService.getString(_serverUrlKey);
    } catch (e) {
      debugPrint('Error getting server URL: $e');
      return null;
    }
  }

  // Store the server URL
  static Future<void> saveServerUrl(String url) async {
    try {
      await StorageService.setString(_serverUrlKey, url);
      debugPrint('Saved server URL: $url');
    } catch (e) {
      debugPrint('Error saving server URL: $e');
    }
  }

  // Mark that server discovery has been attempted
  static Future<void> markDiscoveryAttempted() async {
    try {
      await StorageService.setBool(_serverDiscoveryAttemptedKey, true);
    } catch (e) {
      debugPrint('Error marking discovery attempted: $e');
    }
  }

  // Check if server discovery has been attempted
  static Future<bool> hasDiscoveryBeenAttempted() async {
    try {
      return await StorageService.getBool(_serverDiscoveryAttemptedKey) ??
          false;
    } catch (e) {
      debugPrint('Error checking if discovery attempted: $e');
      return false;
    }
  }

  // Get the base URL for the current environment
  static Future<String> getBaseUrl() async {
    // First try to get the stored URL
    final storedUrl = await getServerUrl();
    if (storedUrl != null && storedUrl.isNotEmpty) {
      return storedUrl;
    }

    // If no stored URL, use the default for the platform
    if (kIsWeb) {
      return _defaultConfigs['web']!;
    } else if (Platform.isAndroid) {
      return _defaultConfigs['android_emulator']!;
    } else if (Platform.isIOS) {
      return _defaultConfigs['ios_simulator']!;
    } else if (Platform.isWindows) {
      return _defaultConfigs['windows']!;
    } else {
      return 'http://localhost:5000'; // Default fallback
    }
  }

  // Get the API URL
  static Future<String> getApiUrl() async {
    final baseUrl = await getBaseUrl();
    return '$baseUrl/api';
  }

  // Test if a server is reachable
  static Future<bool> isServerReachable(String url, {Duration? timeout}) async {
    timeout ??= const Duration(seconds: 15);
    debugPrint(
        'Testing server connectivity at: $url with timeout: ${timeout.inSeconds}s');

    try {
      final client = http.Client();
      try {
        final response = await client.get(Uri.parse(url)).timeout(
          timeout,
          onTimeout: () {
            throw TimeoutException(
                'Server connectivity check timed out after ${timeout?.inSeconds} seconds');
          },
        );

        debugPrint('Server connectivity check result: ${response.statusCode}');
        return response.statusCode < 500;
      } finally {
        client.close();
      }
    } catch (e) {
      debugPrint('Server connectivity check failed: $e');
      return false;
    }
  }

  // Auto-discover the server URL by trying different configurations
  static Future<String?> autoDiscoverServer() async {
    debugPrint('Starting server auto-discovery...');

    // Try the stored URL first
    final storedUrl = await getServerUrl();
    if (storedUrl != null) {
      debugPrint('Trying stored server URL: $storedUrl');
      if (await isServerReachable(storedUrl)) {
        debugPrint('Stored server URL is reachable: $storedUrl');
        return storedUrl;
      }
    }

    // Check if running on physical device
    if (!kIsWeb && !Platform.isWindows) {
      // Try to detect if this is a physical device vs emulator/simulator
      try {
        final interfaces = await NetworkInterface.list(
          type: InternetAddressType.IPv4,
          includeLinkLocal: false,
        );

        // If we have network interfaces, we might be on a physical device
        if (interfaces.isNotEmpty) {
          // Try common computer IP ranges first
          final commonIPs = [
            '192.168.80.96:3000', // Your actual hotspot IP
            '172.20.10.9:3000', // Previous IP as backup
            '192.168.1.100:3000',
            '192.168.0.100:3000',
            '192.168.1.101:3000',
            '10.0.0.100:3000'
          ];

          for (final ip in commonIPs) {
            final url = 'http://$ip';
            debugPrint('Trying physical device IP: $url');
            if (await isServerReachable(url)) {
              debugPrint('Found reachable server at: $url');
              await saveServerUrl(url);
              return url;
            }
          }
        }
      } catch (e) {
        debugPrint('Error checking for physical device: $e');
      }
    }

    // For web, just try localhost with common ports
    if (kIsWeb) {
      for (final port in _commonPorts) {
        final url = 'http://localhost:$port';
        debugPrint('Trying web URL: $url');
        if (await isServerReachable(url)) {
          debugPrint('Found reachable server at: $url');
          await saveServerUrl(url);
          return url;
        }
      }
      return null;
    }

    // For Windows, focus on localhost with common ports first
    if (Platform.isWindows) {
      debugPrint('Running on Windows, checking localhost first...');
      for (final port in _commonPorts) {
        final url = 'http://localhost:$port';
        debugPrint('Trying Windows localhost URL: $url');
        if (await isServerReachable(url)) {
          debugPrint('Found reachable server at: $url');
          await saveServerUrl(url);
          return url;
        }
      }

      // Try 127.0.0.1 explicitly
      for (final port in _commonPorts) {
        final url = 'http://127.0.0.1:$port';
        debugPrint('Trying Windows loopback URL: $url');
        if (await isServerReachable(url)) {
          debugPrint('Found reachable server at: $url');
          await saveServerUrl(url);
          return url;
        }
      }
    }

    // Try Android emulator configurations
    if (Platform.isAndroid) {
      for (final port in _commonPorts) {
        final url = 'http://10.0.2.2:$port';
        debugPrint('Trying Android emulator URL: $url');
        if (await isServerReachable(url)) {
          debugPrint('Found reachable server at: $url');
          await saveServerUrl(url);
          return url;
        }
      }
    }

    // Try iOS simulator configurations
    if (Platform.isIOS) {
      for (final port in _commonPorts) {
        final url = 'http://localhost:$port';
        debugPrint('Trying iOS simulator URL: $url');
        if (await isServerReachable(url)) {
          debugPrint('Found reachable server at: $url');
          await saveServerUrl(url);
          return url;
        }
      }
    }

    // Mark that we've attempted discovery
    await markDiscoveryAttempted();

    // On Windows, we'll skip the network scanning to avoid timeouts
    if (Platform.isWindows) {
      debugPrint('Skipping network scanning on Windows');
      // Return localhost:3000 as a reasonable default
      final fallbackUrl = 'http://localhost:3000';
      await saveServerUrl(fallbackUrl);
      debugPrint('Using fallback URL for Windows: $fallbackUrl');
      return fallbackUrl;
    }

    // Try common local network configurations (but limit to first 3 addresses to avoid too many timeouts)
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );

      debugPrint('Found ${interfaces.length} network interfaces');

      for (final interface in interfaces) {
        debugPrint('Checking interface: ${interface.name}');

        for (final address in interface.addresses) {
          // Skip loopback addresses
          if (address.address.startsWith('127.')) {
            debugPrint('Skipping loopback address: ${address.address}');
            continue;
          }

          debugPrint('Checking IP address: ${address.address}');
          final baseIp =
              address.address.substring(0, address.address.lastIndexOf('.'));

          // Only try the first 3 addresses to avoid too many timeouts
          for (int i = 1; i <= 3; i++) {
            // Focus on port 3000 first as it's most common
            final url = 'http://$baseIp.$i:3000';
            debugPrint('Trying local network URL: $url');
            if (await isServerReachable(url)) {
              debugPrint('Found reachable server at: $url');
              await saveServerUrl(url);
              return url;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error listing network interfaces: $e');
    }

    // If all else fails, return a platform-specific fallback
    String fallbackUrl;
    if (kIsWeb) {
      fallbackUrl = 'http://localhost:3000'; // Changed from 5000 to 3000
    } else if (Platform.isAndroid) {
      fallbackUrl = 'http://10.0.2.2:3000';
    } else if (Platform.isIOS) {
      fallbackUrl = 'http://localhost:3000';
    } else if (Platform.isWindows) {
      fallbackUrl = 'http://localhost:3000';
    } else {
      fallbackUrl = 'http://localhost:3000'; // Changed from 5000 to 3000
    }

    await saveServerUrl(fallbackUrl);
    debugPrint('Using fallback URL: $fallbackUrl');
    return fallbackUrl;
  }
}
