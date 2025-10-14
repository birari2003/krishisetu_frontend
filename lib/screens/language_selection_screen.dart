import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:krishisetu/screens/new_auth_screen.dart';

// You will need to import your auth_screen.dart
import 'auth_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  late final FlutterTts _flutterTts;
  bool _isProcessing = false;
  int? _selectedIndex; // To track which card is tapped

  final List<LanguageOption> _languages = [
    LanguageOption(
      language: 'English',
      nativeText: 'Select for English',
      languageCode: 'en-US',
      voiceMessage: 'You have selected English. Welcome!',
    ),
    LanguageOption(
      language: 'हिंदी',
      nativeText: 'हिंदी के लिए चुनें',
      languageCode: 'hi-IN',
      voiceMessage: 'आपने हिंदी का चयन किया है। आपका स्वागत है!',
    ),
    LanguageOption(
      language: 'मराठी',
      nativeText: 'मराठीसाठी निवडा',
      languageCode: 'mr-IN',
      voiceMessage: 'तुम्ही मराठी भाषा निवडली आहे. आपले स्वागत आहे!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    _flutterTts = FlutterTts();
    await _flutterTts.awaitSpeakCompletion(true);
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> _selectLanguage(LanguageOption option, int index) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _selectedIndex = index;
    });
    HapticFeedback.lightImpact();

    // The SnackBar provides auditory confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.volume_up_rounded, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                option.voiceMessage,
                style: GoogleFonts.poppins(fontSize: 15),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF2E7D32), // Darker Green
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );

    try {
      // --- CORE FUNCTIONALITY (UNCHANGED) ---
      await _flutterTts.setLanguage(option.languageCode);
      await _flutterTts.speak(option.voiceMessage);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => NewAuthScreen(selectedLanguage: option.languageCode),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: 600.ms,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error with TTS: $e');
      // Fallback navigation
      await Future.delayed(2.seconds);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => NewAuthScreen(selectedLanguage: option.languageCode),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _selectedIndex = null;
        });
      }
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.green.shade50,
              Colors.teal.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 40),
                _buildLanguageList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Icon(
          Icons.translate_rounded,
          size: 50,
          color: Colors.green.shade700,
        ),
        const SizedBox(height: 20),
        Text(
          'Choose Your Language',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Colors.green.shade900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap to select your preferred language',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.green.shade700,
          ),
        ),
      ],
    ).animate().fade(duration: 600.ms).slideY(begin: -0.2, curve: Curves.easeOutCubic);
  }

  Widget _buildLanguageList() {
    return Column(
      children: List.generate(_languages.length, (index) {
        return _buildLanguageCard(_languages[index], index);
      }).animate(interval: 100.ms).fade(duration: 600.ms).slideY(
        begin: 0.5,
        delay: 200.ms,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  Widget _buildLanguageCard(LanguageOption option, int index) {
    final bool isSelected = _isProcessing && _selectedIndex == index;

    return GestureDetector(
      onTap: () => _selectLanguage(option, index),
      child: AnimatedContainer(
        duration: 300.ms,
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.green.shade600 : Colors.grey.shade200,
            width: isSelected ? 2.0 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? Colors.green.withOpacity(0.15)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 20,
              spreadRadius: 2,
            )
          ],
        ),
        child: Row(
          children: [
            // Icon
            Icon(
              Icons.language_rounded,
              size: 30,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 20),
            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.language,
                    style: GoogleFonts.getFont(
                      option.languageCode == 'en-US' ? 'Poppins' : 'Tiro Devanagari Hindi',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option.nativeText,
                    style: GoogleFonts.getFont(
                      option.languageCode == 'en-US' ? 'Poppins' : 'Tiro Devanagari Hindi',
                      fontSize: 16,
                      color: Colors.green.shade600,
                    ),
                  ),
                ],
              ),
            ),
            // Loading Indicator
            AnimatedSwitcher(
              duration: 200.ms,
              child: isSelected
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Color(0xFF2E7D32),
                      ),
                    )
                  : Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.grey.shade400,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class LanguageOption {
  final String language;
  final String nativeText;
  final String languageCode;
  final String voiceMessage;

  LanguageOption({
    required this.language,
    required this.nativeText,
    required this.languageCode,
    required this.voiceMessage,
  });
}