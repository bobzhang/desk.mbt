///|
/// Type and field, then the bytes rust-protobuf writes. Made by make_vectors.py.
let vectors : Array[(String, String)] = [
  ("EncodedVideoFrame:empty", ""),
  ("EncodedVideoFrame:filled", "0a0400ff800110011880f491f6e5ffffffff01"),
  ("EncodedVideoFrame:data", "0a0400ff8001"),
  ("EncodedVideoFrame:key", "1001"),
  ("EncodedVideoFrame:pts", "1880f491f6e5ffffffff01"),
  ("EncodedVideoFrames:empty", ""),
  (
    "EncodedVideoFrames:filled", "0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  (
    "EncodedVideoFrames:frames", "0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  ("RGB:empty", ""),
  ("RGB:filled", "0801"),
  ("RGB:compress", "0801"),
  ("YUV:empty", ""),
  ("YUV:filled", "080110b3ffffffffffffffff01"),
  ("YUV:compress", "0801"),
  ("YUV:stride", "10b3ffffffffffffffff01"),
  ("VideoFrame:empty", ""),
  (
    "VideoFrame:filled", "70b3ffffffffffffffff01322a0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  (
    "VideoFrame:vp9s", "322a0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  ("VideoFrame:rgb", "3a020801"),
  ("VideoFrame:yuv", "420d080110b3ffffffffffffffff01"),
  (
    "VideoFrame:h264s", "522a0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  (
    "VideoFrame:h265s", "5a2a0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  (
    "VideoFrame:vp8s", "622a0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  (
    "VideoFrame:av1s", "6a2a0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  ("VideoFrame:display", "70b3ffffffffffffffff01"),
  ("DisplayInfo:empty", ""),
  (
    "DisplayInfo:filled", "08990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c0",
  ),
  ("DisplayInfo:x", "089901"),
  ("DisplayInfo:y", "109901"),
  ("DisplayInfo:width", "18b3ffffffffffffffff01"),
  ("DisplayInfo:height", "20b3ffffffffffffffff01"),
  ("DisplayInfo:name", "2a0d68c3a96c6c6f20e6a18ce99da2"),
  ("DisplayInfo:online", "3001"),
  ("DisplayInfo:cursor_embedded", "3801"),
  (
    "DisplayInfo:original_resolution", "421608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("DisplayInfo:scale", "4900000000000002c0"),
  ("PortForward:empty", ""),
  (
    "PortForward:filled", "0a0d68c3a96c6c6f20e6a18ce99da210b3ffffffffffffffff011801",
  ),
  ("PortForward:host", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PortForward:port", "10b3ffffffffffffffff01"),
  ("PortForward:multiplex", "1801"),
  ("FileTransfer:empty", ""),
  ("FileTransfer:filled", "0a0d68c3a96c6c6f20e6a18ce99da21001"),
  ("FileTransfer:dir", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("FileTransfer:show_hidden", "1001"),
  ("ViewCamera:empty", ""),
  ("ViewCamera:filled", ""),
  ("OSLogin:empty", ""),
  (
    "OSLogin:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("OSLogin:username", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("OSLogin:password", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("LoginRequest:empty", ""),
  (
    "LoginRequest:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120400ff8001220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da2327f0804100218022002280230b3ffffffffffffffff01380240024802524708b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a08011001180120012801400158b3ffffffffffffffff0160027802800102880102900102980102480150faffffffffffffffff015a0d68c3a96c6c6f20e6a18ce99da2621e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da26a0d68c3a96c6c6f20e6a18ce99da2720400ff80018a010d68c3a96c6c6f20e6a18ce99da292010400ff80019801013a110a0d68c3a96c6c6f20e6a18ce99da21001",
  ),
  ("LoginRequest:username", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("LoginRequest:password", "120400ff8001"),
  ("LoginRequest:my_id", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("LoginRequest:my_name", "2a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "LoginRequest:option", "327f0804100218022002280230b3ffffffffffffffff01380240024802524708b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a08011001180120012801400158b3ffffffffffffffff0160027802800102880102900102980102",
  ),
  ("LoginRequest:file_transfer", "3a110a0d68c3a96c6c6f20e6a18ce99da21001"),
  (
    "LoginRequest:port_forward", "421c0a0d68c3a96c6c6f20e6a18ce99da210b3ffffffffffffffff011801",
  ),
  ("LoginRequest:view_camera", "7a00"),
  ("LoginRequest:terminal", "82010f0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("LoginRequest:video_ack_required", "4801"),
  ("LoginRequest:session_id", "50faffffffffffffffff01"),
  ("LoginRequest:version", "5a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "LoginRequest:os_login", "621e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("LoginRequest:my_platform", "6a0d68c3a96c6c6f20e6a18ce99da2"),
  ("LoginRequest:hwid", "720400ff8001"),
  ("LoginRequest:avatar", "8a010d68c3a96c6c6f20e6a18ce99da2"),
  ("LoginRequest:trusted_device_v2_token", "92010400ff8001"),
  ("LoginRequest:trusted_device_v2_supported", "980101"),
  ("Terminal:empty", ""),
  ("Terminal:filled", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("Terminal:service_id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("Auth2FA:empty", ""),
  ("Auth2FA:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120400ff80011801"),
  ("Auth2FA:code", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("Auth2FA:hwid", "120400ff8001"),
  ("Auth2FA:trust_this_device", "1801"),
  ("ChatMessage:empty", ""),
  ("ChatMessage:filled", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("ChatMessage:text", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("Features:empty", ""),
  ("Features:filled", "080110011801"),
  ("Features:privacy_mode", "0801"),
  ("Features:terminal", "1001"),
  ("Features:port_forward_mux", "1801"),
  ("CodecAbility:empty", ""),
  ("CodecAbility:filled", "08011001180120012801"),
  ("CodecAbility:vp8", "0801"),
  ("CodecAbility:vp9", "1001"),
  ("CodecAbility:av1", "1801"),
  ("CodecAbility:h264", "2001"),
  ("CodecAbility:h265", "2801"),
  ("SupportedEncoding:empty", ""),
  ("SupportedEncoding:filled", "08011001180120012a0a08011001180120012801"),
  ("SupportedEncoding:h264", "0801"),
  ("SupportedEncoding:h265", "1001"),
  ("SupportedEncoding:vp8", "1801"),
  ("SupportedEncoding:av1", "2001"),
  ("SupportedEncoding:i444", "2a0a08011001180120012801"),
  ("PeerInfo:empty", ""),
  (
    "PeerInfo:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2225008990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c0225008990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c028b3ffffffffffffffff0130013a0d68c3a96c6c6f20e6a18ce99da24a06080110011801521408011001180120012a0a080110011801200128015a300a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01620d68c3a96c6c6f20e6a18ce99da26a340a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da20a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da21080d0acf30e",
  ),
  ("PeerInfo:username", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerInfo:hostname", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerInfo:platform", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "PeerInfo:displays", "225008990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c0225008990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c0",
  ),
  ("PeerInfo:current_display", "28b3ffffffffffffffff01"),
  ("PeerInfo:sas_enabled", "3001"),
  ("PeerInfo:version", "3a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerInfo:features", "4a06080110011801"),
  ("PeerInfo:encoding", "521408011001180120012a0a08011001180120012801"),
  (
    "PeerInfo:resolutions", "5a300a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("PeerInfo:platform_additions", "620d68c3a96c6c6f20e6a18ce99da2"),
  (
    "PeerInfo:windows_sessions", "6a340a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da20a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da21080d0acf30e",
  ),
  ("WindowsSession:empty", ""),
  ("WindowsSession:filled", "0880d0acf30e120d68c3a96c6c6f20e6a18ce99da2"),
  ("WindowsSession:sid", "0880d0acf30e"),
  ("WindowsSession:name", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("LoginResponse:empty", ""),
  ("LoginResponse:filled", "180120012a0400ff80010a0d68c3a96c6c6f20e6a18ce99da2"),
  ("LoginResponse:error", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "LoginResponse:peer_info", "1282030a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2225008990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c0225008990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c028b3ffffffffffffffff0130013a0d68c3a96c6c6f20e6a18ce99da24a06080110011801521408011001180120012a0a080110011801200128015a300a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01620d68c3a96c6c6f20e6a18ce99da26a340a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da20a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da21080d0acf30e",
  ),
  ("LoginResponse:enable_trusted_devices", "1801"),
  ("LoginResponse:trusted_device_v2_supported", "2001"),
  ("LoginResponse:trusted_device_v2_token", "2a0400ff8001"),
  ("TouchScaleUpdate:empty", ""),
  ("TouchScaleUpdate:filled", "08b3ffffffffffffffff01"),
  ("TouchScaleUpdate:scale", "08b3ffffffffffffffff01"),
  ("TouchPanStart:empty", ""),
  ("TouchPanStart:filled", "08b3ffffffffffffffff0110b3ffffffffffffffff01"),
  ("TouchPanStart:x", "08b3ffffffffffffffff01"),
  ("TouchPanStart:y", "10b3ffffffffffffffff01"),
  ("TouchPanUpdate:empty", ""),
  ("TouchPanUpdate:filled", "08b3ffffffffffffffff0110b3ffffffffffffffff01"),
  ("TouchPanUpdate:x", "08b3ffffffffffffffff01"),
  ("TouchPanUpdate:y", "10b3ffffffffffffffff01"),
  ("TouchPanEnd:empty", ""),
  ("TouchPanEnd:filled", "08b3ffffffffffffffff0110b3ffffffffffffffff01"),
  ("TouchPanEnd:x", "08b3ffffffffffffffff01"),
  ("TouchPanEnd:y", "10b3ffffffffffffffff01"),
  ("TouchEvent:empty", ""),
  ("TouchEvent:filled", "0a0b08b3ffffffffffffffff01"),
  ("TouchEvent:scale_update", "0a0b08b3ffffffffffffffff01"),
  ("TouchEvent:pan_start", "121608b3ffffffffffffffff0110b3ffffffffffffffff01"),
  ("TouchEvent:pan_update", "1a1608b3ffffffffffffffff0110b3ffffffffffffffff01"),
  ("TouchEvent:pan_end", "221608b3ffffffffffffffff0110b3ffffffffffffffff01"),
  ("PointerDeviceEvent:empty", ""),
  ("PointerDeviceEvent:filled", "120265650a0d0a0b08b3ffffffffffffffff01"),
  ("PointerDeviceEvent:touch_event", "0a0d0a0b08b3ffffffffffffffff01"),
  ("PointerDeviceEvent:modifiers", "12026565"),
  ("MouseEvent:empty", ""),
  ("MouseEvent:filled", "08b3ffffffffffffffff0110990118990122026565"),
  ("MouseEvent:mask", "08b3ffffffffffffffff01"),
  ("MouseEvent:x", "109901"),
  ("MouseEvent:y", "189901"),
  ("MouseEvent:modifiers", "22026565"),
  ("KeyEvent:empty", ""),
  ("KeyEvent:filled", "080110014202656548031865"),
  ("KeyEvent:down", "0801"),
  ("KeyEvent:press", "1001"),
  ("KeyEvent:control_key", "1865"),
  ("KeyEvent:chr", "2080d0acf30e"),
  ("KeyEvent:unicode", "2880d0acf30e"),
  ("KeyEvent:seq", "320d68c3a96c6c6f20e6a18ce99da2"),
  ("KeyEvent:win2win_hotkey", "3880d0acf30e"),
  ("KeyEvent:modifiers", "42026565"),
  ("KeyEvent:mode", "4803"),
  ("CursorData:empty", ""),
  (
    "CursorData:filled", "08faffffffffffffffff0110990118990120b3ffffffffffffffff0128b3ffffffffffffffff01320400ff8001",
  ),
  ("CursorData:id", "08faffffffffffffffff01"),
  ("CursorData:hotx", "109901"),
  ("CursorData:hoty", "189901"),
  ("CursorData:width", "20b3ffffffffffffffff01"),
  ("CursorData:height", "28b3ffffffffffffffff01"),
  ("CursorData:colors", "320400ff8001"),
  ("CursorPosition:empty", ""),
  ("CursorPosition:filled", "089901109901"),
  ("CursorPosition:x", "089901"),
  ("CursorPosition:y", "109901"),
  ("Hash:empty", ""),
  (
    "Hash:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("Hash:salt", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("Hash:challenge", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("Clipboard:empty", ""),
  (
    "Clipboard:filled", "0801120400ff800118b3ffffffffffffffff0120b3ffffffffffffffff01281f320d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("Clipboard:compress", "0801"),
  ("Clipboard:content", "120400ff8001"),
  ("Clipboard:width", "18b3ffffffffffffffff01"),
  ("Clipboard:height", "20b3ffffffffffffffff01"),
  ("Clipboard:format", "281f"),
  ("Clipboard:special_name", "320d68c3a96c6c6f20e6a18ce99da2"),
  ("MultiClipboards:empty", ""),
  (
    "MultiClipboards:filled", "0a2f0801120400ff800118b3ffffffffffffffff0120b3ffffffffffffffff01281f320d68c3a96c6c6f20e6a18ce99da20a2f0801120400ff800118b3ffffffffffffffff0120b3ffffffffffffffff01281f320d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "MultiClipboards:clipboards", "0a2f0801120400ff800118b3ffffffffffffffff0120b3ffffffffffffffff01281f320d68c3a96c6c6f20e6a18ce99da20a2f0801120400ff800118b3ffffffffffffffff0120b3ffffffffffffffff01281f320d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("FileEntry:empty", ""),
  (
    "FileEntry:filled", "0805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  ("FileEntry:entry_type", "0805"),
  ("FileEntry:name", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("FileEntry:is_hidden", "1801"),
  ("FileEntry:size", "20faffffffffffffffff01"),
  ("FileEntry:modified_time", "28faffffffffffffffff01"),
  ("FileDirectory:empty", ""),
  (
    "FileDirectory:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  ("FileDirectory:id", "08b3ffffffffffffffff01"),
  ("FileDirectory:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  (
    "FileDirectory:entries", "1a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  ("ReadDir:empty", ""),
  ("ReadDir:filled", "0a0d68c3a96c6c6f20e6a18ce99da21001"),
  ("ReadDir:path", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("ReadDir:include_hidden", "1001"),
  ("ReadEmptyDirs:empty", ""),
  ("ReadEmptyDirs:filled", "0a0d68c3a96c6c6f20e6a18ce99da21001"),
  ("ReadEmptyDirs:path", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("ReadEmptyDirs:include_hidden", "1001"),
  ("ReadEmptyDirsResponse:empty", ""),
  (
    "ReadEmptyDirsResponse:filled", "0a0d68c3a96c6c6f20e6a18ce99da2127008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01127008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  ("ReadEmptyDirsResponse:path", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "ReadEmptyDirsResponse:empty_dirs", "127008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01127008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  ("ReadAllFiles:empty", ""),
  (
    "ReadAllFiles:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21801",
  ),
  ("ReadAllFiles:id", "08b3ffffffffffffffff01"),
  ("ReadAllFiles:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("ReadAllFiles:include_hidden", "1801"),
  ("FileRename:empty", ""),
  (
    "FileRename:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("FileRename:id", "08b3ffffffffffffffff01"),
  ("FileRename:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("FileRename:new_name", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("FileAction:empty", ""),
  ("FileAction:filled", "0a110a0d68c3a96c6c6f20e6a18ce99da21001"),
  ("FileAction:read_dir", "0a110a0d68c3a96c6c6f20e6a18ce99da21001"),
  (
    "FileAction:send", "122b08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2180120b3ffffffffffffffff0128013001",
  ),
  (
    "FileAction:receive", "1a860108b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff0120b3ffffffffffffffff0128faffffffffffffffff01",
  ),
  (
    "FileAction:create", "221a08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "FileAction:remove_dir", "2a1c08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21801",
  ),
  (
    "FileAction:remove_file", "321d08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2189901",
  ),
  (
    "FileAction:all_files", "3a1c08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21801",
  ),
  ("FileAction:cancel", "420b08b3ffffffffffffffff01"),
  ("FileAction:send_confirm", "4a1008b3ffffffffffffffff011099011801"),
  (
    "FileAction:rename", "522908b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("FileAction:read_empty_dirs", "5a110a0d68c3a96c6c6f20e6a18ce99da21001"),
  ("FileTransferCancel:empty", ""),
  ("FileTransferCancel:filled", "08b3ffffffffffffffff01"),
  ("FileTransferCancel:id", "08b3ffffffffffffffff01"),
  ("FileResponse:empty", ""),
  (
    "FileResponse:filled", "0a7008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  (
    "FileResponse:dir", "0a7008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  (
    "FileResponse:block", "121c08b3ffffffffffffffff011099011a0400ff800120012880d0acf30e",
  ),
  (
    "FileResponse:error", "1a1f08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21899012001",
  ),
  ("FileResponse:done", "220e08b3ffffffffffffffff01109901"),
  (
    "FileResponse:digest", "2a3508b3ffffffffffffffff0110990118faffffffffffffffff0120faffffffffffffffff012801300138faffffffffffffffff014001",
  ),
  (
    "FileResponse:empty_dirs", "32f3010a0d68c3a96c6c6f20e6a18ce99da2127008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01127008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  ("FileTransferDigest:empty", ""),
  (
    "FileTransferDigest:filled", "08b3ffffffffffffffff0110990118faffffffffffffffff0120faffffffffffffffff012801300138faffffffffffffffff014001",
  ),
  ("FileTransferDigest:id", "08b3ffffffffffffffff01"),
  ("FileTransferDigest:file_num", "109901"),
  ("FileTransferDigest:last_modified", "18faffffffffffffffff01"),
  ("FileTransferDigest:file_size", "20faffffffffffffffff01"),
  ("FileTransferDigest:is_upload", "2801"),
  ("FileTransferDigest:is_identical", "3001"),
  ("FileTransferDigest:transferred_size", "38faffffffffffffffff01"),
  ("FileTransferDigest:is_resume", "4001"),
  ("FileTransferBlock:empty", ""),
  (
    "FileTransferBlock:filled", "08b3ffffffffffffffff011099011a0400ff800120012880d0acf30e",
  ),
  ("FileTransferBlock:id", "08b3ffffffffffffffff01"),
  ("FileTransferBlock:file_num", "109901"),
  ("FileTransferBlock:data", "1a0400ff8001"),
  ("FileTransferBlock:compressed", "2001"),
  ("FileTransferBlock:blk_id", "2880d0acf30e"),
  ("FileTransferError:empty", ""),
  (
    "FileTransferError:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21899012001",
  ),
  ("FileTransferError:id", "08b3ffffffffffffffff01"),
  ("FileTransferError:error", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("FileTransferError:file_num", "189901"),
  ("FileTransferError:skipped", "2001"),
  ("FileTransferSendRequest:empty", ""),
  (
    "FileTransferSendRequest:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2180120b3ffffffffffffffff0128013001",
  ),
  ("FileTransferSendRequest:id", "08b3ffffffffffffffff01"),
  ("FileTransferSendRequest:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("FileTransferSendRequest:include_hidden", "1801"),
  ("FileTransferSendRequest:file_num", "20b3ffffffffffffffff01"),
  ("FileTransferSendRequest:file_type", "2801"),
  ("FileTransferSendRequest:skip_unreadable", "3001"),
  ("FileTransferSendConfirmRequest:empty", ""),
  ("FileTransferSendConfirmRequest:filled", "08b3ffffffffffffffff011099011801"),
  ("FileTransferSendConfirmRequest:id", "08b3ffffffffffffffff01"),
  ("FileTransferSendConfirmRequest:file_num", "109901"),
  ("FileTransferSendConfirmRequest:skip", "1801"),
  ("FileTransferSendConfirmRequest:offset_blk", "2080d0acf30e"),
  ("FileTransferDone:empty", ""),
  ("FileTransferDone:filled", "08b3ffffffffffffffff01109901"),
  ("FileTransferDone:id", "08b3ffffffffffffffff01"),
  ("FileTransferDone:file_num", "109901"),
  ("FileTransferReceiveRequest:empty", ""),
  (
    "FileTransferReceiveRequest:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff0120b3ffffffffffffffff0128faffffffffffffffff01",
  ),
  ("FileTransferReceiveRequest:id", "08b3ffffffffffffffff01"),
  ("FileTransferReceiveRequest:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  (
    "FileTransferReceiveRequest:files", "1a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  ("FileTransferReceiveRequest:file_num", "20b3ffffffffffffffff01"),
  ("FileTransferReceiveRequest:total_size", "28faffffffffffffffff01"),
  ("FileRemoveDir:empty", ""),
  (
    "FileRemoveDir:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21801",
  ),
  ("FileRemoveDir:id", "08b3ffffffffffffffff01"),
  ("FileRemoveDir:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("FileRemoveDir:recursive", "1801"),
  ("FileRemoveFile:empty", ""),
  (
    "FileRemoveFile:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2189901",
  ),
  ("FileRemoveFile:id", "08b3ffffffffffffffff01"),
  ("FileRemoveFile:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("FileRemoveFile:file_num", "189901"),
  ("FileDirCreate:empty", ""),
  (
    "FileDirCreate:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("FileDirCreate:id", "08b3ffffffffffffffff01"),
  ("FileDirCreate:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("CliprdrMonitorReady:empty", ""),
  ("CliprdrMonitorReady:filled", ""),
  ("CliprdrFormat:empty", ""),
  (
    "CliprdrFormat:filled", "10b3ffffffffffffffff011a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("CliprdrFormat:id", "10b3ffffffffffffffff01"),
  ("CliprdrFormat:format", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("CliprdrServerFormatList:empty", ""),
  (
    "CliprdrServerFormatList:filled", "121a10b3ffffffffffffffff011a0d68c3a96c6c6f20e6a18ce99da2121a10b3ffffffffffffffff011a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "CliprdrServerFormatList:formats", "121a10b3ffffffffffffffff011a0d68c3a96c6c6f20e6a18ce99da2121a10b3ffffffffffffffff011a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("CliprdrServerFormatListResponse:empty", ""),
  ("CliprdrServerFormatListResponse:filled", "10b3ffffffffffffffff01"),
  ("CliprdrServerFormatListResponse:msg_flags", "10b3ffffffffffffffff01"),
  ("CliprdrServerFormatDataRequest:empty", ""),
  ("CliprdrServerFormatDataRequest:filled", "10b3ffffffffffffffff01"),
  (
    "CliprdrServerFormatDataRequest:requested_format_id", "10b3ffffffffffffffff01",
  ),
  ("CliprdrServerFormatDataResponse:empty", ""),
  (
    "CliprdrServerFormatDataResponse:filled", "10b3ffffffffffffffff011a0400ff8001",
  ),
  ("CliprdrServerFormatDataResponse:msg_flags", "10b3ffffffffffffffff01"),
  ("CliprdrServerFormatDataResponse:format_data", "1a0400ff8001"),
  ("CliprdrFileContentsRequest:empty", ""),
  (
    "CliprdrFileContentsRequest:filled", "10b3ffffffffffffffff0118b3ffffffffffffffff0120b3ffffffffffffffff0128b3ffffffffffffffff0130b3ffffffffffffffff0138b3ffffffffffffffff01400148b3ffffffffffffffff01",
  ),
  ("CliprdrFileContentsRequest:stream_id", "10b3ffffffffffffffff01"),
  ("CliprdrFileContentsRequest:list_index", "18b3ffffffffffffffff01"),
  ("CliprdrFileContentsRequest:dw_flags", "20b3ffffffffffffffff01"),
  ("CliprdrFileContentsRequest:n_position_low", "28b3ffffffffffffffff01"),
  ("CliprdrFileContentsRequest:n_position_high", "30b3ffffffffffffffff01"),
  ("CliprdrFileContentsRequest:cb_requested", "38b3ffffffffffffffff01"),
  ("CliprdrFileContentsRequest:have_clip_data_id", "4001"),
  ("CliprdrFileContentsRequest:clip_data_id", "48b3ffffffffffffffff01"),
  ("CliprdrFileContentsResponse:empty", ""),
  (
    "CliprdrFileContentsResponse:filled", "18b3ffffffffffffffff0120b3ffffffffffffffff012a0400ff8001",
  ),
  ("CliprdrFileContentsResponse:msg_flags", "18b3ffffffffffffffff01"),
  ("CliprdrFileContentsResponse:stream_id", "20b3ffffffffffffffff01"),
  ("CliprdrFileContentsResponse:requested_data", "2a0400ff8001"),
  ("CliprdrTryEmpty:empty", ""),
  ("CliprdrTryEmpty:filled", ""),
  ("CliprdrFile:empty", ""),
  ("CliprdrFile:filled", "0a0d68c3a96c6c6f20e6a18ce99da210faffffffffffffffff01"),
  ("CliprdrFile:name", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("CliprdrFile:size", "10faffffffffffffffff01"),
  ("CliprdrFiles:empty", ""),
  (
    "CliprdrFiles:filled", "0a1a0a0d68c3a96c6c6f20e6a18ce99da210faffffffffffffffff010a1a0a0d68c3a96c6c6f20e6a18ce99da210faffffffffffffffff01",
  ),
  (
    "CliprdrFiles:files", "0a1a0a0d68c3a96c6c6f20e6a18ce99da210faffffffffffffffff010a1a0a0d68c3a96c6c6f20e6a18ce99da210faffffffffffffffff01",
  ),
  ("Cliprdr:empty", ""),
  ("Cliprdr:filled", "0a00"),
  ("Cliprdr:ready", "0a00"),
  (
    "Cliprdr:format_list", "1238121a10b3ffffffffffffffff011a0d68c3a96c6c6f20e6a18ce99da2121a10b3ffffffffffffffff011a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("Cliprdr:format_list_response", "1a0b10b3ffffffffffffffff01"),
  ("Cliprdr:format_data_request", "220b10b3ffffffffffffffff01"),
  ("Cliprdr:format_data_response", "2a1110b3ffffffffffffffff011a0400ff8001"),
  (
    "Cliprdr:file_contents_request", "324f10b3ffffffffffffffff0118b3ffffffffffffffff0120b3ffffffffffffffff0128b3ffffffffffffffff0130b3ffffffffffffffff0138b3ffffffffffffffff01400148b3ffffffffffffffff01",
  ),
  (
    "Cliprdr:file_contents_response", "3a1c18b3ffffffffffffffff0120b3ffffffffffffffff012a0400ff8001",
  ),
  ("Cliprdr:try_empty", "4200"),
  (
    "Cliprdr:files", "4a380a1a0a0d68c3a96c6c6f20e6a18ce99da210faffffffffffffffff010a1a0a0d68c3a96c6c6f20e6a18ce99da210faffffffffffffffff01",
  ),
  ("Resolution:empty", ""),
  ("Resolution:filled", "08b3ffffffffffffffff0110b3ffffffffffffffff01"),
  ("Resolution:width", "08b3ffffffffffffffff01"),
  ("Resolution:height", "10b3ffffffffffffffff01"),
  ("DisplayResolution:empty", ""),
  (
    "DisplayResolution:filled", "08b3ffffffffffffffff01121608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("DisplayResolution:display", "08b3ffffffffffffffff01"),
  (
    "DisplayResolution:resolution", "121608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("SupportedResolutions:empty", ""),
  (
    "SupportedResolutions:filled", "0a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  (
    "SupportedResolutions:resolutions", "0a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("SwitchDisplay:empty", ""),
  (
    "SwitchDisplay:filled", "08b3ffffffffffffffff0110990118990120b3ffffffffffffffff0128b3ffffffffffffffff0130013a300a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01421608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("SwitchDisplay:display", "08b3ffffffffffffffff01"),
  ("SwitchDisplay:x", "109901"),
  ("SwitchDisplay:y", "189901"),
  ("SwitchDisplay:width", "20b3ffffffffffffffff01"),
  ("SwitchDisplay:height", "28b3ffffffffffffffff01"),
  ("SwitchDisplay:cursor_embedded", "3001"),
  (
    "SwitchDisplay:resolutions", "3a300a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  (
    "SwitchDisplay:original_resolution", "421608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("CaptureDisplays:empty", ""),
  (
    "CaptureDisplays:filled", "0a14b3ffffffffffffffff01b3ffffffffffffffff011214b3ffffffffffffffff01b3ffffffffffffffff011a14b3ffffffffffffffff01b3ffffffffffffffff01",
  ),
  ("CaptureDisplays:add", "0a14b3ffffffffffffffff01b3ffffffffffffffff01"),
  ("CaptureDisplays:sub", "1214b3ffffffffffffffff01b3ffffffffffffffff01"),
  ("CaptureDisplays:set", "1a14b3ffffffffffffffff01b3ffffffffffffffff01"),
  ("ToggleVirtualDisplay:empty", ""),
  ("ToggleVirtualDisplay:filled", "08b3ffffffffffffffff011001"),
  ("ToggleVirtualDisplay:display", "08b3ffffffffffffffff01"),
  ("ToggleVirtualDisplay:on", "1001"),
  ("TogglePrivacyMode:empty", ""),
  ("TogglePrivacyMode:filled", "0a0d68c3a96c6c6f20e6a18ce99da21001"),
  ("TogglePrivacyMode:impl_key", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("TogglePrivacyMode:on", "1001"),
  ("PermissionInfo:empty", ""),
  ("PermissionInfo:filled", "08081001"),
  ("PermissionInfo:permission", "0808"),
  ("PermissionInfo:enabled", "1001"),
  ("SupportedDecoding:empty", ""),
  (
    "SupportedDecoding:filled", "08b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a080110011801200128014001",
  ),
  ("SupportedDecoding:ability_vp9", "08b3ffffffffffffffff01"),
  ("SupportedDecoding:ability_h264", "10b3ffffffffffffffff01"),
  ("SupportedDecoding:ability_h265", "18b3ffffffffffffffff01"),
  ("SupportedDecoding:prefer", "2005"),
  ("SupportedDecoding:ability_vp8", "28b3ffffffffffffffff01"),
  ("SupportedDecoding:ability_av1", "30b3ffffffffffffffff01"),
  ("SupportedDecoding:i444", "3a0a08011001180120012801"),
  ("SupportedDecoding:prefer_chroma", "4001"),
  ("OptionMessage:empty", ""),
  (
    "OptionMessage:filled", "0804100218022002280230b3ffffffffffffffff01380240024802524708b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a08011001180120012801400158b3ffffffffffffffff0160027802800102880102900102980102",
  ),
  ("OptionMessage:image_quality", "0804"),
  ("OptionMessage:lock_after_session_end", "1002"),
  ("OptionMessage:show_remote_cursor", "1802"),
  ("OptionMessage:privacy_mode", "2002"),
  ("OptionMessage:block_input", "2802"),
  ("OptionMessage:custom_image_quality", "30b3ffffffffffffffff01"),
  ("OptionMessage:disable_audio", "3802"),
  ("OptionMessage:disable_clipboard", "4002"),
  ("OptionMessage:enable_file_transfer", "4802"),
  (
    "OptionMessage:supported_decoding", "524708b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a080110011801200128014001",
  ),
  ("OptionMessage:custom_fps", "58b3ffffffffffffffff01"),
  ("OptionMessage:disable_keyboard", "6002"),
  ("OptionMessage:follow_remote_cursor", "7802"),
  ("OptionMessage:follow_remote_window", "800102"),
  ("OptionMessage:disable_camera", "880102"),
  ("OptionMessage:terminal_persistent", "900102"),
  ("OptionMessage:show_my_cursor", "980102"),
  ("TestDelay:empty", ""),
  ("TestDelay:filled", "0880f491f6e5ffffffff0110011880d0acf30e2080d0acf30e"),
  ("TestDelay:time", "0880f491f6e5ffffffff01"),
  ("TestDelay:from_client", "1001"),
  ("TestDelay:last_delay", "1880d0acf30e"),
  ("TestDelay:target_bitrate", "2080d0acf30e"),
  ("PublicKey:empty", ""),
  ("PublicKey:filled", "0a0400ff8001120400ff80011880d0acf30e"),
  ("PublicKey:asymmetric_value", "0a0400ff8001"),
  ("PublicKey:symmetric_value", "120400ff8001"),
  ("PublicKey:kx_version", "1880d0acf30e"),
  ("SignedId:empty", ""),
  ("SignedId:filled", "0a0400ff8001"),
  ("SignedId:id", "0a0400ff8001"),
  ("AudioFormat:empty", ""),
  ("AudioFormat:filled", "0880d0acf30e1080d0acf30e"),
  ("AudioFormat:sample_rate", "0880d0acf30e"),
  ("AudioFormat:channels", "1080d0acf30e"),
  ("AudioFrame:empty", ""),
  ("AudioFrame:filled", "0a0400ff8001"),
  ("AudioFrame:data", "0a0400ff8001"),
  ("MessageBox:empty", ""),
  (
    "MessageBox:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("MessageBox:msgtype", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("MessageBox:title", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("MessageBox:text", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("MessageBox:link", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("BackNotification:empty", ""),
  (
    "BackNotification:filled", "1a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da2080b",
  ),
  ("BackNotification:privacy_mode_state", "080b"),
  ("BackNotification:block_input_state", "1005"),
  ("BackNotification:details", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("BackNotification:impl_key", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("ElevationRequestWithLogon:empty", ""),
  (
    "ElevationRequestWithLogon:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("ElevationRequestWithLogon:username", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("ElevationRequestWithLogon:password", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("ElevationRequest:empty", ""),
  ("ElevationRequest:filled", "0801"),
  ("ElevationRequest:direct", "0801"),
  (
    "ElevationRequest:logon", "121e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("SwitchSidesRequest:empty", ""),
  ("SwitchSidesRequest:filled", "0a0400ff8001"),
  ("SwitchSidesRequest:uuid", "0a0400ff8001"),
  ("SwitchSidesResponse:empty", ""),
  (
    "SwitchSidesResponse:filled", "0a0400ff800112b2020a0d68c3a96c6c6f20e6a18ce99da2120400ff8001220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da2327f0804100218022002280230b3ffffffffffffffff01380240024802524708b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a08011001180120012801400158b3ffffffffffffffff0160027802800102880102900102980102480150faffffffffffffffff015a0d68c3a96c6c6f20e6a18ce99da2621e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da26a0d68c3a96c6c6f20e6a18ce99da2720400ff80018a010d68c3a96c6c6f20e6a18ce99da292010400ff80019801013a110a0d68c3a96c6c6f20e6a18ce99da21001",
  ),
  ("SwitchSidesResponse:uuid", "0a0400ff8001"),
  (
    "SwitchSidesResponse:lr", "12b2020a0d68c3a96c6c6f20e6a18ce99da2120400ff8001220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da2327f0804100218022002280230b3ffffffffffffffff01380240024802524708b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a08011001180120012801400158b3ffffffffffffffff0160027802800102880102900102980102480150faffffffffffffffff015a0d68c3a96c6c6f20e6a18ce99da2621e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da26a0d68c3a96c6c6f20e6a18ce99da2720400ff80018a010d68c3a96c6c6f20e6a18ce99da292010400ff80019801013a110a0d68c3a96c6c6f20e6a18ce99da21001",
  ),
  ("SwitchBack:empty", ""),
  ("SwitchBack:filled", ""),
  ("PluginRequest:empty", ""),
  ("PluginRequest:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120400ff8001"),
  ("PluginRequest:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PluginRequest:content", "120400ff8001"),
  ("PluginFailure:empty", ""),
  (
    "PluginFailure:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("PluginFailure:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PluginFailure:name", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("PluginFailure:msg", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("WindowsSessions:empty", ""),
  (
    "WindowsSessions:filled", "0a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da20a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da21080d0acf30e",
  ),
  (
    "WindowsSessions:sessions", "0a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da20a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("WindowsSessions:current_sid", "1080d0acf30e"),
  ("MessageQuery:empty", ""),
  ("MessageQuery:filled", "08b3ffffffffffffffff01"),
  ("MessageQuery:switch_display", "08b3ffffffffffffffff01"),
  ("Misc:empty", ""),
  ("Misc:filled", "220f0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("Misc:chat_message", "220f0a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "Misc:switch_display", "2a7308b3ffffffffffffffff0110990118990120b3ffffffffffffffff0128b3ffffffffffffffff0130013a300a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01421608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("Misc:permission_info", "320408081001"),
  (
    "Misc:option", "3a7f0804100218022002280230b3ffffffffffffffff01380240024802524708b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a08011001180120012801400158b3ffffffffffffffff0160027802800102880102900102980102",
  ),
  ("Misc:audio_format", "420c0880d0acf30e1080d0acf30e"),
  ("Misc:close_reason", "4a0d68c3a96c6c6f20e6a18ce99da2"),
  ("Misc:refresh_video", "5001"),
  ("Misc:video_received", "6001"),
  (
    "Misc:back_notification", "6a201a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da2080b",
  ),
  ("Misc:restart_remote_device", "7001"),
  ("Misc:uac", "7801"),
  ("Misc:foreground_window_elevated", "800101"),
  ("Misc:stop_service", "880101"),
  ("Misc:elevation_request", "9201020801"),
  ("Misc:elevation_response", "9a010d68c3a96c6c6f20e6a18ce99da2"),
  ("Misc:portable_service_running", "a00101"),
  ("Misc:switch_sides_request", "aa01060a0400ff8001"),
  ("Misc:switch_back", "b20100"),
  (
    "Misc:change_resolution", "c2011608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("Misc:plugin_request", "ca01150a0d68c3a96c6c6f20e6a18ce99da2120400ff8001"),
  (
    "Misc:plugin_failure", "d2012d0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("Misc:full_speed_fps", "d80180d0acf30e"),
  ("Misc:auto_adjust_fps", "e00180d0acf30e"),
  ("Misc:client_record_status", "e80101"),
  (
    "Misc:capture_displays", "f201420a14b3ffffffffffffffff01b3ffffffffffffffff011214b3ffffffffffffffff01b3ffffffffffffffff011a14b3ffffffffffffffff01b3ffffffffffffffff01",
  ),
  ("Misc:refresh_video_display", "f801b3ffffffffffffffff01"),
  ("Misc:toggle_virtual_display", "82020d08b3ffffffffffffffff011001"),
  ("Misc:toggle_privacy_mode", "8a02110a0d68c3a96c6c6f20e6a18ce99da21001"),
  ("Misc:supported_encoding", "92021408011001180120012a0a08011001180120012801"),
  ("Misc:selected_sid", "980280d0acf30e"),
  (
    "Misc:change_display_resolution", "a2022308b3ffffffffffffffff01121608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  ("Misc:message_query", "aa020b08b3ffffffffffffffff01"),
  ("Misc:follow_current_display", "b002b3ffffffffffffffff01"),
  ("Misc:request_cursor_data", "b802faffffffffffffffff01"),
  ("VoiceCallRequest:empty", ""),
  ("VoiceCallRequest:filled", "0880f491f6e5ffffffff011001"),
  ("VoiceCallRequest:req_timestamp", "0880f491f6e5ffffffff01"),
  ("VoiceCallRequest:is_connect", "1001"),
  ("VoiceCallResponse:empty", ""),
  (
    "VoiceCallResponse:filled", "08011080f491f6e5ffffffff011880f491f6e5ffffffff01",
  ),
  ("VoiceCallResponse:accepted", "0801"),
  ("VoiceCallResponse:req_timestamp", "1080f491f6e5ffffffff01"),
  ("VoiceCallResponse:ack_timestamp", "1880f491f6e5ffffffff01"),
  ("ScreenshotRequest:empty", ""),
  (
    "ScreenshotRequest:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("ScreenshotRequest:display", "08b3ffffffffffffffff01"),
  ("ScreenshotRequest:sid", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("ScreenshotResponse:empty", ""),
  (
    "ScreenshotResponse:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0400ff8001",
  ),
  ("ScreenshotResponse:sid", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("ScreenshotResponse:msg", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("ScreenshotResponse:data", "1a0400ff8001"),
  ("OpenTerminal:empty", ""),
  ("OpenTerminal:filled", "08b3ffffffffffffffff011080d0acf30e1880d0acf30e"),
  ("OpenTerminal:terminal_id", "08b3ffffffffffffffff01"),
  ("OpenTerminal:rows", "1080d0acf30e"),
  ("OpenTerminal:cols", "1880d0acf30e"),
  ("ResizeTerminal:empty", ""),
  ("ResizeTerminal:filled", "08b3ffffffffffffffff011080d0acf30e1880d0acf30e"),
  ("ResizeTerminal:terminal_id", "08b3ffffffffffffffff01"),
  ("ResizeTerminal:rows", "1080d0acf30e"),
  ("ResizeTerminal:cols", "1880d0acf30e"),
  ("TerminalData:empty", ""),
  ("TerminalData:filled", "08b3ffffffffffffffff01120400ff80011801"),
  ("TerminalData:terminal_id", "08b3ffffffffffffffff01"),
  ("TerminalData:data", "120400ff8001"),
  ("TerminalData:compressed", "1801"),
  ("CloseTerminal:empty", ""),
  ("CloseTerminal:filled", "08b3ffffffffffffffff01"),
  ("CloseTerminal:terminal_id", "08b3ffffffffffffffff01"),
  ("TerminalAction:empty", ""),
  (
    "TerminalAction:filled", "0a1708b3ffffffffffffffff011080d0acf30e1880d0acf30e",
  ),
  ("TerminalAction:open", "0a1708b3ffffffffffffffff011080d0acf30e1880d0acf30e"),
  ("TerminalAction:data", "121308b3ffffffffffffffff01120400ff80011801"),
  (
    "TerminalAction:resize", "1a1708b3ffffffffffffffff011080d0acf30e1880d0acf30e",
  ),
  ("TerminalAction:close", "220b08b3ffffffffffffffff01"),
  ("TerminalOpened:empty", ""),
  (
    "TerminalOpened:filled", "08b3ffffffffffffffff0110011a0d68c3a96c6c6f20e6a18ce99da22080d0acf30e2a0d68c3a96c6c6f20e6a18ce99da23214b3ffffffffffffffff01b3ffffffffffffffff013801",
  ),
  ("TerminalOpened:terminal_id", "08b3ffffffffffffffff01"),
  ("TerminalOpened:success", "1001"),
  ("TerminalOpened:message", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("TerminalOpened:pid", "2080d0acf30e"),
  ("TerminalOpened:service_id", "2a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "TerminalOpened:persistent_sessions", "3214b3ffffffffffffffff01b3ffffffffffffffff01",
  ),
  ("TerminalOpened:replay_terminal_output", "3801"),
  ("TerminalClosed:empty", ""),
  ("TerminalClosed:filled", "08b3ffffffffffffffff0110b3ffffffffffffffff01"),
  ("TerminalClosed:terminal_id", "08b3ffffffffffffffff01"),
  ("TerminalClosed:exit_code", "10b3ffffffffffffffff01"),
  ("TerminalError:empty", ""),
  (
    "TerminalError:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("TerminalError:terminal_id", "08b3ffffffffffffffff01"),
  ("TerminalError:message", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("TerminalResponse:empty", ""),
  (
    "TerminalResponse:filled", "0a4908b3ffffffffffffffff0110011a0d68c3a96c6c6f20e6a18ce99da22080d0acf30e2a0d68c3a96c6c6f20e6a18ce99da23214b3ffffffffffffffff01b3ffffffffffffffff013801",
  ),
  (
    "TerminalResponse:opened", "0a4908b3ffffffffffffffff0110011a0d68c3a96c6c6f20e6a18ce99da22080d0acf30e2a0d68c3a96c6c6f20e6a18ce99da23214b3ffffffffffffffff01b3ffffffffffffffff013801",
  ),
  ("TerminalResponse:data", "121308b3ffffffffffffffff01120400ff80011801"),
  (
    "TerminalResponse:closed", "1a1608b3ffffffffffffffff0110b3ffffffffffffffff01",
  ),
  (
    "TerminalResponse:error", "221a08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("PortForwardOpen:empty", ""),
  (
    "PortForwardOpen:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da218b3ffffffffffffffff012080d0acf30e",
  ),
  ("PortForwardOpen:channel_id", "08b3ffffffffffffffff01"),
  ("PortForwardOpen:host", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("PortForwardOpen:port", "18b3ffffffffffffffff01"),
  ("PortForwardOpen:window", "2080d0acf30e"),
  ("PortForwardOpened:empty", ""),
  (
    "PortForwardOpened:filled", "08b3ffffffffffffffff0110011a0d68c3a96c6c6f20e6a18ce99da22080d0acf30e",
  ),
  ("PortForwardOpened:channel_id", "08b3ffffffffffffffff01"),
  ("PortForwardOpened:success", "1001"),
  ("PortForwardOpened:message", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PortForwardOpened:window", "2080d0acf30e"),
  ("PortForwardData:empty", ""),
  ("PortForwardData:filled", "08b3ffffffffffffffff01120400ff8001"),
  ("PortForwardData:channel_id", "08b3ffffffffffffffff01"),
  ("PortForwardData:data", "120400ff8001"),
  ("PortForwardClose:empty", ""),
  ("PortForwardClose:filled", "08b3ffffffffffffffff01"),
  ("PortForwardClose:channel_id", "08b3ffffffffffffffff01"),
  ("PortForwardWindowUpdate:empty", ""),
  ("PortForwardWindowUpdate:filled", "08b3ffffffffffffffff011080d0acf30e"),
  ("PortForwardWindowUpdate:channel_id", "08b3ffffffffffffffff01"),
  ("PortForwardWindowUpdate:add", "1080d0acf30e"),
  ("PortForwardChannel:empty", ""),
  (
    "PortForwardChannel:filled", "0a2b08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da218b3ffffffffffffffff012080d0acf30e",
  ),
  (
    "PortForwardChannel:open", "0a2b08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da218b3ffffffffffffffff012080d0acf30e",
  ),
  (
    "PortForwardChannel:opened", "122208b3ffffffffffffffff0110011a0d68c3a96c6c6f20e6a18ce99da22080d0acf30e",
  ),
  ("PortForwardChannel:data", "1a1108b3ffffffffffffffff01120400ff8001"),
  ("PortForwardChannel:close", "220b08b3ffffffffffffffff01"),
  ("PortForwardChannel:window_update", "2a1108b3ffffffffffffffff011080d0acf30e"),
  ("Message:empty", ""),
  ("Message:filled", "1a060a0400ff8001"),
  ("Message:signed_id", "1a060a0400ff8001"),
  ("Message:public_key", "22120a0400ff8001120400ff80011880d0acf30e"),
  (
    "Message:test_delay", "2a190880f491f6e5ffffffff0110011880d0acf30e2080d0acf30e",
  ),
  (
    "Message:video_frame", "323770b3ffffffffffffffff01322a0a130a0400ff800110011880f491f6e5ffffffff010a130a0400ff800110011880f491f6e5ffffffff01",
  ),
  (
    "Message:login_request", "3ab2020a0d68c3a96c6c6f20e6a18ce99da2120400ff8001220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da2327f0804100218022002280230b3ffffffffffffffff01380240024802524708b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a0a08011001180120012801400158b3ffffffffffffffff0160027802800102880102900102980102480150faffffffffffffffff015a0d68c3a96c6c6f20e6a18ce99da2621e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da26a0d68c3a96c6c6f20e6a18ce99da2720400ff80018a010d68c3a96c6c6f20e6a18ce99da292010400ff80019801013a110a0d68c3a96c6c6f20e6a18ce99da21001",
  ),
  (
    "Message:login_response", "4219180120012a0400ff80010a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "Message:hash", "4a1e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("Message:mouse_event", "521508b3ffffffffffffffff0110990118990122026565"),
  ("Message:audio_frame", "5a060a0400ff8001"),
  (
    "Message:cursor_data", "622d08faffffffffffffffff0110990118990120b3ffffffffffffffff0128b3ffffffffffffffff01320400ff8001",
  ),
  ("Message:cursor_position", "6a06089901109901"),
  ("Message:cursor_id", "70faffffffffffffffff01"),
  ("Message:key_event", "7a0c080110014202656548031865"),
  (
    "Message:clipboard", "82012f0801120400ff800118b3ffffffffffffffff0120b3ffffffffffffffff01281f320d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("Message:file_action", "8a01130a110a0d68c3a96c6c6f20e6a18ce99da21001"),
  (
    "Message:file_response", "9201720a7008b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da21a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff011a290805120d68c3a96c6c6f20e6a18ce99da2180120faffffffffffffffff0128faffffffffffffffff01",
  ),
  ("Message:misc", "9a0111220f0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("Message:cliprdr", "a201020a00"),
  (
    "Message:message_box", "aa013c0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "Message:switch_sides_response", "b201b1020a0400ff800112a8020a0d68c3a96c6c6f20e6a18ce99da2120400ff8001220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da232750804100218022002280230b3ffffffffffffffff01380240024802523d08b3ffffffffffffffff0110b3ffffffffffffffff0118b3ffffffffffffffff01200528b3ffffffffffffffff0130b3ffffffffffffffff013a00400158b3ffffffffffffffff0160027802800102880102900102980102480150faffffffffffffffff015a0d68c3a96c6c6f20e6a18ce99da2621e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da26a0d68c3a96c6c6f20e6a18ce99da2720400ff80018a010d68c3a96c6c6f20e6a18ce99da292010400ff80019801013a110a0d68c3a96c6c6f20e6a18ce99da21001",
  ),
  ("Message:voice_call_request", "ba010d0880f491f6e5ffffffff011001"),
  (
    "Message:voice_call_response", "c2011808011080f491f6e5ffffffff011880f491f6e5ffffffff01",
  ),
  (
    "Message:peer_info", "ca0182030a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2225008990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c0225008990110990118b3ffffffffffffffff0120b3ffffffffffffffff012a0d68c3a96c6c6f20e6a18ce99da230013801421608b3ffffffffffffffff0110b3ffffffffffffffff014900000000000002c028b3ffffffffffffffff0130013a0d68c3a96c6c6f20e6a18ce99da24a06080110011801521408011001180120012a0a080110011801200128015a300a1608b3ffffffffffffffff0110b3ffffffffffffffff010a1608b3ffffffffffffffff0110b3ffffffffffffffff01620d68c3a96c6c6f20e6a18ce99da26a340a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da20a150880d0acf30e120d68c3a96c6c6f20e6a18ce99da21080d0acf30e",
  ),
  (
    "Message:pointer_device_event", "d20113120265650a0d0a0b08b3ffffffffffffffff01",
  ),
  ("Message:auth_2fa", "da01170a0d68c3a96c6c6f20e6a18ce99da2120400ff80011801"),
  (
    "Message:multi_clipboards", "e201620a2f0801120400ff800118b3ffffffffffffffff0120b3ffffffffffffffff01281f320d68c3a96c6c6f20e6a18ce99da20a2f0801120400ff800118b3ffffffffffffffff0120b3ffffffffffffffff01281f320d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "Message:screenshot_request", "ea011a08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "Message:screenshot_response", "f201240a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0400ff8001",
  ),
  (
    "Message:terminal_action", "fa01190a1708b3ffffffffffffffff011080d0acf30e1880d0acf30e",
  ),
  (
    "Message:terminal_response", "82024b0a4908b3ffffffffffffffff0110011a0d68c3a96c6c6f20e6a18ce99da22080d0acf30e2a0d68c3a96c6c6f20e6a18ce99da23214b3ffffffffffffffff01b3ffffffffffffffff013801",
  ),
  (
    "Message:port_forward_channel", "8a022d0a2b08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da218b3ffffffffffffffff012080d0acf30e",
  ),
  (
    "Message:os_login", "92021e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("IdPk:empty", ""),
  (
    "IdPk:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120400ff80011a0d68c3a96c6c6f20e6a18ce99da22080d0acf30e",
  ),
  ("IdPk:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("IdPk:pk", "120400ff8001"),
  ("IdPk:dtls_fingerprint", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("IdPk:kx_version", "2080d0acf30e"),
  ("RegisterPeer:empty", ""),
  (
    "RegisterPeer:filled", "0a0d68c3a96c6c6f20e6a18ce99da210b3ffffffffffffffff01",
  ),
  ("RegisterPeer:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("RegisterPeer:serial", "10b3ffffffffffffffff01"),
  ("RegisterPeerResponse:empty", ""),
  ("RegisterPeerResponse:filled", "1001"),
  ("RegisterPeerResponse:request_pk", "1001"),
  ("PunchHoleRequest:empty", ""),
  (
    "PunchHoleRequest:filled", "0a0d68c3a96c6c6f20e6a18ce99da210021a0d68c3a96c6c6f20e6a18ce99da220052a0d68c3a96c6c6f20e6a18ce99da2320d68c3a96c6c6f20e6a18ce99da238b3ffffffffffffffff01400148b3ffffffffffffffff01520400ff80015a0d68c3a96c6c6f20e6a18ce99da2620d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("PunchHoleRequest:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleRequest:nat_type", "1002"),
  ("PunchHoleRequest:licence_key", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleRequest:conn_type", "2005"),
  ("PunchHoleRequest:token", "2a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleRequest:version", "320d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleRequest:udp_port", "38b3ffffffffffffffff01"),
  ("PunchHoleRequest:force_relay", "4001"),
  ("PunchHoleRequest:upnp_port", "48b3ffffffffffffffff01"),
  ("PunchHoleRequest:socket_addr_v6", "520400ff8001"),
  ("PunchHoleRequest:switch_code", "5a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleRequest:webrtc_sdp_offer", "620d68c3a96c6c6f20e6a18ce99da2"),
  ("ControlPermissions:empty", ""),
  ("ControlPermissions:filled", "08faffffffffffffffff01"),
  ("ControlPermissions:permissions", "08faffffffffffffffff01"),
  ("ControlledContext:empty", ""),
  ("ControlledContext:filled", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("ControlledContext:conn_audit_ref", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHole:empty", ""),
  (
    "PunchHole:filled", "0a0400ff8001120d68c3a96c6c6f20e6a18ce99da2180220b3ffffffffffffffff01280130b3ffffffffffffffff013a0400ff8001420b08faffffffffffffffff014a0f0a0d68c3a96c6c6f20e6a18ce99da2520d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("PunchHole:socket_addr", "0a0400ff8001"),
  ("PunchHole:relay_server", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHole:nat_type", "1802"),
  ("PunchHole:udp_port", "20b3ffffffffffffffff01"),
  ("PunchHole:force_relay", "2801"),
  ("PunchHole:upnp_port", "30b3ffffffffffffffff01"),
  ("PunchHole:socket_addr_v6", "3a0400ff8001"),
  ("PunchHole:control_permissions", "420b08faffffffffffffffff01"),
  ("PunchHole:controlled_context", "4a0f0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHole:webrtc_sdp_offer", "520d68c3a96c6c6f20e6a18ce99da2"),
  ("TestNatRequest:empty", ""),
  ("TestNatRequest:filled", "08b3ffffffffffffffff01"),
  ("TestNatRequest:serial", "08b3ffffffffffffffff01"),
  ("TestNatResponse:empty", ""),
  (
    "TestNatResponse:filled", "08b3ffffffffffffffff01122908b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("TestNatResponse:port", "08b3ffffffffffffffff01"),
  (
    "TestNatResponse:cu", "122908b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("PunchHoleSent:empty", ""),
  (
    "PunchHoleSent:filled", "0a0400ff8001120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da220022a0d68c3a96c6c6f20e6a18ce99da230b3ffffffffffffffff013a0400ff8001420d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("PunchHoleSent:socket_addr", "0a0400ff8001"),
  ("PunchHoleSent:id", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleSent:relay_server", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleSent:nat_type", "2002"),
  ("PunchHoleSent:version", "2a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleSent:upnp_port", "30b3ffffffffffffffff01"),
  ("PunchHoleSent:socket_addr_v6", "3a0400ff8001"),
  ("PunchHoleSent:webrtc_sdp_answer", "420d68c3a96c6c6f20e6a18ce99da2"),
  ("RegisterPk:empty", ""),
  (
    "RegisterPk:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120400ff80011a0400ff8001220d68c3a96c6c6f20e6a18ce99da22801",
  ),
  ("RegisterPk:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("RegisterPk:uuid", "120400ff8001"),
  ("RegisterPk:pk", "1a0400ff8001"),
  ("RegisterPk:old_id", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("RegisterPk:no_register_device", "2801"),
  ("RegisterPkResponse:empty", ""),
  ("RegisterPkResponse:filled", "080810b3ffffffffffffffff01"),
  ("RegisterPkResponse:result", "0808"),
  ("RegisterPkResponse:keep_alive", "10b3ffffffffffffffff01"),
  ("PunchHoleResponse:empty", ""),
  (
    "PunchHoleResponse:filled", "0a0400ff8001120400ff80011804220d68c3a96c6c6f20e6a18ce99da23a0d68c3a96c6c6f20e6a18ce99da240b3ffffffffffffffff01480150b3ffffffffffffffff015a0400ff8001620d68c3a96c6c6f20e6a18ce99da22802",
  ),
  ("PunchHoleResponse:socket_addr", "0a0400ff8001"),
  ("PunchHoleResponse:pk", "120400ff8001"),
  ("PunchHoleResponse:failure", "1804"),
  ("PunchHoleResponse:relay_server", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleResponse:nat_type", "2802"),
  ("PunchHoleResponse:is_local", "3001"),
  ("PunchHoleResponse:other_failure", "3a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PunchHoleResponse:feedback", "40b3ffffffffffffffff01"),
  ("PunchHoleResponse:is_udp", "4801"),
  ("PunchHoleResponse:upnp_port", "50b3ffffffffffffffff01"),
  ("PunchHoleResponse:socket_addr_v6", "5a0400ff8001"),
  ("PunchHoleResponse:webrtc_sdp_answer", "620d68c3a96c6c6f20e6a18ce99da2"),
  ("ConfigUpdate:empty", ""),
  (
    "ConfigUpdate:filled", "08b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("ConfigUpdate:serial", "08b3ffffffffffffffff01"),
  (
    "ConfigUpdate:rendezvous_servers", "120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("RequestRelay:empty", ""),
  (
    "RequestRelay:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0400ff8001220d68c3a96c6c6f20e6a18ce99da22801320d68c3a96c6c6f20e6a18ce99da23805420d68c3a96c6c6f20e6a18ce99da24a0b08faffffffffffffffff01520f0a0d68c3a96c6c6f20e6a18ce99da25a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("RequestRelay:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("RequestRelay:uuid", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("RequestRelay:socket_addr", "1a0400ff8001"),
  ("RequestRelay:relay_server", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("RequestRelay:secure", "2801"),
  ("RequestRelay:licence_key", "320d68c3a96c6c6f20e6a18ce99da2"),
  ("RequestRelay:conn_type", "3805"),
  ("RequestRelay:token", "420d68c3a96c6c6f20e6a18ce99da2"),
  ("RequestRelay:control_permissions", "4a0b08faffffffffffffffff01"),
  ("RequestRelay:controlled_context", "520f0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("RequestRelay:switch_code", "5a0d68c3a96c6c6f20e6a18ce99da2"),
  ("RelayResponse:empty", ""),
  (
    "RelayResponse:filled", "0a0400ff8001120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2320d68c3a96c6c6f20e6a18ce99da23a0d68c3a96c6c6f20e6a18ce99da248b3ffffffffffffffff01520400ff800158b3ffffffffffffffff01620d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("RelayResponse:socket_addr", "0a0400ff8001"),
  ("RelayResponse:uuid", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("RelayResponse:relay_server", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("RelayResponse:id", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("RelayResponse:pk", "2a0400ff8001"),
  ("RelayResponse:refuse_reason", "320d68c3a96c6c6f20e6a18ce99da2"),
  ("RelayResponse:version", "3a0d68c3a96c6c6f20e6a18ce99da2"),
  ("RelayResponse:feedback", "48b3ffffffffffffffff01"),
  ("RelayResponse:socket_addr_v6", "520400ff8001"),
  ("RelayResponse:upnp_port", "58b3ffffffffffffffff01"),
  ("RelayResponse:webrtc_sdp_answer", "620d68c3a96c6c6f20e6a18ce99da2"),
  ("SoftwareUpdate:empty", ""),
  ("SoftwareUpdate:filled", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("SoftwareUpdate:url", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("FetchLocalAddr:empty", ""),
  (
    "FetchLocalAddr:filled", "0a0400ff8001120d68c3a96c6c6f20e6a18ce99da21a0400ff8001220b08faffffffffffffffff012a0f0a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("FetchLocalAddr:socket_addr", "0a0400ff8001"),
  ("FetchLocalAddr:relay_server", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("FetchLocalAddr:socket_addr_v6", "1a0400ff8001"),
  ("FetchLocalAddr:control_permissions", "220b08faffffffffffffffff01"),
  ("FetchLocalAddr:controlled_context", "2a0f0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("LocalAddr:empty", ""),
  (
    "LocalAddr:filled", "0a0400ff8001120400ff80011a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da2320400ff8001",
  ),
  ("LocalAddr:socket_addr", "0a0400ff8001"),
  ("LocalAddr:local_addr", "120400ff8001"),
  ("LocalAddr:relay_server", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("LocalAddr:id", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("LocalAddr:version", "2a0d68c3a96c6c6f20e6a18ce99da2"),
  ("LocalAddr:socket_addr_v6", "320400ff8001"),
  ("PeerDiscovery:empty", ""),
  (
    "PeerDiscovery:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da2320d68c3a96c6c6f20e6a18ce99da23a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("PeerDiscovery:cmd", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerDiscovery:mac", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerDiscovery:id", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerDiscovery:username", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerDiscovery:hostname", "2a0d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerDiscovery:platform", "320d68c3a96c6c6f20e6a18ce99da2"),
  ("PeerDiscovery:misc", "3a0d68c3a96c6c6f20e6a18ce99da2"),
  ("OnlineRequest:empty", ""),
  (
    "OnlineRequest:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("OnlineRequest:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "OnlineRequest:peers", "120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("OnlineResponse:empty", ""),
  ("OnlineResponse:filled", "0a0400ff8001"),
  ("OnlineResponse:states", "0a0400ff8001"),
  ("KeyExchange:empty", ""),
  ("KeyExchange:filled", "0a0400ff80010a0400ff80011080d0acf30e1a0400ff8001"),
  ("KeyExchange:keys", "0a0400ff80010a0400ff8001"),
  ("KeyExchange:version", "1080d0acf30e"),
  ("KeyExchange:signed_params", "1a0400ff8001"),
  ("KxParams:empty", ""),
  ("KxParams:filled", "0a0400ff80011080d0acf30e"),
  ("KxParams:pk", "0a0400ff8001"),
  ("KxParams:version", "1080d0acf30e"),
  ("HealthCheck:empty", ""),
  ("HealthCheck:filled", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("HealthCheck:token", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("HeaderEntry:empty", ""),
  (
    "HeaderEntry:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("HeaderEntry:name", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("HeaderEntry:value", "120d68c3a96c6c6f20e6a18ce99da2"),
  ("HttpProxyRequest:empty", ""),
  (
    "HttpProxyRequest:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a1e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a1e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2220400ff8001",
  ),
  ("HttpProxyRequest:method", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("HttpProxyRequest:path", "120d68c3a96c6c6f20e6a18ce99da2"),
  (
    "HttpProxyRequest:headers", "1a1e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a1e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("HttpProxyRequest:body", "220400ff8001"),
  ("HttpProxyResponse:empty", ""),
  (
    "HttpProxyResponse:filled", "08b3ffffffffffffffff01121e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2121e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0400ff8001220d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("HttpProxyResponse:status", "08b3ffffffffffffffff01"),
  (
    "HttpProxyResponse:headers", "121e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2121e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("HttpProxyResponse:body", "1a0400ff8001"),
  ("HttpProxyResponse:error", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("IceCandidate:empty", ""),
  (
    "IceCandidate:filled", "0a0d68c3a96c6c6f20e6a18ce99da2120400ff80011a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("IceCandidate:id", "0a0d68c3a96c6c6f20e6a18ce99da2"),
  ("IceCandidate:socket_addr", "120400ff8001"),
  ("IceCandidate:session_key", "1a0d68c3a96c6c6f20e6a18ce99da2"),
  ("IceCandidate:candidate", "220d68c3a96c6c6f20e6a18ce99da2"),
  ("RendezvousMessage:empty", ""),
  (
    "RendezvousMessage:filled", "321a0a0d68c3a96c6c6f20e6a18ce99da210b3ffffffffffffffff01",
  ),
  (
    "RendezvousMessage:register_peer", "321a0a0d68c3a96c6c6f20e6a18ce99da210b3ffffffffffffffff01",
  ),
  ("RendezvousMessage:register_peer_response", "3a021001"),
  (
    "RendezvousMessage:punch_hole_request", "427c0a0d68c3a96c6c6f20e6a18ce99da210021a0d68c3a96c6c6f20e6a18ce99da220052a0d68c3a96c6c6f20e6a18ce99da2320d68c3a96c6c6f20e6a18ce99da238b3ffffffffffffffff01400148b3ffffffffffffffff01520400ff80015a0d68c3a96c6c6f20e6a18ce99da2620d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:punch_hole", "4a620a0400ff8001120d68c3a96c6c6f20e6a18ce99da2180220b3ffffffffffffffff01280130b3ffffffffffffffff013a0400ff8001420b08faffffffffffffffff014a0f0a0d68c3a96c6c6f20e6a18ce99da2520d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:punch_hole_sent", "52550a0400ff8001120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da220022a0d68c3a96c6c6f20e6a18ce99da230b3ffffffffffffffff013a0400ff8001420d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:punch_hole_response", "5a5b0a0400ff8001120400ff80011804220d68c3a96c6c6f20e6a18ce99da23a0d68c3a96c6c6f20e6a18ce99da240b3ffffffffffffffff01480150b3ffffffffffffffff015a0400ff8001620d68c3a96c6c6f20e6a18ce99da22802",
  ),
  (
    "RendezvousMessage:fetch_local_addr", "62390a0400ff8001120d68c3a96c6c6f20e6a18ce99da21a0400ff8001220b08faffffffffffffffff012a0f0a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:local_addr", "6a3f0a0400ff8001120400ff80011a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da2320400ff8001",
  ),
  (
    "RendezvousMessage:configure_update", "722908b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:register_pk", "7a2c0a0d68c3a96c6c6f20e6a18ce99da2120400ff80011a0400ff8001220d68c3a96c6c6f20e6a18ce99da22801",
  ),
  ("RendezvousMessage:register_pk_response", "82010d080810b3ffffffffffffffff01"),
  ("RendezvousMessage:software_update", "8a010f0a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "RendezvousMessage:request_relay", "920182010a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0400ff8001220d68c3a96c6c6f20e6a18ce99da22801320d68c3a96c6c6f20e6a18ce99da23805420d68c3a96c6c6f20e6a18ce99da24a0b08faffffffffffffffff01520f0a0d68c3a96c6c6f20e6a18ce99da25a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:relay_response", "9a017c0a0400ff8001120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2320d68c3a96c6c6f20e6a18ce99da23a0d68c3a96c6c6f20e6a18ce99da248b3ffffffffffffffff01520400ff800158b3ffffffffffffffff01620d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("RendezvousMessage:test_nat_request", "a2010b08b3ffffffffffffffff01"),
  (
    "RendezvousMessage:test_nat_response", "aa013608b3ffffffffffffffff01122908b3ffffffffffffffff01120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:peer_discovery", "b201690a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da22a0d68c3a96c6c6f20e6a18ce99da2320d68c3a96c6c6f20e6a18ce99da23a0d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:online_request", "ba012d0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2",
  ),
  ("RendezvousMessage:online_response", "c201060a0400ff8001"),
  (
    "RendezvousMessage:key_exchange", "ca01180a0400ff80010a0400ff80011080d0acf30e1a0400ff8001",
  ),
  ("RendezvousMessage:hc", "d2010f0a0d68c3a96c6c6f20e6a18ce99da2"),
  (
    "RendezvousMessage:http_proxy_request", "da01640a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a1e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a1e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2220400ff8001",
  ),
  (
    "RendezvousMessage:http_proxy_response", "e2016008b3ffffffffffffffff01121e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da2121e0a0d68c3a96c6c6f20e6a18ce99da2120d68c3a96c6c6f20e6a18ce99da21a0400ff8001220d68c3a96c6c6f20e6a18ce99da2",
  ),
  (
    "RendezvousMessage:ice_candidate", "ea01330a0d68c3a96c6c6f20e6a18ce99da2120400ff80011a0d68c3a96c6c6f20e6a18ce99da2220d68c3a96c6c6f20e6a18ce99da2",
  ),
]

///|
fn round_trip(name : String, bytes : BytesView) -> Bytes raise {
  match name {
    "AudioFormat" => @proto.encode((@proto.decode(bytes) : @proto.AudioFormat))
    "AudioFrame" => @proto.encode((@proto.decode(bytes) : @proto.AudioFrame))
    "Auth2FA" => @proto.encode((@proto.decode(bytes) : @proto.Auth2FA))
    "BackNotification" =>
      @proto.encode((@proto.decode(bytes) : @proto.BackNotification))
    "CaptureDisplays" =>
      @proto.encode((@proto.decode(bytes) : @proto.CaptureDisplays))
    "ChatMessage" => @proto.encode((@proto.decode(bytes) : @proto.ChatMessage))
    "Clipboard" => @proto.encode((@proto.decode(bytes) : @proto.Clipboard))
    "Cliprdr" => @proto.encode((@proto.decode(bytes) : @proto.Cliprdr))
    "CliprdrFile" => @proto.encode((@proto.decode(bytes) : @proto.CliprdrFile))
    "CliprdrFileContentsRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.CliprdrFileContentsRequest))
    "CliprdrFileContentsResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.CliprdrFileContentsResponse))
    "CliprdrFiles" =>
      @proto.encode((@proto.decode(bytes) : @proto.CliprdrFiles))
    "CliprdrFormat" =>
      @proto.encode((@proto.decode(bytes) : @proto.CliprdrFormat))
    "CliprdrMonitorReady" =>
      @proto.encode((@proto.decode(bytes) : @proto.CliprdrMonitorReady))
    "CliprdrServerFormatDataRequest" =>
      @proto.encode(
        (@proto.decode(bytes) : @proto.CliprdrServerFormatDataRequest),
      )
    "CliprdrServerFormatDataResponse" =>
      @proto.encode(
        (@proto.decode(bytes) : @proto.CliprdrServerFormatDataResponse),
      )
    "CliprdrServerFormatList" =>
      @proto.encode((@proto.decode(bytes) : @proto.CliprdrServerFormatList))
    "CliprdrServerFormatListResponse" =>
      @proto.encode(
        (@proto.decode(bytes) : @proto.CliprdrServerFormatListResponse),
      )
    "CliprdrTryEmpty" =>
      @proto.encode((@proto.decode(bytes) : @proto.CliprdrTryEmpty))
    "CloseTerminal" =>
      @proto.encode((@proto.decode(bytes) : @proto.CloseTerminal))
    "CodecAbility" =>
      @proto.encode((@proto.decode(bytes) : @proto.CodecAbility))
    "ConfigUpdate" =>
      @proto.encode((@proto.decode(bytes) : @proto.ConfigUpdate))
    "ControlPermissions" =>
      @proto.encode((@proto.decode(bytes) : @proto.ControlPermissions))
    "ControlledContext" =>
      @proto.encode((@proto.decode(bytes) : @proto.ControlledContext))
    "CursorData" => @proto.encode((@proto.decode(bytes) : @proto.CursorData))
    "CursorPosition" =>
      @proto.encode((@proto.decode(bytes) : @proto.CursorPosition))
    "DisplayInfo" => @proto.encode((@proto.decode(bytes) : @proto.DisplayInfo))
    "DisplayResolution" =>
      @proto.encode((@proto.decode(bytes) : @proto.DisplayResolution))
    "ElevationRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.ElevationRequest))
    "ElevationRequestWithLogon" =>
      @proto.encode((@proto.decode(bytes) : @proto.ElevationRequestWithLogon))
    "EncodedVideoFrame" =>
      @proto.encode((@proto.decode(bytes) : @proto.EncodedVideoFrame))
    "EncodedVideoFrames" =>
      @proto.encode((@proto.decode(bytes) : @proto.EncodedVideoFrames))
    "Features" => @proto.encode((@proto.decode(bytes) : @proto.Features))
    "FetchLocalAddr" =>
      @proto.encode((@proto.decode(bytes) : @proto.FetchLocalAddr))
    "FileAction" => @proto.encode((@proto.decode(bytes) : @proto.FileAction))
    "FileDirCreate" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileDirCreate))
    "FileDirectory" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileDirectory))
    "FileEntry" => @proto.encode((@proto.decode(bytes) : @proto.FileEntry))
    "FileRemoveDir" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileRemoveDir))
    "FileRemoveFile" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileRemoveFile))
    "FileRename" => @proto.encode((@proto.decode(bytes) : @proto.FileRename))
    "FileResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileResponse))
    "FileTransfer" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileTransfer))
    "FileTransferBlock" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileTransferBlock))
    "FileTransferCancel" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileTransferCancel))
    "FileTransferDigest" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileTransferDigest))
    "FileTransferDone" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileTransferDone))
    "FileTransferError" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileTransferError))
    "FileTransferReceiveRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileTransferReceiveRequest))
    "FileTransferSendConfirmRequest" =>
      @proto.encode(
        (@proto.decode(bytes) : @proto.FileTransferSendConfirmRequest),
      )
    "FileTransferSendRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.FileTransferSendRequest))
    "Hash" => @proto.encode((@proto.decode(bytes) : @proto.Hash))
    "HeaderEntry" => @proto.encode((@proto.decode(bytes) : @proto.HeaderEntry))
    "HealthCheck" => @proto.encode((@proto.decode(bytes) : @proto.HealthCheck))
    "HttpProxyRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.HttpProxyRequest))
    "HttpProxyResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.HttpProxyResponse))
    "IceCandidate" =>
      @proto.encode((@proto.decode(bytes) : @proto.IceCandidate))
    "IdPk" => @proto.encode((@proto.decode(bytes) : @proto.IdPk))
    "KeyEvent" => @proto.encode((@proto.decode(bytes) : @proto.KeyEvent))
    "KeyExchange" => @proto.encode((@proto.decode(bytes) : @proto.KeyExchange))
    "KxParams" => @proto.encode((@proto.decode(bytes) : @proto.KxParams))
    "LocalAddr" => @proto.encode((@proto.decode(bytes) : @proto.LocalAddr))
    "LoginRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.LoginRequest))
    "LoginResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.LoginResponse))
    "Message" => @proto.encode((@proto.decode(bytes) : @proto.Message))
    "MessageBox" => @proto.encode((@proto.decode(bytes) : @proto.MessageBox))
    "MessageQuery" =>
      @proto.encode((@proto.decode(bytes) : @proto.MessageQuery))
    "Misc" => @proto.encode((@proto.decode(bytes) : @proto.Misc))
    "MouseEvent" => @proto.encode((@proto.decode(bytes) : @proto.MouseEvent))
    "MultiClipboards" =>
      @proto.encode((@proto.decode(bytes) : @proto.MultiClipboards))
    "OSLogin" => @proto.encode((@proto.decode(bytes) : @proto.OSLogin))
    "OnlineRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.OnlineRequest))
    "OnlineResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.OnlineResponse))
    "OpenTerminal" =>
      @proto.encode((@proto.decode(bytes) : @proto.OpenTerminal))
    "OptionMessage" =>
      @proto.encode((@proto.decode(bytes) : @proto.OptionMessage))
    "PeerDiscovery" =>
      @proto.encode((@proto.decode(bytes) : @proto.PeerDiscovery))
    "PeerInfo" => @proto.encode((@proto.decode(bytes) : @proto.PeerInfo))
    "PermissionInfo" =>
      @proto.encode((@proto.decode(bytes) : @proto.PermissionInfo))
    "PluginFailure" =>
      @proto.encode((@proto.decode(bytes) : @proto.PluginFailure))
    "PluginRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.PluginRequest))
    "PointerDeviceEvent" =>
      @proto.encode((@proto.decode(bytes) : @proto.PointerDeviceEvent))
    "PortForward" => @proto.encode((@proto.decode(bytes) : @proto.PortForward))
    "PortForwardChannel" =>
      @proto.encode((@proto.decode(bytes) : @proto.PortForwardChannel))
    "PortForwardClose" =>
      @proto.encode((@proto.decode(bytes) : @proto.PortForwardClose))
    "PortForwardData" =>
      @proto.encode((@proto.decode(bytes) : @proto.PortForwardData))
    "PortForwardOpen" =>
      @proto.encode((@proto.decode(bytes) : @proto.PortForwardOpen))
    "PortForwardOpened" =>
      @proto.encode((@proto.decode(bytes) : @proto.PortForwardOpened))
    "PortForwardWindowUpdate" =>
      @proto.encode((@proto.decode(bytes) : @proto.PortForwardWindowUpdate))
    "PublicKey" => @proto.encode((@proto.decode(bytes) : @proto.PublicKey))
    "PunchHole" => @proto.encode((@proto.decode(bytes) : @proto.PunchHole))
    "PunchHoleRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.PunchHoleRequest))
    "PunchHoleResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.PunchHoleResponse))
    "PunchHoleSent" =>
      @proto.encode((@proto.decode(bytes) : @proto.PunchHoleSent))
    "RGB" => @proto.encode((@proto.decode(bytes) : @proto.RGB))
    "ReadAllFiles" =>
      @proto.encode((@proto.decode(bytes) : @proto.ReadAllFiles))
    "ReadDir" => @proto.encode((@proto.decode(bytes) : @proto.ReadDir))
    "ReadEmptyDirs" =>
      @proto.encode((@proto.decode(bytes) : @proto.ReadEmptyDirs))
    "ReadEmptyDirsResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.ReadEmptyDirsResponse))
    "RegisterPeer" =>
      @proto.encode((@proto.decode(bytes) : @proto.RegisterPeer))
    "RegisterPeerResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.RegisterPeerResponse))
    "RegisterPk" => @proto.encode((@proto.decode(bytes) : @proto.RegisterPk))
    "RegisterPkResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.RegisterPkResponse))
    "RelayResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.RelayResponse))
    "RendezvousMessage" =>
      @proto.encode((@proto.decode(bytes) : @proto.RendezvousMessage))
    "RequestRelay" =>
      @proto.encode((@proto.decode(bytes) : @proto.RequestRelay))
    "ResizeTerminal" =>
      @proto.encode((@proto.decode(bytes) : @proto.ResizeTerminal))
    "Resolution" => @proto.encode((@proto.decode(bytes) : @proto.Resolution))
    "ScreenshotRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.ScreenshotRequest))
    "ScreenshotResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.ScreenshotResponse))
    "SignedId" => @proto.encode((@proto.decode(bytes) : @proto.SignedId))
    "SoftwareUpdate" =>
      @proto.encode((@proto.decode(bytes) : @proto.SoftwareUpdate))
    "SupportedDecoding" =>
      @proto.encode((@proto.decode(bytes) : @proto.SupportedDecoding))
    "SupportedEncoding" =>
      @proto.encode((@proto.decode(bytes) : @proto.SupportedEncoding))
    "SupportedResolutions" =>
      @proto.encode((@proto.decode(bytes) : @proto.SupportedResolutions))
    "SwitchBack" => @proto.encode((@proto.decode(bytes) : @proto.SwitchBack))
    "SwitchDisplay" =>
      @proto.encode((@proto.decode(bytes) : @proto.SwitchDisplay))
    "SwitchSidesRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.SwitchSidesRequest))
    "SwitchSidesResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.SwitchSidesResponse))
    "Terminal" => @proto.encode((@proto.decode(bytes) : @proto.Terminal))
    "TerminalAction" =>
      @proto.encode((@proto.decode(bytes) : @proto.TerminalAction))
    "TerminalClosed" =>
      @proto.encode((@proto.decode(bytes) : @proto.TerminalClosed))
    "TerminalData" =>
      @proto.encode((@proto.decode(bytes) : @proto.TerminalData))
    "TerminalError" =>
      @proto.encode((@proto.decode(bytes) : @proto.TerminalError))
    "TerminalOpened" =>
      @proto.encode((@proto.decode(bytes) : @proto.TerminalOpened))
    "TerminalResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.TerminalResponse))
    "TestDelay" => @proto.encode((@proto.decode(bytes) : @proto.TestDelay))
    "TestNatRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.TestNatRequest))
    "TestNatResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.TestNatResponse))
    "TogglePrivacyMode" =>
      @proto.encode((@proto.decode(bytes) : @proto.TogglePrivacyMode))
    "ToggleVirtualDisplay" =>
      @proto.encode((@proto.decode(bytes) : @proto.ToggleVirtualDisplay))
    "TouchEvent" => @proto.encode((@proto.decode(bytes) : @proto.TouchEvent))
    "TouchPanEnd" => @proto.encode((@proto.decode(bytes) : @proto.TouchPanEnd))
    "TouchPanStart" =>
      @proto.encode((@proto.decode(bytes) : @proto.TouchPanStart))
    "TouchPanUpdate" =>
      @proto.encode((@proto.decode(bytes) : @proto.TouchPanUpdate))
    "TouchScaleUpdate" =>
      @proto.encode((@proto.decode(bytes) : @proto.TouchScaleUpdate))
    "VideoFrame" => @proto.encode((@proto.decode(bytes) : @proto.VideoFrame))
    "ViewCamera" => @proto.encode((@proto.decode(bytes) : @proto.ViewCamera))
    "VoiceCallRequest" =>
      @proto.encode((@proto.decode(bytes) : @proto.VoiceCallRequest))
    "VoiceCallResponse" =>
      @proto.encode((@proto.decode(bytes) : @proto.VoiceCallResponse))
    "WindowsSession" =>
      @proto.encode((@proto.decode(bytes) : @proto.WindowsSession))
    "WindowsSessions" =>
      @proto.encode((@proto.decode(bytes) : @proto.WindowsSessions))
    "YUV" => @proto.encode((@proto.decode(bytes) : @proto.YUV))
    _ => fail("unknown type \{name}")
  }
}
