import 'package:flutter/material.dart';
import '../models/activity.dart';

/// Semantic Icon & Color Helper for NurtureAI Activities.
///
/// Principles:
/// - Uses standard Flutter Material rounded icons (`Icons.*_rounded`).
/// - Zero extra dependencies.
/// - Calm, minimal, rounded, culturally neutral.
/// - Subtle category tinting that preserves the NurtureAI brand aesthetic
///   (warm ivory, forest green, sage, blush).
class ActivityIconHelper {
  // Category Color Palette (Used subtly as icon-circle background tints and chip accents)
  static const Color moodColor = Color(0xFFE89874);           // Soft terracotta warm accent
  static const Color anxietyColor = Color(0xFF6B9AC4);        // Calm cool blue-grey accent
  static const Color overwhelmColor = Color(0xFFD48B68);      // Warm clay accent
  static const Color sleepColor = Color(0xFF6B728E);          // Muted twilight indigo accent
  static const Color thoughtsColor = Color(0xFF8D7B9D);       // Muted lavender purple accent
  static const Color maternalColor = Color(0xFF9E8B54);       // Warm golden sage accent
  static const Color bondingColor = Color(0xFFE27B80);        // Warm botanical rose pink
  static const Color socialColor = Color(0xFF5E8B63);         // Gentle forest green
  static const Color relationshipsColor = Color(0xFFC77D88);  // Soft berry rose accent
  static const Color physicalColor = Color(0xFF829474);       // Botanical sage green
  static const Color creativeColor = Color(0xFFD99B66);       // Warm terracotta ochre
  static const Color cognitiveColor = Color(0xFF5D8AA8);      // Calm slate blue

  /// Returns the subtle theme accent color for an activity category
  static Color getCategoryColor(ActivityCategory category) {
    switch (category) {
      case ActivityCategory.mood:
        return moodColor;
      case ActivityCategory.anxiety:
        return anxietyColor;
      case ActivityCategory.overwhelm:
        return overwhelmColor;
      case ActivityCategory.sleep:
        return sleepColor;
      case ActivityCategory.thoughts:
        return thoughtsColor;
      case ActivityCategory.maternalConfidence:
        return maternalColor;
      case ActivityCategory.bonding:
        return bondingColor;
      case ActivityCategory.socialSupport:
        return socialColor;
      case ActivityCategory.relationships:
        return relationshipsColor;
      case ActivityCategory.physicalWellbeing:
        return physicalColor;
      case ActivityCategory.creativeExpression:
        return creativeColor;
      case ActivityCategory.cognitiveLearning:
        return cognitiveColor;
    }
  }

  /// Human-friendly display label for category
  static String getCategoryLabel(ActivityCategory category, {bool isUrdu = false}) {
    if (isUrdu) {
      switch (category) {
        case ActivityCategory.mood:
          return 'دل اور موڈ';
        case ActivityCategory.anxiety:
          return 'گھبراہٹ اور بے چینی';
        case ActivityCategory.overwhelm:
          return 'ذہن کا بوجھ';
        case ActivityCategory.sleep:
          return 'نیند اور آرام';
        case ActivityCategory.thoughts:
          return 'الجھی ہوئی سوچیں';
        case ActivityCategory.maternalConfidence:
          return 'ماں کا حوصلہ';
        case ActivityCategory.bonding:
          return 'بچے سے پیار';
        case ActivityCategory.socialSupport:
          return 'اپنوں کا ساتھ';
        case ActivityCategory.relationships:
          return 'گھر اور رشتے';
        case ActivityCategory.physicalWellbeing:
          return 'جسم کا آرام';
        case ActivityCategory.creativeExpression:
          return 'تخلیقی سرگرمیاں';
        case ActivityCategory.cognitiveLearning:
          return 'ذہنی تازگی';
      }
    }
    switch (category) {
      case ActivityCategory.mood:
        return 'Mood';
      case ActivityCategory.anxiety:
        return 'Anxiety';
      case ActivityCategory.overwhelm:
        return 'Overwhelm';
      case ActivityCategory.sleep:
        return 'Sleep';
      case ActivityCategory.thoughts:
        return 'Thoughts';
      case ActivityCategory.maternalConfidence:
        return 'Maternal Confidence';
      case ActivityCategory.bonding:
        return 'Bonding';
      case ActivityCategory.socialSupport:
        return 'Social Support';
      case ActivityCategory.relationships:
        return 'Relationships';
      case ActivityCategory.physicalWellbeing:
        return 'Physical Wellbeing';
      case ActivityCategory.creativeExpression:
        return 'Creative';
      case ActivityCategory.cognitiveLearning:
        return 'Cognitive & Learning';
    }
  }

  /// Maps semantic icon key to native Flutter Material rounded IconData
  static IconData getIconData(String iconName) {
    switch (iconName) {
      case 'sparkle':
      case 'star':
        return Icons.auto_awesome_rounded;
      case 'check_circle':
        return Icons.check_circle_outline_rounded;
      case 'heart_sparkle':
      case 'maternal_heart':
        return Icons.favorite_border_rounded;
      case 'grounding_eye':
      case 'eye':
        return Icons.visibility_outlined;
      case 'breathing_circle':
      case 'breathe':
        return Icons.air_rounded;
      case 'worry_cloud':
      case 'cloud':
        return Icons.cloud_outlined;
      case 'thought_explore':
      case 'magnifier':
        return Icons.search_rounded;
      case 'one_thing':
        return Icons.radio_button_checked_rounded;
      case 'stacked_cards':
        return Icons.view_agenda_outlined;
      case 'timer_leaf':
        return Icons.timer_outlined;
      case 'helping_hand':
        return Icons.handshake_outlined;
      case 'night_moon':
      case 'moon':
        return Icons.nightlight_round;
      case 'moon_cloud':
        return Icons.cloud_queue_rounded;
      case 'wind_down':
        return Icons.nights_stay_outlined;
      case 'closed_eye':
        return Icons.visibility_off_outlined;
      case 'brain_dump_note':
      case 'note':
        return Icons.edit_note_rounded;
      case 'stacked_thoughts':
        return Icons.chat_bubble_outline_rounded;
      case 'tag_thought':
        return Icons.label_outline_rounded;
      case 'motherhood_hands':
        return Icons.volunteer_activism_outlined;
      case 'sunrise':
        return Icons.wb_sunny_outlined;
      case 'learning_book':
        return Icons.menu_book_rounded;
      case 'good_enough':
        return Icons.task_alt_rounded;
      case 'baby_details':
      case 'baby_bonding':
        return Icons.child_care_rounded;
      case 'singing_notes':
      case 'music':
        return Icons.music_note_rounded;
      case 'send_message':
        return Icons.send_rounded;
      case 'find_person':
        return Icons.people_outline_rounded;
      case 'village_groups':
        return Icons.groups_outlined;
      case 'say_need':
      case 'relationship_chat':
        return Icons.chat_outlined;
      case 'specific_ask':
        return Icons.forum_outlined;
      case 'body_checkin':
        return Icons.accessibility_new_rounded;
      case 'movement_leaf':
        return Icons.directions_walk_rounded;
      case 'hydration_drop':
        return Icons.water_drop_outlined;
      case 'five_minutes_cup':
        return Icons.local_cafe_outlined;
      case 'quiet_pause':
        return Icons.self_improvement_rounded;
      default:
        return Icons.spa_outlined;
    }
  }

  /// Renders a beautiful, calm semantic icon in a softly tinted circular container
  static Widget buildSemanticIcon({
    required Activity activity,
    double size = 48,
    double iconSize = 24,
  }) {
    final catColor = getCategoryColor(activity.category);
    final iconData = getIconData(activity.iconName);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: catColor.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(
          color: catColor.withValues(alpha: 0.28),
          width: 1.2,
        ),
      ),
      child: Center(
        child: Icon(
          iconData,
          color: catColor,
          size: iconSize,
        ),
      ),
    );
  }
}
