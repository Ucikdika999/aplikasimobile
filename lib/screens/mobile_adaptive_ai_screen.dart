import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../services/nexed_mobile_service.dart';

class _ChatBubble {
  final bool isUser;
  final String text;

  const _ChatBubble({required this.isUser, required this.text});
}

class MobileAdaptiveAiScreen extends StatefulWidget {
  final NexedUser user;
  final VoidCallback onActivityLogged;

  const MobileAdaptiveAiScreen({
    super.key,
    required this.user,
    required this.onActivityLogged,
  });

  @override
  State<MobileAdaptiveAiScreen> createState() => _MobileAdaptiveAiScreenState();
}

class _MobileAdaptiveAiScreenState extends State<MobileAdaptiveAiScreen> {
  static const List<String> _presetTopics = [
    'Pengantar Algoritma & Logika',
    'Struktur Kontrol & Percabangan',
    'Looping & Iterasi',
    'Array & Struktur Data Linear',
    'Fungsi & Rekursi',
  ];

  String _selectedTopic = _presetTopics[2];
  final _promptController = TextEditingController();
  final _scrollController = ScrollController();

  bool _isSending = false;
  bool _isAnalyzing = false;
  String? _adaptiveSummary;
  List<AdaptiveStage> _adaptiveStages = [];

  final List<_ChatBubble> _messages = [
    const _ChatBubble(
      isUser: false,
      text:
          'Halo! Saya Nexed AI Tutor. Pilih topik di atas atau ketik konsep yang ingin kamu pahami—setiap sesi diskusi akan mencatat XP ke akun NexedAI kamu.',
    ),
  ];

  @override
  void dispose() {
    _promptController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? quickPrompt]) async {
    final text = (quickPrompt ?? _promptController.text).trim();
    if (text.isEmpty || _isSending) return;

    if (quickPrompt == null) _promptController.clear();

    setState(() {
      _messages.add(_ChatBubble(isUser: true, text: text));
      _isSending = true;
    });
    _scrollToBottom();

    try {
      final reply = await NexedMobileService.askAiTutor(
        moduleTitle: _selectedTopic,
        message: text,
      );
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatBubble(isUser: false, text: reply));
      });
      widget.onActivityLogged();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatBubble(
            isUser: false,
            text: e.toString().replaceFirst('Exception: ', ''),
          ),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
        _scrollToBottom();
      }
    }
  }

  Future<void> _generateAdaptivePlan() async {
    if (_isAnalyzing) return;
    setState(() => _isAnalyzing = true);
    try {
      final result = await NexedMobileService.analyzeTopic(
        title: _selectedTopic,
        prompt: 'Buatkan alur belajar adaptif ringkas untuk $_selectedTopic.',
      );
      if (!mounted) return;
      setState(() {
        _adaptiveSummary = result.summary;
        _adaptiveStages = result.stages;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Column(
      children: [
        // Top Topic Selector & Adaptive Plan Trigger
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.surface(isDark),
            border: Border(
              bottom: BorderSide(color: AppColors.borderColor(isDark)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Topik Belajar Adaptif',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary(isDark),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _isAnalyzing ? null : _generateAdaptivePlan,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: _isAnalyzing
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded, size: 14),
                    label: Text(
                      _isAnalyzing ? 'Menyusun...' : 'Peta Konsep AI',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _presetTopics.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final topic = _presetTopics[index];
                    final selected = topic == _selectedTopic;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTopic = topic),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.buttonPrimary(isDark)
                              : AppColors.pillBg(isDark),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected
                                ? AppColors.buttonPrimary(isDark)
                                : AppColors.borderColor(isDark),
                          ),
                        ),
                        child: Text(
                          topic,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? AppColors.buttonText(isDark)
                                : AppColors.textPrimary(isDark),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Chat & Adaptive Summary List
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            children: [
              if (_adaptiveSummary != null) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface(isDark),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderColor(isDark)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Peta Belajar: $_selectedTopic',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary(isDark),
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() {
                              _adaptiveSummary = null;
                              _adaptiveStages = [];
                            }),
                            icon: const Icon(Icons.close_rounded, size: 16),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _adaptiveSummary!,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: AppColors.textSecondary(isDark),
                        ),
                      ),
                      if (_adaptiveStages.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ..._adaptiveStages.asMap().entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.pillBg(isDark),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${entry.key + 1}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary(isDark),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.value.title,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary(isDark),
                                        ),
                                      ),
                                      if (entry.value.summary.isNotEmpty)
                                        Text(
                                          entry.value.summary,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary(isDark),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ],

              ..._messages.map((msg) {
                return Align(
                  alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.82,
                    ),
                    decoration: BoxDecoration(
                      color: msg.isUser
                          ? AppColors.buttonPrimary(isDark)
                          : AppColors.surface(isDark),
                      borderRadius: BorderRadius.circular(18),
                      border: msg.isUser
                          ? null
                          : Border.all(color: AppColors.borderColor(isDark)),
                    ),
                    child: Text(
                      msg.text,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: msg.isUser
                            ? AppColors.buttonText(isDark)
                            : AppColors.textPrimary(isDark),
                      ),
                    ),
                  ),
                );
              }),

              if (_isSending)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface(isDark),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderColor(isDark)),
                    ),
                    child: Text(
                      'Nexed AI sedang menyusun penjelasan...',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary(isDark),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Quick Prompts + Input Bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.surface(isDark),
            border: Border(
              top: BorderSide(color: AppColors.borderColor(isDark)),
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 30,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _quickChip(isDark, 'Jelaskan konsep dasar $_selectedTopic'),
                    const SizedBox(width: 8),
                    _quickChip(isDark, 'Beri 1 contoh kasus & solusinya'),
                    const SizedBox(width: 8),
                    _quickChip(isDark, 'Beri 1 soal latihan singkat'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promptController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Tanya konsep atau minta latihan adaptif...',
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 44,
                    width: 44,
                    child: IconButton(
                      onPressed: _isSending ? null : () => _sendMessage(),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.buttonPrimary(isDark),
                        foregroundColor: AppColors.buttonText(isDark),
                        shape: const CircleBorder(),
                      ),
                      icon: const Icon(Icons.arrow_upward_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickChip(bool isDark, String prompt) {
    return GestureDetector(
      onTap: () => _sendMessage(prompt),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.pillBg(isDark),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.borderColor(isDark)),
        ),
        child: Text(
          prompt,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textPrimary(isDark),
          ),
        ),
      ),
    );
  }
}
