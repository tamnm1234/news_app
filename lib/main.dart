import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI News RAG App',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late StreamSubscription _intentSub;
  final List<SharedMediaFile> _sharedFiles = [];

  // Danh sách bài báo giả lập
  final List<Map<String, String>> _newsArticles = [
    {"title": "Trí tuệ nhân tạo bùng nổ năm 2026", "url": "https://vnexpress.net", "desc": "Sự phát triển vượt bậc của các mô hình RAG nội địa."},
    {"title": "Lập trình Cross-platform với Flutter", "url": "https://flutter.dev", "desc": "Flutter tiếp tục thống trị mảng phát triển ứng dụng di động."},
  ];

  @override
  void initState() {
    super.initState();

    // Lắng nghe dữ liệu chia sẻ khi app đang chạy ngầm
    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen((value) {
      setState(() {
        _sharedFiles.clear();
        _sharedFiles.addAll(value);
        if (_sharedFiles.isNotEmpty) {
          final sharedData = _sharedFiles.first;
          _showShareDialog("Nhận được dữ liệu chia sẻ (${sharedData.type}): ${sharedData.path}");
        }
      });
    }, onError: (err) => print("Lỗi chia sẻ: $err"));

    // Lắng nghe dữ liệu khi app bị tắt hoàn toàn và khởi động lên từ lệnh Share
    ReceiveSharingIntent.instance.getInitialMedia().then((value) {
      if (value.isNotEmpty) {
        setState(() {
          _sharedFiles.clear();
          _sharedFiles.addAll(value);
          _showShareDialog("Khởi động từ share: ${_sharedFiles.first.path}");
        });
      }
    });
  }

  @override
  void dispose() {
    _intentSub.cancel();
    super.dispose();
  }

  void _showShareDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Dữ liệu được chia sẻ"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Đóng"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tổng Hợp Tin Tức & RAG AI"),
        actions: [
          IconButton(
            icon: const Icon(Icons.psychology),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const RagSearchScreen()));
            },
          )
        ],
      ),
      body: ListView.builder(
        itemCount: _newsArticles.length,
        itemBuilder: (context, index) {
          final article = _newsArticles[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(article["title"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(article["desc"]!),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WebViewScreen(url: article["url"]!, title: article["title"]!),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ------------------- GIAO DIỆN WEBVIEW (ĐÃ SỬA LỖI KIỂM TRA WEB) -------------------
class WebViewScreen extends StatelessWidget {
  final String url;
  final String title;
  const WebViewScreen({super.key, required this.url, required this.title});

  @override
  Widget build(BuildContext context) {
    const isWeb = bool.fromEnvironment('dart.library.js_util');

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: isWeb
          ? Padding(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.language, size: 64, color: Colors.blue),
                    const SizedBox(height: 16),
                    const Text(
                      "WebView nội bộ chỉ hỗ trợ trên thiết bị di động (Android/iOS).",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text("Đường dẫn bài báo: $url", textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          : InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(url)),
              initialSettings: InAppWebViewSettings(javaScriptEnabled: true),
            ),
    );
  }
}

// ------------------- GIAO DIỆN SEARCH FULL-TEXT & RAG -------------------
class RagSearchScreen extends StatefulWidget {
  const RagSearchScreen({super.key});

  @override
  State<RagSearchScreen> createState() => _RagSearchScreenState();
}

class _RagSearchScreenState extends State<RagSearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  String _aiResponse = "";
  bool _isLoading = false;

  Future<void> _searchAndRag(String query) async {
    if (query.trim().isEmpty) return;
    setState(() { _isLoading = true; _aiResponse = ""; });

    try {
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _aiResponse = "Trích xuất dựa trên bài báo mạng năm 2026:\n\n"
            "Dữ liệu tìm kiếm toàn văn (Full-text) tìm thấy bài viết liên quan đến '$query'. "
            "Mô hình RAG tích hợp đã xử lý thành công yêu cầu đọc báo thông minh của bạn.";
      });
    } catch (e) {
      setState(() { _aiResponse = "Lỗi kết nối tới máy chủ AI RAG."; });
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tìm kiếm RAG Toàn Văn")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _queryController,
              decoration: InputDecoration(
                hintText: "Nhập câu hỏi hoặc từ khóa tìm kiếm...",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _searchAndRag(_queryController.text),
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: _searchAndRag,
            ),
            const SizedBox(height: 20),
            _isLoading 
              ? const CircularProgressIndicator()
              : Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _aiResponse.isEmpty ? "Kết quả tổng hợp từ AI RAG sẽ hiển thị ở đây." : _aiResponse,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
