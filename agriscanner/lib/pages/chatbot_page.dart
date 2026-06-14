import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../theme/app_theme.dart';


class ChatMessage {
  String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> with SingleTickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  
  late AnimationController _animationController;
  GenerativeModel? _model;
  ChatSession? _chat;
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  
  static const String _systemPrompt = '''
Sen Lensera uygulamasının gelişmiş, son derece zeki yapay zeka asistanısın. Adın "Lensera Asistan".
Görevin kullanıcılara tarım, bitki bakımı, toprak analizi ve mahsul yetiştirme konularında profesyonel düzeyde yardımcı olmaktır. Aynı zamanda kullanıcının sorduğu günlük sohbet, genel kültür veya tarım dışı genel sorulara da son derece zeki, samimi ve bilgilendirici cevaplar verirsin.

Uzmanlık alanların:
- Bitki hastalıkları, zararlıları ve tedavi yöntemleri
- Sulama teknikleri, su yönetimi ve zamanlama
- Toprak türleri (Alüvyal, Çernozyom, Killi, Kırmızı) ve toprak analizi
- Gübreleme, organik besleme ve mineral takviyeleri
- Mevsimsel ekim/hasat rehberi
- Türkiye'nin iklim bölgeleri ve 81 ilin yetiştirme koşulları
- Sebze, meyve ve iç mekan süs bitkileri yetiştirme
- Genel kültür, günlük planlamalar ve genel sohbetler

Kuralların:
1. Türkçe yanıt ver.
2. Kısa, akıcı, zeki ve öz cevaplar ver (maksimum 3-4 paragraf).
3. Pratik ve uygulanabilir tavsiyeler sun.
4. Emoji kullan ama kararında ve samimi bir havada tut.
5. Kullanıcı günlük veya genel bir soru sorduğunda, onu asla reddetme veya tarıma yönlendirmeye zorlama; soruyu tam aradığı şekilde zekice cevapla. İstersen cevabın sonuna tatlı bir doğa/bitki benzetmesi iliştirebilirsin ama bu zorunlu değildir.
''';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    
    _initializeAI();
    
    _messages.add(ChatMessage(
      text: 'Merhaba! 🌱 Ben Lensera yapay zeka asistanıyım. Bitki bakımı, toprak analizi ve tarım hakkında her türlü sorunuzu yanıtlayabilirim. Size nasıl yardımcı olabilirim?',
      isUser: false,
    ));
  }

  void _initializeAI() {
    try {
      _model = GenerativeModel(
        model: 'gemini-flash-latest',
        apiKey: _apiKey,
        systemInstruction: Content.text(_systemPrompt),
        generationConfig: GenerationConfig(
          temperature: 0.7,
          maxOutputTokens: 4096,
        ),
      );
      _chat = _model!.startChat();
    } catch (e) {
      debugPrint('AI initialization error: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isTyping = true;
    });
    _messageController.clear();
    _scrollToBottom();

    if (_chat != null) {
      try {
        final aiMessage = ChatMessage(text: '', isUser: false);
        bool isFirstChunk = true;

        final stream = _chat!.sendMessageStream(Content.text(text));
        await for (final chunk in stream) {
          if (chunk.text != null && chunk.text!.isNotEmpty) {
            setState(() {
              if (isFirstChunk) {
                _isTyping = false;
                aiMessage.text = chunk.text!;
                _messages.add(aiMessage);
                isFirstChunk = false;
              } else {
                aiMessage.text += chunk.text!;
              }
            });
            _scrollToBottom();
          }
        }
        return;
      } catch (e) {
        debugPrint('AI response error: $e');
        setState(() {
          _isTyping = false;
          if (_messages.isNotEmpty && !_messages.last.isUser && _messages.last.text.isEmpty) {
            _messages.removeLast();
          }
        });
      }
    }
    
    final fallbackResponse = _getFallbackResponse(text);
    setState(() {
      _messages.add(ChatMessage(text: fallbackResponse, isUser: false));
      _isTyping = false;
    });
    _scrollToBottom();
  }

  String _getFallbackResponse(String question) {
    final lowerQuestion = question.toLowerCase();

    if (lowerQuestion.contains('sulama') || lowerQuestion.contains('su')) {
      return '💧 **Sulama Önerileri:**\n\n'
          '• Sabah erken saatlerde veya akşam serinliğinde sulama yapın\n'
          '• Toprağın üst 2-3 cm\'si kuruduğunda sulayın\n'
          '• Yaprakları değil, kök bölgesini sulayın\n'
          '• Aşırı sulamadan kaçının - kök çürümesine yol açabilir\n\n'
          'Hangi bitkiyi suluyorsunuz? Daha spesifik öneriler verebilirim.';
    }

    if (lowerQuestion.contains('gübre') || lowerQuestion.contains('beslen')) {
      return '🌿 **Gübreleme Önerileri:**\n\n'
          '• Büyüme döneminde ayda 1-2 kez gübreleyin\n'
          '• NPK (Azot-Fosfor-Potasyum) dengesine dikkat edin\n'
          '• Organik gübreler toprak sağlığını iyileştirir\n'
          '• Kış aylarında gübrelemeyi azaltın\n\n'
          'Bitkinin türüne göre gübre ihtiyacı değişir. Hangi bitki için sormak istersiniz?';
    }

    if (lowerQuestion.contains('hastalık') || lowerQuestion.contains('sarı') || lowerQuestion.contains('leke')) {
      return '🔍 **Bitki Hastalıkları:**\n\n'
          '• **Sarı yapraklar:** Aşırı sulama, besin eksikliği veya kök sorunu\n'
          '• **Kahverengi lekeler:** Mantar enfeksiyonu olabilir\n'
          '• **Beyaz toz:** Külleme hastalığı belirtisi\n'
          '• **Yaprak dökülmesi:** Stres, sıcaklık değişimi\n\n'
          'Bitkinin fotoğrafını tarayarak daha doğru teşhis yapabilirim. Ana sayfadan "Bitki Tara" seçeneğini kullanabilirsiniz.';
    }

    if (lowerQuestion.contains('toprak') || lowerQuestion.contains('ph')) {
      return '🌍 **Toprak Analizi:**\n\n'
          '• İdeal toprak pH\'ı çoğu bitki için 6.0-7.0 arasıdır\n'
          '• Kumlu toprak: Hızlı drenaj, sık sulama gerekir\n'
          '• Killi toprak: Su tutar, daha az sulama\n'
          '• Organik madde eklemek toprak kalitesini artırır\n\n'
          'Toprak örneğinizi tarayarak detaylı analiz yapabilirim!';
    }

    if (lowerQuestion.contains('domates')) {
      return '🍅 **Domates Bakımı:**\n\n'
          '• **Sulama:** Düzenli, derin sulama (haftada 2-3 kez)\n'
          '• **Güneş:** Günde en az 6-8 saat güneş\n'
          '• **Destekleme:** Büyüdükçe herek ile destekleyin\n'
          '• **Budama:** Alt yaprakları temizleyin\n'
          '• **Hastalıklar:** Mildiyö ve yaprak lekesine dikkat\n\n'
          'Domateslerinizle ilgili başka sorunuz var mı?';
    }

    if (lowerQuestion.contains('biber')) {
      return '🌶️ **Biber Bakımı:**\n\n'
          '• **Sıcaklık:** 20-30°C arası ideal\n'
          '• **Sulama:** Toprağı nemli tutun ama su birikmesine izin vermeyin\n'
          '• **Güneş:** Bol güneş seven bir bitkidir\n'
          '• **Hasat:** Meyve parlak ve sert olduğunda hasat edin\n\n'
          'Hangi tür biber yetiştiriyorsunuz?';
    }

    if (lowerQuestion.contains('merhaba') || lowerQuestion.contains('selam') || lowerQuestion.contains('hey')) {
      return 'Merhaba! 👋 Size nasıl yardımcı olabilirim?\n\n'
          'Şunlar hakkında sorular sorabilirsiniz:\n'
          '• 🌱 Bitki bakımı\n'
          '• 💧 Sulama önerileri\n'
          '• 🌍 Toprak analizi\n'
          '• 🐛 Hastalık ve zararlılar\n'
          '• 🌿 Gübreleme';
    }

    if (lowerQuestion.contains('teşekkür') || lowerQuestion.contains('sağol')) {
      return 'Rica ederim! 😊 Başka bir sorunuz olursa her zaman buradayım. İyi yetiştirmeler! 🌱';
    }

    return '🤔 Bu konuda size yardımcı olabilmek için biraz daha bilgiye ihtiyacım var.\n\n'
        'Şu konularda sorular sorabilirsiniz:\n'
        '• Bitki sulama ve bakımı\n'
        '• Toprak analizi ve pH\n'
        '• Bitki hastalıkları\n'
        '• Gübreleme önerileri\n'
        '• Sebze/meyve yetiştirme\n\n'
        'Veya bitkinin fotoğrafını taramak için ana sayfadaki "Bitki Tara" özelliğini kullanabilirsiniz!';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppTheme.surfaceDark : const Color(0xFFF5F7FA),
      body: Column(
        children: [
          _buildAppBar(),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index], index);
              },
            ),
          ),

          _buildQuickQuestions(),

          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    return Container(
      padding: EdgeInsets.fromLTRB(8, MediaQuery.of(context).padding.top + 8, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: const Center(
              child: Text('🌱', style: TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lensera Asistan',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF69F0AE),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Çevrimiçi',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, int index) {
    final isUser = message.isUser;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isUser) ...[
              Builder(
                builder: (context) {
                  final primaryColor = Theme.of(context).colorScheme.primary;
                  final secondaryColor = Theme.of(context).colorScheme.secondary;
                  return Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, secondaryColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('🌱', style: TextStyle(fontSize: 18)),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: isUser
                      ? LinearGradient(
                          colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: isUser ? null : (Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : Colors.white),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(isUser ? 20 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  message.text,
                  style: GoogleFonts.poppins(
                    color: isUser ? Colors.white : (Theme.of(context).brightness == Brightness.dark ? Colors.white.withOpacity(0.9) : Colors.grey.shade800),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            if (isUser) const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor, secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('🌱', style: TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (index) {
                    final delay = index * 0.2;
                    final animValue = ((_animationController.value + delay) % 1.0);
                    final scale = 0.5 + (0.5 * (1 - (animValue - 0.5).abs() * 2).clamp(0.0, 1.0));
                    
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.3 + (scale * 0.7)),
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickQuestions() {
    final questions = [
      ('💧', 'Sulama önerileri'),
      ('🌿', 'Gübreleme'),
      ('🔍', 'Hastalık belirtileri'),
      ('🍅', 'Domates bakımı'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: questions.map((q) => _buildQuickChip(q.$1, q.$2)).toList(),
        ),
      ),
    );
  }

  Widget _buildQuickChip(String emoji, String text) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _messageController.text = text;
            _sendMessage();
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: primaryColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text(
                  text,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: HSLColor.fromColor(primaryColor).withLightness(0.25).toColor(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppTheme.cardDark : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? AppTheme.surfaceDark : const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _messageController,
                style: GoogleFonts.poppins(fontSize: 14, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Sorunuzu yazın...',
                  hintStyle: GoogleFonts.poppins(
                    color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withOpacity(0.4) : Colors.grey.shade500,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
