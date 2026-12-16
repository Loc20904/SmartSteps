import 'storage_interface.dart';
import 'platform_storage_stub.dart'
    if (dart.library.io) 'platform_storage_io.dart'
    if (dart.library.html) 'platform_storage_web.dart';

export 'storage_interface.dart';
PlatformStorage createPlatformStorage(dynamic directory) =>
    getPlatformStorage(directory);
