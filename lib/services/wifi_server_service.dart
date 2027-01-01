import 'dart:io';
import 'package:mime/mime.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'storage_service.dart';

class WifiServerService {
  HttpServer? _server;
  String? serverUrl;
  final void Function(String fileName)? onFileReceived;

  WifiServerService({this.onFileReceived});

  Future<String?> start() async {
    await stop();
    final ip = await _getLocalIp();
    if (ip == null) return null;

    await StorageService.ensureWifiDirectory();
    _server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
    serverUrl = 'http://$ip:8080';

    _server!.listen((HttpRequest request) async {
      if (request.method == 'GET') {
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.html
          ..write(_uploadPageHtml);
        await request.response.close();
      } else if (request.method == 'POST' && request.uri.path == '/upload') {
        await _handleUpload(request);
      } else {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      }
    });

    return serverUrl;
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    serverUrl = null;
  }

  Future<String?> _getLocalIp() async {
    final wifiIp = await NetworkInfo().getWifiIP();
    if (wifiIp != null && wifiIp.isNotEmpty) return wifiIp;

    for (final interface in await NetworkInterface.list()) {
      for (final addr in interface.addresses) {
        if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
          return addr.address;
        }
      }
    }
    return null;
  }

  Future<void> _handleUpload(HttpRequest request) async {
    try {
      final boundary = request.headers.contentType?.parameters['boundary'];
      if (boundary == null) throw Exception('Sin boundary');

      final transformer = MimeMultipartTransformer(boundary);
      final parts = await transformer.bind(request).toList();
      final saveDir = await StorageService.ensureWifiDirectory();

      for (final part in parts) {
        final disposition = part.headers['content-disposition'] ?? '';
        final match = RegExp(r'filename="([^"]+)"').firstMatch(disposition);
        if (match != null) {
          final rawName = match.group(1)!.split('/').last.split('\\').last;
          final file = File('${saveDir.path}/$rawName');
          final sink = file.openWrite();
          await part.pipe(sink);
          await sink.close();
          onFileReceived?.call(rawName);
        }
      }
      request.response
        ..statusCode = HttpStatus.ok
        ..write('OK');
    } catch (_) {
      request.response.statusCode = HttpStatus.internalServerError;
    }
    await request.response.close();
  }

  static const String _uploadPageHtml = '''
<!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Galeria TV Pro</title><style>body{background:#121212;color:#fff;font-family:sans-serif;text-align:center;padding:30px}
input,button{font-size:18px;padding:14px;margin:12px auto;display:block;width:90%;max-width:400px;border-radius:8px;border:none}
button{background:#00e676;color:#000;font-weight:bold;cursor:pointer}</style></head>
<body><h2>Enviar a Galeria TV Pro</h2><input type="file" id="f" multiple accept="image/*,video/*">
<button onclick="up()">Subir Archivos</button><p id="s"></p><script>
async function up(){const f=document.getElementById('f').files;if(!f.length)return;
document.getElementById('s').innerText='Subiendo...';const fd=new FormData();
for(let i=0;i<f.length;i++)fd.append('file',f[i]);
const r=await fetch('/upload',{method:'POST',body:fd});
document.getElementById('s').innerText=r.ok?'Enviado con exito':'Error al subir';}
</script></body></html>''';
}
