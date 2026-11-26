import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/app_language_service.dart';

/// Instant language toggle pill widget per Clinical Protocol
/// Allows mothers to smoothly toggle between English and Urdu (Nastaliq).
class LanguageTogglePill extends StatelessWidget {
  final bool isDarkHeader;

  const LanguageTogglePill({
    super.key,
    this.isDarkHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;

        // Styling based on light / dark background context
        final Color pillBg = isDarkHeader
            ? const Color(0xFF3B6040)
            : const Color(0xFFEEE8DF);
        final Color pillBorder = isDarkHeader
            ? const Color(0xFF5E8B65)
            : const Color(0xFFDDD5C7);
        final Color activeBg = isDarkHeader
            ? const Color(0xFFFAF6EE)
            : const Color(0xFF4A7250);
        final Color activeText = isDarkHeader
            ? const Color(0xFF2C3E2D)
            : Colors.white;
        final Color inactiveText = isDarkHeader
            ? const Color(0xFFF7EEDB).withValues(alpha: 0.7)
            : const Color(0xFF7A827D);

        return GestureDetector(
          onTap: () => AppLanguageService.instance.toggleLanguage(),
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 34,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: pillBorder, width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // English Segment
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: !isUrdu ? activeBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    "EN",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: !isUrdu ? FontWeight.w800 : FontWeight.w600,
                      color: !isUrdu ? activeText : inactiveText,
                    ),
                  ),
                ),

                const SizedBox(width: 2),

                // Urdu Segment
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                    color: isUrdu ? activeBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    "اردو",
                    style: GoogleFonts.notoNastaliqUrdu(
                      fontSize: 11.5,
                      fontWeight: isUrdu ? FontWeight.w800 : FontWeight.w600,
                      color: isUrdu ? activeText : inactiveText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
