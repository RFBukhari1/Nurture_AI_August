import '../models/activity.dart';
import 'activities_body_sleep_overwhelm.dart';
import 'activities_bonding_social_care.dart';
import 'activities_creative_cognitive.dart';
import 'activities_emotional_mindfulness.dart';

/// Comprehensive in-memory catalogue of 125 evidence-informed activities.
///
/// Features:
/// - 12 content categories (Explore UI organization).
/// - Multi-domain support personalization signals.
/// - Full bilingual parity (English and natural Urdu).
/// - Discrete step-by-step guidance.
/// - Non-clinical evidence family metadata for academic documentation.
class ActivityCatalogue {
  static final List<Activity> allActivities = [
    // =========================================================================
    // CATEGORY 1: MOOD (3 activities)
    // =========================================================================
    Activity(
      id: 'one_small_thing',
      category: ActivityCategory.mood,
      titleEn: 'One Small Thing',
      titleUr: 'ایک چھوٹی سی خوشی',
      shortDescriptionEn: 'Choose one tiny thing to make the next 10 minutes nicer.',
      shortDescriptionUr: 'اگلے 10 منٹ کو تھوڑا بہتر بنانے کے لیے کوئی ایک چھوٹا سا کام کریں۔',
      fullDescriptionEn:
          'The purpose is not to fix the day or solve everything at once. It is simply to choose one tiny positive action that is possible right now.',
      fullDescriptionUr:
          'اس کا مقصد پورا دن ٹھیک کرنا یا ساری پریشانیاں ختم کرنا نہیں ہے۔ بس ایک چھوٹا سا کام چنیں جو ابھی آرام سے ہو سکے اور آپ کو اچھا لگے۔',
      stepsEn: [
        'Notice how you feel in this moment without judging yourself.',
        'Pick one tiny, simple thing: make a cup of warm tea, open a window for fresh air, wash your face, or play a favorite song.',
        'Do that one thing slowly, allowing yourself to enjoy just those few minutes.',
      ],
      stepsUr: [
        'خود کو کوسے بغیر بس یہ دیکھیں کہ اس وقت آپ کا دل کیسا محسوس کر رہا ہے۔',
        'کوئی ایک چھوٹا اور آسان کام چنیں: گرم چائے کا کپ بنائیں، تازہ ہوا کے لیے کھڑکی کھولیں، منہ ہاتھ دھوئیں، یا کوئی پسندیدہ گانا سنیں۔',
        'یہ چھوٹا سا کام سکون سے کریں اور ان چند لمحوں کو اپنے لیے محسوس کریں۔',
      ],
      domains: ['mood', 'overwhelm'],
      goals: ['lift_mood', 'manage_stress'],
      copingPreferences: ['self_care', 'quiet', 'rest'],
      supportNeeds: ['emotional_comfort', 'time_for_myself'],
      triggers: ['everything_at_once', 'poor_sleep'],
      contextTags: ['first_time_mother', 'household_pressure'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'sparkle',
      evidenceFamily: 'behavioral_activation',
      evidenceNotes: 'Adapted as a brief, non-clinical activity-engagement exercise.',
    ),

    Activity(
      id: 'tiny_win_of_the_day',
      category: ActivityCategory.mood,
      titleEn: 'Tiny Win of the Day',
      titleUr: 'آج کی چھوٹی سی جیت',
      shortDescriptionEn: 'Acknowledge one small thing you managed to do today.',
      shortDescriptionUr: 'آج آپ نے جو بھی ایک چھوٹا سا کام کر لیا، اس پر خود کو شاباش دیں۔',
      fullDescriptionEn:
          'Motherhood is made of invisible effort. Give yourself credit for one small thing: feeding your baby, resting, or getting through a difficult moment.',
      fullDescriptionUr:
          'ماں کی محنت اکثر نظر نہیں آتی۔ آج کے کسی ایک چھوٹے سے کام پر خود کو داد دیں، چاہے بچے کو دودھ پلایا ہو، تھوڑا آرام کیا ہو، یا بس ایک مشکل گھڑی گزار لی ہو۔',
      stepsEn: [
        'Think back gently over today.',
        'Find one small thing you did: comforted baby, drank water, took a breath, or survived a tough hour.',
        'Silently tell yourself: "I did that, and it mattered today."',
      ],
      stepsUr: [
        'آج کے دن کو پیار سے یاد کریں۔',
        'کوئی ایک چھوٹی سی بات ڈھونڈیں جو آپ نے کی: بچے کو چپ کرایا، پانی پیا، گہرا سانس لیا، یا ایک مشکل گھنٹہ گزار لیا۔',
        'دل ہی دل میں خود سے کہیں: "میں نے یہ کیا، اور یہ بڑی بات ہے۔"',
      ],
      domains: ['mood', 'maternal'],
      goals: ['feel_better_about_myself', 'maternal_confidence'],
      copingPreferences: ['self_care', 'baby_time'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['criticism', 'baby_difficulties'],
      contextTags: ['first_time_mother', 'baby_under_1_month'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 3,
      iconName: 'check_circle',
      evidenceFamily: 'self_compassion',
      evidenceNotes: 'Focuses on positive self-acknowledgment and noticing micro-successes.',
    ),

    Activity(
      id: 'something_that_still_matters',
      category: ActivityCategory.mood,
      titleEn: 'Something That Still Matters',
      titleUr: 'جو اب بھی اچھا لگے',
      shortDescriptionEn: 'Reflect on one small thing you still enjoy, even on tough days.',
      shortDescriptionUr: 'کسی ایسی چھوٹی سی بات کو یاد کریں جو مشکل دنوں میں بھی آپ کے دل کو بھاتی ہے۔',
      fullDescriptionEn:
          'Difficult seasons can make us feel disconnected from our pleasures. Reconnecting to one small joy helps maintain your emotional tether.',
      fullDescriptionUr:
          'مشکل وقت میں انسان اپنی پسند اور خوشیوں کو بھول سا جاتا ہے۔ اپنی کسی چھوٹی سی پسندیدہ چیز کو یاد کرنے سے دل کو بہت تسلی ملتی ہے۔',
      stepsEn: [
        'Think of one flavor, sound, memory, or ritual that still brings you a spark of warmth.',
        'Notice that your capacity for warmth is still inside you, even when obscured.',
        'If possible, invite a trace of that joy into your day.',
      ],
      stepsUr: [
        'کسی ایسے ذائقے، آواز، یاد یا عادت کے بارے میں سوچیں جو آپ کے دل کو خوشی دے۔',
        'محسوس کریں کہ خوش ہونے اور اچھا محسوس کرنے کی صلاحیت اب بھی آپ کے اندر موجود ہے۔',
        'اگر ہو سکے تو آج کے دن میں اس چھوٹی سی خوشی کو تھوڑی سی جگہ دیں۔',
      ],
      domains: ['mood'],
      goals: ['lift_mood', 'understand_feelings'],
      copingPreferences: ['creative', 'quiet', 'music'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['being_alone', 'overthinking'],
      contextTags: ['first_time_mother', 'limited_support'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'heart_sparkle',
      evidenceFamily: 'mindfulness',
      evidenceNotes: 'Gentle positive affect re-orientation.',
    ),

    // =========================================================================
    // CATEGORY 2: ANXIETY (4 activities)
    // =========================================================================
    Activity(
      id: 'grounding_54321',
      category: ActivityCategory.anxiety,
      titleEn: '5-4-3-2-1 Grounding',
      titleUr: '5-4-3-2-1 ذہن کو پُرسکون کریں',
      shortDescriptionEn: 'Gently ground your mind using your five senses.',
      shortDescriptionUr: 'اپنے اردگرد کی چیزوں پر دھیان دے کر گھبراہٹ کم کریں۔',
      fullDescriptionEn:
          'When thoughts race or anxiety surges, bringing awareness back to your immediate surroundings helps calm the nervous system.',
      fullDescriptionUr:
          'جب دل گھبرائے یا دماغ میں سوچیں بہت تیز چل رہی ہوں، تو اپنے آس پاس کی چیزوں پر دھیان لانے سے دل اور دماغ کو فوراً سکون ملتا ہے۔',
      stepsEn: [
        'Look around and name 5 things you can see.',
        'Notice 4 things you can physically touch or feel.',
        'Listen closely for 3 distinct sounds around you.',
        'Identify 2 things you can smell right now.',
        'Notice 1 kind thing about yourself in this moment.',
      ],
      stepsUr: [
        'اپنے آس پاس دیکھیں اور 5 ایسی چیزوں کے نام لیں جو آپ کو نظر آ رہی ہیں۔',
        '4 ایسی چیزوں کو چھو کر محسوس کریں جو آپ کے قریب ہیں۔',
        'غور سے 3 مختلف آوازیں سنیں جو اس وقت آ رہی ہیں۔',
        '2 ایسی خوشبوئیں یا مہک محسوس کریں جو ہوا میں موجود ہیں۔',
        'اپنے بارے میں کوئی 1 اچھی اور پیاری بات سوچیں۔',
      ],
      domains: ['anxiety'],
      goals: ['calm_anxiety', 'manage_stress'],
      copingPreferences: ['quiet', 'outside', 'rest'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['overthinking', 'everything_at_once'],
      contextTags: ['baby_sleep_disruption'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH', 'CRITICAL'],
      estimatedMinutes: 5,
      iconName: 'grounding_eye',
      evidenceFamily: 'grounding',
      evidenceNotes: 'Sensory orientation technique for acute distress de-escalation.',
    ),

    Activity(
      id: 'sixty_second_reset',
      category: ActivityCategory.anxiety,
      titleEn: '60-Second Reset',
      titleUr: 'ایک منٹ کا سانس',
      shortDescriptionEn: 'A one-minute calming breath pause.',
      shortDescriptionUr: 'صرف ایک منٹ کے لیے گہرے اور پُرسکون سانس۔',
      fullDescriptionEn:
          'Even sixty seconds of conscious, slow breathing can shift your body out of an urgent fight-or-flight response into a calmer state.',
      fullDescriptionUr:
          'صرف ایک منٹ تک آرام اور دھیان سے گہرے سانس لینے سے بھی جسم کا کھنچاؤ کم ہو جاتا ہے اور دل کو سکون ملتا ہے۔',
      stepsEn: [
        'Drop your shoulders away from your ears and soften your jaw.',
        'Inhale slowly through your nose for 4 counts.',
        'Exhale gently and smoothly through your mouth for 6 counts.',
        'Repeat three times. You are safe in this minute.',
      ],
      stepsUr: [
        'کندھوں کو ڈھیلا چھوڑ دیں اور چہرے کا کھنچاؤ ختم کریں۔',
        'ناک کے ذریعے 4 سیکنڈ تک آہستہ سے سانس اندر کھینچیں۔',
        'منہ کے ذریعے 6 سیکنڈ تک نرمی سے سانس باہر نکالیں۔',
        'یہ عمل تین بار دہرائیں۔ اس لمحے آپ بالکل محفوظ ہیں۔',
      ],
      domains: ['anxiety', 'overwhelm'],
      goals: ['calm_anxiety', 'manage_stress'],
      copingPreferences: ['quiet', 'rest'],
      supportNeeds: ['time_for_myself'],
      triggers: ['baby_difficulties', 'household_work', 'overthinking'],
      contextTags: ['household_pressure', 'baby_under_1_month'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH', 'CRITICAL'],
      estimatedMinutes: 1,
      iconName: 'breathing_circle',
      evidenceFamily: 'breathing',
      evidenceNotes: 'Paced diaphragmatic breathing reset.',
    ),

    Activity(
      id: 'worry_parking',
      category: ActivityCategory.anxiety,
      titleEn: 'Worry Parking',
      titleUr: 'فکر کو سائیڈ پر رکھیں',
      shortDescriptionEn: 'Put one worry down and decide whether it needs attention right now.',
      shortDescriptionUr: 'کسی ایک فکر کو تھوڑی دیر کے لیے سائیڈ پر رکھیں اور دیکھیں کہ کیا ابھی پریشان ہونا ضروری ہے؟',
      fullDescriptionEn:
          'Ask: What is worrying me? Can I do something about it today? If not, you do not have to solve it right now.',
      fullDescriptionUr:
          'خود سے پوچھیں: مجھے کس بات کی فکر ہے؟ کیا میں آج اس کا کچھ کر سکتی ہوں؟ اگر نہیں، تو ابھی اس کا بوجھ اٹھانے کی ضرورت نہیں۔',
      stepsEn: [
        'Identify the specific worry that is loudest right now.',
        'Ask yourself: "Can I take one constructive action on this in the next hour?"',
        'If yes, write down that one small step. If no, imagine gently parking this thought in a safe box until tomorrow.',
      ],
      stepsUr: [
        'اس ایک فکر کو پہچانیں جو اس وقت سب سے زیادہ تنگ کر رہی ہے۔',
        'خود سے پوچھیں: "کیا میں اگلے ایک گھنٹے میں اس کے لیے کچھ کر سکتی ہوں؟"',
        'اگر ہاں، تو وہ چھوٹا سا قدم سوچ لیں۔ اگر نہیں، تو اس فکر کو کل تک کے لیے ایک سائیڈ پر رکھ دیں۔',
      ],
      domains: ['anxiety', 'cognitive'],
      goals: ['calm_anxiety', 'quiet_overthinking'],
      copingPreferences: ['quiet', 'rest'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['overthinking', 'poor_sleep'],
      contextTags: ['baby_sleep_disruption', 'first_time_mother'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 4,
      iconName: 'worry_cloud',
      evidenceFamily: 'cognitive_unloading',
      evidenceNotes: 'Structured worry postponement.',
    ),

    Activity(
      id: 'what_do_i_know_now',
      category: ActivityCategory.anxiety,
      titleEn: 'What Do I Know Right Now?',
      titleUr: 'ابھی سچ کیا ہے؟',
      shortDescriptionEn: 'Separate clear facts from fears and uncertainties.',
      shortDescriptionUr: 'اصل بات کو اپنے ڈر اور وہم سے الگ کریں۔',
      fullDescriptionEn:
          'Anxiety often confuses fears with facts. Writing down what is genuinely known right now brings grounded clarity.',
      fullDescriptionUr:
          'گھبراہٹ میں ہمیں اپنے ڈر ہی سچ لگنے لگتے ہیں۔ جو بات واقعی سچ ہے اسے الگ کر کے دیکھنے سے دل کو قرار آتا ہے۔',
      stepsEn: [
        'Notice the anxious thought running through your mind.',
        'Ask: "What do I actually know for certain right now?"',
        'Ask: "What is a fear or projection that hasn\'t happened yet?"',
        'Anchor your focus strictly on what is known and right here.',
      ],
      stepsUr: [
        'دیکھیں کہ کون سی پریشان کُن سوچ آپ کے ذہن میں چل رہی ہے۔',
        'خود سے پوچھیں: "اس وقت مجھے پکی بات کیا معلوم ہے؟"',
        'پھر پوچھیں: "کون سی بات صرف میرا ڈر ہے جو ابھی ہوا ہی نہیں؟"',
        'اپنا دھیان صرف اس بات پر رکھیں جو اس وقت سچ ہے اور آپ کے سامنے ہے۔',
      ],
      domains: ['anxiety', 'cognitive'],
      goals: ['calm_anxiety', 'understand_feelings', 'quiet_overthinking'],
      copingPreferences: ['quiet', 'creative'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['overthinking', 'baby_difficulties', 'social_media'],
      contextTags: ['first_time_mother'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'thought_explore',
      evidenceFamily: 'cognitive_unloading',
      evidenceNotes: 'Separation of facts from catastrophizing thoughts.',
    ),

    // =========================================================================
    // CATEGORY 3: OVERWHELM (4 activities)
    // =========================================================================
    Activity(
      id: 'one_thing_rule',
      category: ActivityCategory.overwhelm,
      titleEn: 'The One-Thing Rule',
      titleUr: 'بس ایک کام کا اصول',
      shortDescriptionEn: 'If you could only deal with ONE thing right now, what would it be?',
      shortDescriptionUr: 'اگر ابھی آپ کو صرف ایک ہی کام کرنا ہو، تو وہ کیا ہوگا؟',
      fullDescriptionEn:
          'Overwhelm happens when ten different demands compete for your attention. Cut through the noise by choosing just one task to focus on.',
      fullDescriptionUr:
          'جب دس کام ایک ساتھ سر پر آ جائیں تو انسان بوجھل ہو جاتا ہے۔ ساری الجھن چھوڑ کر اس وقت صرف ایک کام چنیں۔',
      stepsEn: [
        'Look at everything competing for your mental energy.',
        'Choose the single task that would bring the most relief if gently addressed.',
        'Mentally grant yourself permission to let all other tasks wait until this one is done.',
      ],
      stepsUr: [
        'ان سارے کاموں پر نظر ڈالیں جو اس وقت آپ کے دماغ پر سوار ہیں۔',
        'صرف وہ ایک کام چنیں جس کے ہو جانے سے آپ کو سب سے زیادہ سکون ملے گا۔',
        'خود کو اجازت دیں کہ باقی سارے کام اس ایک کام کے بعد دیکھے جائیں گے۔',
      ],
      domains: ['overwhelm'],
      goals: ['manage_stress', 'calm_anxiety'],
      copingPreferences: ['quiet', 'rest'],
      supportNeeds: ['practical_help', 'time_for_myself'],
      triggers: ['everything_at_once', 'household_work'],
      contextTags: ['household_pressure', 'living_alone'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 3,
      iconName: 'one_thing',
      evidenceFamily: 'problem_solving',
      evidenceNotes: 'Single-task reduction technique for cognitive overload.',
    ),

    Activity(
      id: 'today_later_not_mine',
      category: ActivityCategory.overwhelm,
      titleEn: 'Today / Later / Not Mine',
      titleUr: 'آج، بعد میں، یا میرا کام نہیں',
      shortDescriptionEn: 'Sort your mental load into three clear boundaries.',
      shortDescriptionUr: 'اپنے ذہن کے بوجھ کو تین آسان حصوں میں بانٹ لیں۔',
      fullDescriptionEn:
          'Not everything on your mind belongs to today, and not everything is your responsibility. Sort tasks into: TODAY, LATER, and NOT MINE.',
      fullDescriptionUr:
          'ہر کام آج کرنے والا نہیں ہوتا، اور نہ ہی ہر ذمہ داری آپ کی اکیلی کی ہے۔ کاموں کو تین حصوں میں الگ الگ کر لیں۔',
      stepsEn: [
        'TODAY: Identify 1-2 truly necessary items for today.',
        'LATER: Place things that can safely wait for tomorrow or next week.',
        'NOT MINE: Identify expectations or responsibilities that belong to someone else.',
      ],
      stepsUr: [
        'آج: صرف 1 یا 2 ایسے کام چنیں جو واقعی آج ہونے ضروری ہیں۔',
        'بعد میں: وہ کام الگ کر دیں جو کل یا اگلے ہفتے بھی آرام سے ہو سکتے ہیں۔',
        'میرا کام نہیں: وہ کام یا باتیں چھوڑ دیں جو دوسروں کی ذمہ داری ہیں۔',
      ],
      domains: ['overwhelm', 'cognitive'],
      goals: ['manage_stress', 'quiet_overthinking'],
      copingPreferences: ['creative', 'quiet'],
      supportNeeds: ['practical_help'],
      triggers: ['everything_at_once', 'household_work', 'family_pressure'],
      contextTags: ['living_with_family', 'household_pressure'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'stacked_cards',
      evidenceFamily: 'cognitive_unloading',
      evidenceNotes: 'Task boundary delineation sorting exercise.',
    ),

    Activity(
      id: 'ten_minute_reset',
      category: ActivityCategory.overwhelm,
      titleEn: '10-Minute Reset',
      titleUr: 'دس منٹ کا بریک',
      shortDescriptionEn: 'A short reset sequence: breathe, hydrate, clear, rest.',
      shortDescriptionUr: 'تازہ دم ہونے کا چھوٹا سا طریقہ: گہرا سانس، پانی، تھوڑی سی جگہ سمیٹنا، اور آرام۔',
      fullDescriptionEn:
          'Take a structured 10-minute micro-break: 1 min breathe, 2 min water, 3 min clear one small space, 4 min sit quietly.',
      fullDescriptionUr:
          'دس منٹ کا آسان سا وقفہ: 1 منٹ گہرے سانس لیں، 2 منٹ پانی پئیں، 3 منٹ کوئی چھوٹی سی جگہ سمیٹیں، اور 4 منٹ خاموشی سے بیٹھیں۔',
      stepsEn: [
        'Minute 1: Close your eyes and take 5 slow, deep breaths.',
        'Minutes 2-3: Drink a full glass of cool or warm water.',
        'Minutes 4-6: Clear one small visible surface (e.g. bed corner or table).',
        'Minutes 7-10: Sit or lie down in total stillness.',
      ],
      stepsUr: [
        'پہلا منٹ: آنکھیں بند کریں اور 5 گہرے سانس لیں۔',
        'دوسرا اور تیسرا منٹ: سکون سے بیٹھ کر ایک پورا گلاس پانی پئیں۔',
        'چوتھے سے چھٹے منٹ تک: اپنے پاس کوئی ایک چھوٹی سی جگہ سمیٹ لیں (جیسے بستر کا کونا یا میز)۔',
        'ساتویں سے دسویں منٹ تک: بالکل خاموشی اور آرام سے بیٹھ جائیں یا لیٹ جائیں۔',
      ],
      domains: ['overwhelm', 'physical'],
      goals: ['manage_stress', 'more_energy'],
      copingPreferences: ['rest', 'self_care'],
      supportNeeds: ['time_for_myself', 'practical_help'],
      triggers: ['everything_at_once', 'household_work'],
      contextTags: ['household_pressure'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 10,
      iconName: 'timer_leaf',
      evidenceFamily: 'behavioral_activation',
      evidenceNotes: 'Structured micro-recovery sequence.',
    ),

    Activity(
      id: 'ask_for_one_small_help',
      category: ActivityCategory.overwhelm,
      titleEn: 'Ask for One Small Help',
      titleUr: 'ایک چھوٹی سی مدد مانگیں',
      shortDescriptionEn: 'Identify one specific request that would make today 10% easier.',
      shortDescriptionUr: 'کوئی ایک ایسا کام سوچیں جس میں مدد مل جائے تو آج کا دن تھوڑا آسان ہو جائے۔',
      fullDescriptionEn:
          'Asking for help is a skill. Choose whether you need practical help, baby holding, food, or quiet, and prepare a gentle request.',
      fullDescriptionUr:
          'مدد مانگنے میں کوئی حرج نہیں۔ یہ دیکھیں کہ اس وقت آپ کو کس چیز کی ضرورت ہے: بچے کو تھوڑی دیر کسی کو پکڑانا، کھانا، یا تھوڑی دیر کی خاموشی۔',
      stepsEn: [
        'Ask yourself: "What would make my burden 10% lighter right now?"',
        'Pick one category: bringing a meal, holding baby for 20 minutes, or running an errand.',
        'Prepare a short, polite message: "Could you please help me with [X] today so I can rest?"',
      ],
      stepsUr: [
        'خود سے پوچھیں: "اس وقت کون سی چھوٹی سی مدد میرا بوجھ ہلکا کر سکتی ہے؟"',
        'ایک بات چنیں: کھانا لا دینا، 20 منٹ کے لیے بچہ سنبھال لینا، یا گھر کا کوئی کام کر دینا۔',
        'ایک سادہ سی بات کہیں یا میسج کریں: "کیا آپ آج اس کام میں میری تھوڑی مدد کر دیں گے تاکہ میں تھوڑا آرام کر لوں؟"',
      ],
      domains: ['overwhelm', 'social'],
      goals: ['manage_stress', 'feel_less_alone'],
      copingPreferences: ['talking'],
      supportNeeds: ['practical_help', 'help_with_baby'],
      triggers: ['everything_at_once', 'household_work', 'baby_difficulties'],
      contextTags: ['limited_support', 'living_with_family'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 4,
      iconName: 'helping_hand',
      evidenceFamily: 'social_support',
      evidenceNotes: 'Specific, actionable support communication assistance.',
    ),

    // =========================================================================
    // CATEGORY 4: SLEEP (4 activities)
    // =========================================================================
    Activity(
      id: 'protect_one_rest_window',
      category: ActivityCategory.sleep,
      titleEn: 'Protect One Rest Window',
      titleUr: 'آرام کا تھوڑا سا وقت نکالیں',
      shortDescriptionEn: 'Plan and protect 20-30 minutes of uninterrupted rest.',
      shortDescriptionUr: 'دن میں 20 سے 30 منٹ اپنے پُرسکون آرام کے لیے الگ رکھیں۔',
      fullDescriptionEn:
          'When night sleep is fragmented, protecting one predictable daytime rest window provides vital nervous system recovery.',
      fullDescriptionUr:
          'جب رات کو بار بار آنکھ کھلتی ہو، تو دن میں تھوڑی دیر کا بے فکر آرام بھی جسم میں نئی جان ڈال دیتا ہے۔',
      stepsEn: [
        'Identify a realistic 20-30 minute window during the day.',
        'Communicate clearly with family/partner to watch baby during this time.',
        'Lie down in a dim, quiet room without looking at your phone.',
      ],
      stepsUr: [
        'دن میں کوئی ایسا وقت دیکھیں جب آپ کو 20 سے 30 منٹ مل سکیں۔',
        'گھر والوں یا اپنے ساتھی کو پہلے سے بتا دیں کہ اس وقت بچے کو وہ سنبھالیں۔',
        'فون کو سائیڈ پر رکھ کر ہلکی روشنی اور خاموش کمرے میں لیٹ جائیں۔',
      ],
      domains: ['sleep', 'social'],
      goals: ['improve_sleep', 'more_energy'],
      copingPreferences: ['rest', 'quiet'],
      supportNeeds: ['practical_help', 'help_with_baby', 'time_for_myself'],
      triggers: ['poor_sleep', 'exhaustion'],
      contextTags: ['baby_sleep_disruption', 'baby_under_1_month'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'night_moon',
      evidenceFamily: 'sleep_support',
      evidenceNotes: 'Protection of dedicated daytime recovery windows.',
    ),

    Activity(
      id: 'bedtime_mind_unload',
      category: ActivityCategory.sleep,
      titleEn: 'Bedtime Mind Unload',
      titleUr: 'سونے سے پہلے ذہن ہلکا کریں',
      shortDescriptionEn: 'Unload racing nighttime thoughts so your head feels lighter.',
      shortDescriptionUr: 'رات کو سونے سے پہلے دماغ میں چلنے والی باتیں کاغذ پر اتار دیں۔',
      fullDescriptionEn:
          'Putting thoughts outside your head onto paper allows your brain to stop holding onto them through the night.',
      fullDescriptionUr:
          'جب ہم دماغ میں چلنے والی باتیں لکھ لیتے ہیں تو ذہن بے فکر ہو جاتا ہے کہ کچھ بھولے گا نہیں، اور یوں نیند آسانی سے آتی ہے۔',
      stepsEn: [
        'Write or type out everything still spinning in your head.',
        'Look at the list and ask: "Does any single item need solving before sunrise?"',
        'If not, tell your mind: "These are saved safely. Now it is time to rest."',
      ],
      stepsUr: [
        'جو بھی باتیں یا کام اس وقت دماغ میں گھوم رہے ہیں، انہیں کاغذ یا فون میں لکھ لیں۔',
        'ان پر نظر ڈالیں اور سوچیں: "کیا ان میں سے کوئی بھی کام ایسا ہے جو صبح ہونے سے پہلے کرنا ضروری ہے؟"',
        'اگر نہیں، تو اپنے دل کو تسلی دیں: "سب لکھ لیا ہے، اب آرام کرنے کا وقت ہے۔"',
      ],
      domains: ['sleep', 'cognitive'],
      goals: ['improve_sleep', 'quiet_overthinking'],
      copingPreferences: ['quiet', 'rest'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['overthinking', 'poor_sleep'],
      contextTags: ['baby_sleep_disruption'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'moon_cloud',
      evidenceFamily: 'cognitive_unloading',
      evidenceNotes: 'Bedtime worry externalization.',
    ),

    Activity(
      id: 'five_minute_wind_down',
      category: ActivityCategory.sleep,
      titleEn: '5-Minute Wind Down',
      titleUr: 'سونے سے پہلے 5 منٹ کا سکون',
      shortDescriptionEn: 'A short calming sequence before attempting to sleep.',
      shortDescriptionUr: 'سونے سے پہلے جسم اور دماغ کو پُرسکون کرنے کا چھوٹا سا طریقہ۔',
      fullDescriptionEn:
          'A predictable 5-minute wind down routine signals to your autonomic nervous system that it is safe to surrender into sleep.',
      fullDescriptionUr:
          'سونے سے پہلے پانچ منٹ کا یہ پُرسکون عمل آپ کے جسم کو بتاتا ہے کہ اب دن بھر کی بھاگ دوڑ ختم ہو چکی ہے اور سونے کا وقت ہے۔',
      stepsEn: [
        'Dim all bright lights and set your phone to silent/do-not-disturb.',
        'Place one hand on your heart and one on your abdomen.',
        'Take five slow breaths, feeling the gentle rise and fall under your hands.',
      ],
      stepsUr: [
        'کمرے کی تیز لائٹیں ہلکی کر دیں اور فون کو سائلنٹ پر لگا دیں۔',
        'ایک ہاتھ اپنے دل پر اور دوسرا پیٹ پر رکھیں۔',
        'پانچ گہرے اور دھیمے سانس لیں، اور اپنے ہاتھوں کے نیچے سانس کی حرکت کو محسوس کریں۔',
      ],
      domains: ['sleep', 'anxiety'],
      goals: ['improve_sleep', 'calm_anxiety'],
      copingPreferences: ['quiet', 'rest', 'music'],
      supportNeeds: ['time_for_myself'],
      triggers: ['poor_sleep', 'overthinking'],
      contextTags: ['baby_sleep_disruption'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'wind_down',
      evidenceFamily: 'sleep_support',
      evidenceNotes: 'Pre-sleep somatic calming.',
    ),

    Activity(
      id: 'rest_counts_too',
      category: ActivityCategory.sleep,
      titleEn: 'Rest Counts Too',
      titleUr: 'صرف لیٹنا بھی آرام ہے',
      shortDescriptionEn: 'Remember that quiet resting restores your body even without sleep.',
      shortDescriptionUr: 'یاد رکھیں کہ اگر نیند نہ بھی آئے، تب بھی آنکھیں بند کر کے لیٹنے سے جسم کو آرام ملتا ہے۔',
      fullDescriptionEn:
          'Lying awake worrying about not sleeping creates secondary anxiety. Resting with closed eyes still restores your cardiovascular and muscular systems.',
      fullDescriptionUr:
          'نیند نہ آنے پر ٹینشن لینے سے بے چینی اور بڑھ جاتی ہے۔ آنکھیں بند کر کے سکون سے لیٹے رہنا بھی آپ کے جسم کی تھکن اتارتا ہے۔',
      stepsEn: [
        'Release the pressure that you "must fall asleep right now."',
        'Close your eyes and allow your muscles to sink into the mattress.',
        'Remind yourself: "Resting my body is deeply restorative on its own."',
      ],
      stepsUr: [
        'اپنے ذہن سے یہ بوجھ اتار دیں کہ "مجھے ابھی فوراً سونا ہی ہے۔"',
        'آنکھیں بند کریں اور اپنے جسم کو بستر پر بالکل ڈھیلا چھوڑ دیں۔',
        'خود سے کہیں: "صرف سکون سے لیٹنا بھی میرے جسم کو طاقت دے رہا ہے۔"',
      ],
      domains: ['sleep', 'mood', 'physical'],
      goals: ['improve_sleep', 'more_energy', 'feel_better_about_myself'],
      copingPreferences: ['rest', 'quiet'],
      supportNeeds: ['time_for_myself'],
      triggers: ['poor_sleep', 'exhaustion'],
      contextTags: ['baby_sleep_disruption'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 6,
      iconName: 'closed_eye',
      evidenceFamily: 'sleep_support',
      evidenceNotes: 'Psychoeducational cognitive reframing around non-sleep restorative rest.',
    ),

    // =========================================================================
    // CATEGORY 5: THOUGHTS (3 activities)
    // =========================================================================
    Activity(
      id: 'brain_dump',
      category: ActivityCategory.thoughts,
      titleEn: 'Brain Dump',
      titleUr: 'جو دل میں ہے لکھ دیں',
      shortDescriptionEn: 'Put everything on your mind here. It does not have to make sense.',
      shortDescriptionUr: 'جو کچھ بھی دماغ میں چل رہا ہے کاغذ پر نکال دیں، ترتیب کی کوئی فکر نہ کریں۔',
      fullDescriptionEn:
          'Clear out mental clutter by writing continuously for 5 minutes without editing, judging, or organizing your thoughts.',
      fullDescriptionUr:
          'پانچ منٹ تک بغیر رُکے اور بغیر سوچے جو بھی ذہن میں آ رہا ہے لکھتی جائیں تاکہ دماغ کا بوجھ ہلکا ہو سکے۔',
      stepsEn: [
        'Grab a piece of paper or open a blank note.',
        'Write continuously for 3-5 minutes whatever pops into your mind.',
        'Do not worry about neatness, spelling, or logic. Just empty the cup.',
      ],
      stepsUr: [
        'ایک کاغذ اور پین لیں یا فون میں نوٹس کھول لیں۔',
        '3 سے 5 منٹ تک جو بھی بات ذہن میں آئے، بس لکھتی جائیں۔',
        'لفظوں یا ترتیب کی پرواہ بالکل نہ کریں، بس اپنا ذہن ہلکا کریں۔',
      ],
      domains: ['cognitive', 'overwhelm'],
      goals: ['quiet_overthinking', 'manage_stress'],
      copingPreferences: ['creative', 'quiet'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['overthinking', 'everything_at_once'],
      contextTags: ['household_pressure'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 7,
      iconName: 'brain_dump_note',
      evidenceFamily: 'cognitive_unloading',
      evidenceNotes: 'Unstructured cognitive externalization.',
    ),

    Activity(
      id: 'one_thought_at_a_time',
      category: ActivityCategory.thoughts,
      titleEn: 'One Thought at a Time',
      titleUr: 'ایک وقت میں ایک سوچ',
      shortDescriptionEn: 'Isolate and examine thoughts one by one rather than all together.',
      shortDescriptionUr: 'ساری سوچوں میں الجھنے کے بجائے ایک وقت میں صرف ایک بات پر غور کریں۔',
      fullDescriptionEn:
          'When thoughts arrive in a tangled swarm, gently isolate one single thought and inspect it with calm curiosity.',
      fullDescriptionUr:
          'جب بہت ساری سوچیں ایک ساتھ دماغ کو گھیر لیں، تو ان میں سے صرف ایک سوچ کو الگ کریں اور آرام سے اسے دیکھیں۔',
      stepsEn: [
        'Notice the cluster of thoughts currently buzzing in your head.',
        'Gently pluck just ONE thought out of the swarm.',
        'Look at it as if reading a sentence in a book: "I am having the thought that..."',
      ],
      stepsUr: [
        'دیکھیں کہ اس وقت دماغ میں کتنی ساری باتیں ایک ساتھ چل رہی ہیں۔',
        'ان سب میں سے صرف ایک سوچ کو الگ کر لیں۔',
        'اب اس سوچ کو دور سے ایسے دیکھیں جیسے کوئی عام بات ہو: "میرے ذہن میں یہ خیال آ رہا ہے کہ..."',
      ],
      domains: ['cognitive', 'anxiety'],
      goals: ['quiet_overthinking', 'calm_anxiety'],
      copingPreferences: ['quiet'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['overthinking', 'social_media'],
      contextTags: ['first_time_mother'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'stacked_thoughts',
      evidenceFamily: 'mindfulness',
      evidenceNotes: 'Decentering exercise isolating individual cognitions.',
    ),

    Activity(
      id: 'name_the_thought',
      category: ActivityCategory.thoughts,
      titleEn: 'Name the Thought',
      titleUr: 'اپنی سوچ کو نام دیں',
      shortDescriptionEn: 'Label thoughts as worry, planning, self-criticism, or uncertainty.',
      shortDescriptionUr: 'دیکھیں کہ یہ سوچ کیا ہے: کوئی فکر ہے، کام کی پلاننگ ہے، خود کو کوسنا ہے، یا بس وہم؟',
      fullDescriptionEn:
          'Labeling your thoughts helps create healthy psychological distance so you observe thoughts rather than becoming them.',
      fullDescriptionUr:
          'جب ہم اپنی سوچ کو پہچان کر اسے ایک نام دے دیتے ہیں، تو اس کا اثر اور بوجھ خود بخود کم ہو جاتا ہے۔',
      stepsEn: [
        'Notice a thought that feels heavy or distressing.',
        'Choose a gentle label: "Worry", "Planning", "Self-criticism", or "Uncertainty".',
        'Say to yourself: "Ah, that is just self-criticism talking. I don\'t have to believe it."',
      ],
      stepsUr: [
        'اس سوچ پر دھیان دیں جو آپ کا دل بھاری کر رہی ہے۔',
        'اسے کوئی سادہ سا نام دیں: "فکر"، "پلاننگ"، "خود کو ٹوکنا"، یا "بے یقینی"۔',
        'پھر خود سے کہیں: "اچھا، یہ تو بس میرا ڈر بول رہا ہے، مجھے ہر سوچ کو سچ ماننے کی ضرورت نہیں۔"',
      ],
      domains: ['cognitive', 'anxiety'],
      goals: ['quiet_overthinking', 'understand_feelings'],
      copingPreferences: ['quiet', 'creative'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['overthinking', 'criticism'],
      contextTags: ['first_time_mother'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'tag_thought',
      evidenceFamily: 'cognitive_unloading',
      evidenceNotes: 'Metacognitive cognitive labeling and defusion.',
    ),

    // =========================================================================
    // CATEGORY 6: MATERNAL CONFIDENCE (4 activities)
    // =========================================================================
    Activity(
      id: 'tiny_motherhood_win',
      category: ActivityCategory.maternalConfidence,
      titleEn: 'Tiny Motherhood Win',
      titleUr: 'ماں کے طور پر چھوٹی سی جیت',
      shortDescriptionEn: 'What did you do for your baby today that mattered?',
      shortDescriptionUr: 'آج آپ نے اپنے بچے کے لیے ایسا کیا کیا جس سے اسے سکون ملا؟',
      fullDescriptionEn:
          'So much of motherhood is quiet, invisible labor. Name one thing you provided for your baby today with care.',
      fullDescriptionUr:
          'ماں جو دن رات کرتی ہے وہ اکثر کسی کو نظر نہیں آتا۔ آج کا کوئی ایک چھوٹا سا کام یاد کریں جو آپ نے اپنے بچے کے لیے پیار سے کیا۔',
      stepsEn: [
        'Think of one moment today with your baby.',
        'Did you hold them, change them, speak gently, feed them, or check their warmth?',
        'Recognize that this care is the foundation of their world.',
      ],
      stepsUr: [
        'آج اپنے بچے کے ساتھ گزرے کسی ایک لمحے کو یاد کریں۔',
        'کیا آپ نے اسے گود میں اٹھایا، کپڑے بدلے، پیار سے بات کی، دودھ پلایا، یا اس کا کمبل ٹھیک کیا؟',
        'یاد رکھیں کہ آپ کا یہی چھوٹا سا خیال آپ کے بچے کی پوری دنیا ہے۔',
      ],
      domains: ['maternal', 'mood'],
      goals: ['maternal_confidence', 'feel_better_about_myself'],
      copingPreferences: ['self_care', 'baby_time'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['criticism', 'baby_difficulties'],
      contextTags: ['first_time_mother', 'baby_under_1_month'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 3,
      iconName: 'motherhood_hands',
      evidenceFamily: 'self_compassion',
      evidenceNotes: 'Parenting micro-efficacy reinforcement.',
    ),

    Activity(
      id: 'what_worked_today',
      category: ActivityCategory.maternalConfidence,
      titleEn: 'What Worked Today?',
      titleUr: 'آج کیا اچھا رہا؟',
      shortDescriptionEn: 'Identify one small thing that went a little smoother today.',
      shortDescriptionUr: 'کوئی ایک ایسی بات یاد کریں جو آج تھوڑی آسانی سے ہو گئی۔',
      fullDescriptionEn:
          'When fatigue sets in, the mind naturally magnifies what went wrong. Intentionally noting what worked builds balanced perspective.',
      fullDescriptionUr:
          'تھکن میں ہمیں صرف وہی باتیں یاد رہتی ہیں جو ٹھیک نہیں ہوئیں۔ جو کام آج آسانی سے ہو گیا اسے یاد کرنے سے دل میں حوصلہ آتا ہے۔',
      stepsEn: [
        'Scan today not for perfection, but for small moments of ease.',
        'Did a feeding go well? Did baby nap for 20 minutes? Did someone smile?',
        'Notice that good moments exist alongside the hard ones.',
      ],
      stepsUr: [
        'آج کے دن میں کسی پرفیکٹ چیز کے بجائے کوئی چھوٹا سا آسان لمحہ ڈھونڈیں۔',
        'کیا بچے نے آرام سے دودھ پیا؟ کیا وہ 20 منٹ سکون سے سویا؟ یا کوئی مسکرایا؟',
        'دیکھیں کہ مشکل لمحوں کے ساتھ ساتھ اچھے لمحے بھی موجود ہیں۔',
      ],
      domains: ['maternal'],
      goals: ['maternal_confidence', 'manage_stress'],
      copingPreferences: ['baby_time', 'self_care'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['baby_difficulties'],
      contextTags: ['first_time_mother', 'baby_1_to_3_months'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 4,
      iconName: 'sunrise',
      evidenceFamily: 'parenting_support',
      evidenceNotes: 'Positive parenting memory retrieval.',
    ),

    Activity(
      id: 'i_am_learning',
      category: ActivityCategory.maternalConfidence,
      titleEn: 'I Am Learning',
      titleUr: 'میں ابھی سیکھ رہی ہوں',
      shortDescriptionEn: 'Reflect on what you learned and what you are still learning.',
      shortDescriptionUr: 'سوچیں کہ آپ نے کیا نیا سیکھا اور کیا سیکھنا ابھی باقی ہے۔',
      fullDescriptionEn:
          'Motherhood is an ongoing apprenticeship. You and your baby are learning about each other one day at a time.',
      fullDescriptionUr:
          'ماں بننا کوئی ایسی چیز نہیں جو پہلے دن سے آتی ہو۔ آپ اور آپ کا بچہ ہر روز ایک دوسرے کو تھوڑا تھوڑا سمجھ رہے ہیں۔',
      stepsEn: [
        'Complete this sentence: "Something I learned about my baby is..."',
        'Complete this sentence: "Something I am still learning is..."',
        'Affirm: "It is completely normal that I do not know everything right away."',
      ],
      stepsUr: [
        'دل میں یہ بات پوری کریں: "اپنے بچے کے بارے میں ایک نئی بات جو مجھے سمجھ آئی وہ یہ ہے کہ..."',
        'پھر یہ بات پوری کریں: "ایک بات جو میں ابھی آہستہ آہستہ سیکھ رہی ہوں وہ یہ ہے کہ..."',
        'خود کو پیار سے بتائیں: "شروع میں سب کچھ نہ آنا بالکل نارمل بات ہے۔"',
      ],
      domains: ['maternal'],
      goals: ['maternal_confidence', 'understand_feelings'],
      copingPreferences: ['self_care', 'creative'],
      supportNeeds: ['emotional_comfort', 'professional_guidance'],
      triggers: ['criticism', 'baby_difficulties'],
      contextTags: ['first_time_mother'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'learning_book',
      evidenceFamily: 'self_compassion',
      evidenceNotes: 'Growth mindset reframing for maternal adjustment.',
    ),

    Activity(
      id: 'good_enough_for_today',
      category: ActivityCategory.maternalConfidence,
      titleEn: 'Good Enough for Today',
      titleUr: 'آج کے لیے اتنا ہی کافی ہے',
      shortDescriptionEn: 'Release perfection and embrace what "good enough" looks like.',
      shortDescriptionUr: 'ہر کام پرفیکٹ کرنے کا بوجھ اتاریں، جتنا ہو سکا وہی کافی ہے۔',
      fullDescriptionEn:
          'You do not have to be a flawless mother today. Being a loving, responsive, good-enough mother is more than enough.',
      fullDescriptionUr:
          'آپ کو ہر چیز میں پرفیکٹ ماں بننے کی ضرورت نہیں۔ اپنے بچے سے پیار کرنے والی اور اس کا خیال رکھنے والی ماں ہونا ہی سب سے بڑی بات ہے۔',
      stepsEn: [
        'Notice any unrealistic expectations weighing on you today.',
        'Ask: "Are my baby and I safe right now? Have basic needs been met?"',
        'Give yourself permission to let the rest go for tonight.',
      ],
      stepsUr: [
        'ان بڑی بڑی توقعات کو پہچانیں جو آج آپ کو بلاوجہ تھکا رہی ہیں۔',
        'خود سے پوچھیں: "کیا اس وقت میں اور میرا بچہ ٹھیک ہیں؟ کیا ضروری کام ہو گئے ہیں؟"',
        'اگر ہاں، تو باقی سارے کاموں کو آج رات کے لیے چھوڑ دیں۔',
      ],
      domains: ['maternal', 'overwhelm'],
      goals: ['maternal_confidence', 'manage_stress'],
      copingPreferences: ['rest', 'quiet'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['criticism', 'household_work', 'everything_at_once'],
      contextTags: ['household_pressure'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 4,
      iconName: 'good_enough',
      evidenceFamily: 'self_compassion',
      evidenceNotes: 'Winnicottian good-enough parenting validation.',
    ),

    // =========================================================================
    // CATEGORY 7: BONDING (3 activities)
    // =========================================================================
    Activity(
      id: 'notice_one_thing',
      category: ActivityCategory.bonding,
      titleEn: 'Notice One Thing',
      titleUr: 'بچے کی ایک پیاری بات دیکھیں',
      shortDescriptionEn: 'Spend a quiet moment noticing one small detail about your baby.',
      shortDescriptionUr: 'بغیر کسی جلدی کے، اپنے بچے کی کسی ایک چھوٹی سی پیاری بات کو غور سے دیکھیں۔',
      fullDescriptionEn:
          'You do not need to force a wave of overwhelming emotion. Simply observing your baby with quiet curiosity fosters genuine connection.',
      fullDescriptionUr:
          'ضروری نہیں کہ ہر وقت کوئی بہت گہرا جذبہ محسوس ہو۔ بس آرام اور پیار سے اپنے بچے کو دیکھنا ہی آپ دونوں کا رشتہ مضبوط بناتا ہے۔',
      stepsEn: [
        'Look at your baby while they are resting or playing.',
        'Notice one specific physical detail: their eyelashes, their fingernails, or the rhythm of their breathing.',
        'Let your mind rest gently on that detail for one quiet minute.',
      ],
      stepsUr: [
        'جب آپ کا بچہ سو رہا ہو یا کھیل رہا ہو تو اسے پیار سے دیکھیں۔',
        'اس کی کسی ایک چھوٹی سی چیز پر غور کریں: اس کی پلکیں، ننھی سی انگلیاں، یا اس کے سانس لینے کا انداز۔',
        'ایک منٹ کے لیے بس اسی پیاری سی چیز کو دیکھتی رہیں۔',
      ],
      domains: ['bonding'],
      goals: ['bond_with_baby', 'feel_better_about_myself'],
      copingPreferences: ['baby_time', 'quiet'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['baby_difficulties', 'being_alone'],
      contextTags: ['baby_under_1_month', 'baby_1_to_3_months'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 3,
      iconName: 'baby_eye',
      evidenceFamily: 'mindfulness',
      evidenceNotes: 'Non-judgmental present-moment baby awareness without pressure.',
    ),

    Activity(
      id: 'babys_little_details',
      category: ActivityCategory.bonding,
      titleEn: 'Baby\'s Little Details',
      titleUr: 'بچے کی چھوٹی چھوٹی یادیں',
      shortDescriptionEn: 'Cherish something you noticed, something they did, or something to remember.',
      shortDescriptionUr: 'بچے کی کوئی پیاری سی حرکت، مسکراہٹ یا عادت اپنے دل میں بسا لیں۔',
      fullDescriptionEn:
          'Children grow quickly. Preserving one tiny observation in your heart creates a positive, affectionate memory anchor.',
      fullDescriptionUr:
          'بچے بہت جلدی بڑے ہو جاتے ہیں۔ ان دنوں کی کوئی ایک چھوٹی سی پیاری بات یاد رکھنے سے دل کو بڑا سکون ملتا ہے۔',
      stepsEn: [
        'Think of a sound, expression, or movement your baby made recently.',
        'Acknowledge how unique this fleeting stage of life is.',
        'Hold that gentle memory in your mind with a soft breath.',
      ],
      stepsUr: [
        'بچے کی کوئی حالیہ آواز، منہ بنانا، یا کوئی پیاری سی حرکت یاد کریں۔',
        'سوچیں کہ یہ ننھے منے دن کتنے خاص ہیں جو جلدی گزر جاتے ہیں۔',
        'ایک گہرا سانس لیں اور اس میٹھی یاد کو اپنے دل میں محسوس کریں۔',
      ],
      domains: ['bonding'],
      goals: ['bond_with_baby'],
      copingPreferences: ['baby_time', 'creative'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['baby_difficulties'],
      contextTags: ['baby_under_1_month', 'baby_1_to_3_months'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 4,
      iconName: 'baby_details',
      evidenceFamily: 'parenting_support',
      evidenceNotes: 'Appreciative observation of infant micro-features.',
    ),

    Activity(
      id: 'sing_together',
      category: ActivityCategory.bonding,
      titleEn: 'Sing Together',
      titleUr: 'بچے کے ساتھ گنگنائیں',
      shortDescriptionEn: 'Hum, sing, or speak softly to soothe both yourself and your baby.',
      shortDescriptionUr: 'اپنے اور بچے کے سکون کے لیے ہلکی آواز میں کچھ گنگنائیں یا پیار سے بات کریں۔',
      fullDescriptionEn:
          'Your voice is the most familiar, calming melody your baby knows. Singing or humming activates your own vagal nerve, calming you both.',
      fullDescriptionUr:
          'آپ کے بچے کے لیے آپ کی آواز سے زیادہ پُرسکون چیز دنیا میں کوئی نہیں۔ دھیمی آواز میں گنگنانے یا بولنے سے آپ دونوں کو سکون ملتا ہے۔',
      stepsEn: [
        'Hold your baby close or sit near them.',
        'Hum a gentle lullaby, recite a soft prayer, or whisper warm words.',
        'Feel the soothing vibration in your own chest as you speak.',
      ],
      stepsUr: [
        'اپنے بچے کو گود میں لیں یا اس کے پاس بیٹھیں۔',
        'کوئی لوری، دعا، یا پیار بھری باتیں ہلکی آواز میں پڑھیں یا گنگنائیں۔',
        'اپنی آواز سے اپنے سینے میں اترنے والے سکون کو بھی محسوس کریں۔',
      ],
      domains: ['bonding'],
      goals: ['bond_with_baby', 'lift_mood'],
      copingPreferences: ['music', 'baby_time'],
      supportNeeds: ['emotional_comfort'],
      triggers: ['baby_difficulties', 'being_alone'],
      contextTags: ['baby_under_1_month', 'baby_1_to_3_months'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 4,
      iconName: 'singing_notes',
      evidenceFamily: 'parenting_support',
      evidenceNotes: 'Vocal co-regulation between mother and infant.',
    ),

    // =========================================================================
    // CATEGORY 8: SOCIAL SUPPORT (3 activities)
    // =========================================================================
    Activity(
      id: 'send_one_message',
      category: ActivityCategory.socialSupport,
      titleEn: 'Send One Message',
      titleUr: 'کسی اپنے کو ایک میسج کریں',
      shortDescriptionEn: 'Reach out to one trusted person with a simple, low-pressure message.',
      shortDescriptionUr: 'اپنے کسی قریبی انسان کو ایک چھوٹا اور سادہ سا میسج بھیجیں۔',
      fullDescriptionEn:
          'Isolation makes struggles feel heavier. You do not need to explain everything; a simple greeting breaks the feeling of being alone.',
      fullDescriptionUr:
          'اکیلے رہنے سے پریشانیاں اور بڑی لگنے لگتی ہیں۔ لمبی بات بتانا ضروری نہیں، بس حال چال کا ایک چھوٹا سا میسج بھی اکیلا پن دور کر دیتا ہے۔',
      stepsEn: [
        'Think of one friend, sister, or family member who makes you feel safe.',
        'Send a simple text: "Thinking of you today, hoping you are well."',
        'Know that taking that step connects you to the wider world.',
      ],
      stepsUr: [
        'کسی ایسی سہیلی، بہن یا گھر کے فرد کا سوچیں جس سے بات کر کے اچھا لگتا ہو۔',
        'انہیں ایک چھوٹا سا میسج بھیجیں: "آج آپ کا خیال آیا، امید ہے آپ ٹھیک ہوں گی۔"',
        'محسوس کریں کہ اس چھوٹے سے رابطے سے بھی دل ہلکا ہوتا ہے۔',
      ],
      domains: ['social'],
      goals: ['feel_less_alone', 'manage_stress'],
      copingPreferences: ['talking'],
      supportNeeds: ['someone_to_listen', 'emotional_comfort'],
      triggers: ['being_alone', 'criticism'],
      contextTags: ['limited_support', 'living_alone'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 3,
      iconName: 'send_message',
      evidenceFamily: 'social_support',
      evidenceNotes: 'Low-friction outreach activation.',
    ),

    Activity(
      id: 'find_your_person',
      category: ActivityCategory.socialSupport,
      titleEn: 'Find Your Person',
      titleUr: 'اپنے مددگار لوگوں کو پہچانیں',
      shortDescriptionEn: 'Map out the people in your life you can safely lean on.',
      shortDescriptionUr: 'اپنے آس پاس ان لوگوں کو ذہن میں لائیں جن سے آپ بے جھجھک مدد یا سہارا لے سکتی ہیں۔',
      fullDescriptionEn:
          'Support comes in many forms: listeners, helpers, advisors, and comforters. Identifying who fulfills each role brings clarity.',
      fullDescriptionUr:
          'ہر انسان الگ طرح سے ساتھ دیتا ہے: کوئی بات غور سے سنتا ہے، کوئی کام میں ہاتھ بٹاتا ہے، اور کوئی اچھی صلاح دیتا ہے۔',
      stepsEn: [
        'Think of someone who is good at listening without giving unwanted advice.',
        'Think of someone who is reliable for practical tasks.',
        'Save their names mentally as your personal support anchors.',
      ],
      stepsUr: [
        'کسی ایسے انسان کا سوچیں جو نصیحت کیے بغیر بس آپ کی بات پیار سے سن لے۔',
        'پھر کسی ایسے انسان کا سوچیں جو گھر یا بچے کے کام میں ہاتھ بٹا سکے۔',
        'ان لوگوں کے نام ذہن میں رکھیں تاکہ جب ضرورت پڑے تو آپ ان سے کہہ سکیں۔',
      ],
      domains: ['social'],
      goals: ['feel_less_alone', 'understand_feelings'],
      copingPreferences: ['talking'],
      supportNeeds: ['someone_to_listen', 'practical_help'],
      triggers: ['being_alone', 'family_pressure'],
      contextTags: ['limited_support'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'find_person',
      evidenceFamily: 'social_support',
      evidenceNotes: 'Support system network mapping.',
    ),

    Activity(
      id: 'village_check_in',
      category: ActivityCategory.socialSupport,
      titleEn: 'Village Check-In',
      titleUr: 'دی ویلیج میں دوسری ماؤں سے جڑیں',
      shortDescriptionEn: 'Connect with other mothers sharing this exact journey in The Village.',
      shortDescriptionUr: 'دی ویلیج میں جا کر دوسری ماؤں کی باتیں پڑھیں تاکہ پتا چلے کہ آپ اکیلی نہیں ہیں۔',
      fullDescriptionEn:
          'You are not the first mother to feel this way, and you are not alone right now. Read stories from other mothers in the Village.',
      fullDescriptionUr:
          'آپ پہلی ماں نہیں ہیں جسے ایسا محسوس ہو رہا ہے، اور نہ ہی آپ اس سفر میں اکیلی ہیں۔ دوسری ماؤں کے تجربے پڑھ کر دل کو حوصلہ ملتا ہے۔',
      stepsEn: [
        'Open the Village community section.',
        'Read 1-2 honest posts from mothers walking the postpartum road.',
        'Remind yourself: "My feelings are shared and understood by many."',
      ],
      stepsUr: [
        'ایپ کے کمیونٹی حصے (دی ویلیج) میں جائیں۔',
        'دوسری ماؤں کی لکھی ہوئی 1 یا 2 پوسٹس پڑھیں جو آپ ہی کی طرح اس وقت سے گزر رہی ہیں۔',
        'خود کو یاد دلائیں: "جو میں محسوس کر رہی ہوں، بہت سی مائیں اس سے گزرتی ہیں اور مجھے سمجھتی ہیں۔"',
      ],
      domains: ['social'],
      goals: ['feel_less_alone', 'understand_feelings'],
      copingPreferences: ['talking'],
      supportNeeds: ['someone_to_listen', 'emotional_comfort'],
      triggers: ['being_alone'],
      contextTags: ['limited_support', 'living_alone'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'village_groups',
      evidenceFamily: 'social_support',
      evidenceNotes: 'Peer community connection through the Village module.',
    ),

    // =========================================================================
    // CATEGORY 9: RELATIONSHIPS (2 activities with explicit safety filter)
    // =========================================================================
    Activity(
      id: 'say_what_i_need',
      category: ActivityCategory.relationships,
      titleEn: 'Say What I Need',
      titleUr: 'اپنے دل کی بات آرام سے کہیں',
      shortDescriptionEn: 'Clarify what you wish someone understood about your day.',
      shortDescriptionUr: 'سوچیں کہ آپ کیا چاہتی ہیں کہ گھر والے آپ کی تھکن یا دن کے بارے میں سمجھیں۔',
      fullDescriptionEn:
          'Partners and family often want to help but do not know how. Translating feelings into a clear statement builds bridges.',
      fullDescriptionUr:
          'اکثر شوہر یا گھر والے مدد کرنا چاہتے ہیں لیکن انہیں سمجھ نہیں آتی کہ کیا کریں۔ اپنی بات سیدھے اور پیار بھرے الفاظ میں بتانے سے آسانی ہو جاتی ہے۔',
      stepsEn: [
        'Complete this sentence in your thoughts: "What I wish you understood is..."',
        'Frame your need gently without accusations: "I feel tired when [X], and I would love it if [Y]."',
        'Choose a calm moment to share this quietly.',
      ],
      stepsUr: [
        'پہلے اپنے دل میں یہ جملہ بنائیں: "کاش آپ یہ سمجھ سکیں کہ آج کل..."',
        'شکوہ کیے بغیر نرمی سے اپنی ضرورت بتائیں: "میں بہت تھک جاتی ہوں، اگر آپ اس کام میں ساتھ دے دیں تو مجھے بہت سکون ملے گا۔"',
        'جب ماحول پُرسکون ہو تو آرام سے یہ بات کہہ دیں۔',
      ],
      domains: ['relationship', 'social'],
      goals: ['manage_stress', 'feel_less_alone'],
      copingPreferences: ['talking'],
      supportNeeds: ['someone_to_listen', 'emotional_comfort'],
      triggers: ['relationship_problems', 'family_pressure'],
      contextTags: ['living_with_family'],
      suitableRiskLevels: ['LOW', 'MODERATE'],
      estimatedMinutes: 5,
      iconName: 'say_need',
      evidenceFamily: 'problem_solving',
      evidenceNotes: 'Assertive emotional communication scripting.',
      safetyRestrictions: ['unsafe_relationship', 'active_safety_concern'],
    ),

    Activity(
      id: 'one_specific_ask',
      category: ActivityCategory.relationships,
      titleEn: 'One Specific Ask',
      titleUr: 'کوئی ایک سیدھا سا کام بتائیں',
      shortDescriptionEn: 'Turn "I need more help" into a concrete, easy request.',
      shortDescriptionUr: 'صرف "میری مدد کریں" کہنے کے بجائے کوئی ایک واضح کام بتائیں جو وہ کر سکیں۔',
      fullDescriptionEn:
          'Vague requests like "help more" often lead to confusion. Transforming it into "Could you handle dishes tonight so I can sleep?" gets results.',
      fullDescriptionUr:
          'جب ہم صرف یہ کہتے ہیں کہ "کوئی میری مدد نہیں کرتا" تو بات الجھ جاتی ہے۔ اس کے بجائے سیدھا کام بتائیں جیسے "آج رات برتن آپ دیکھ لیں تاکہ میں سو سکوں۔"',
      stepsEn: [
        'Identify the exact chore or task that is overwhelming you.',
        'Phrase it as a specific, time-bounded ask.',
        'Example: "Could you take baby for 30 minutes at 8 PM so I can take a shower?"',
      ],
      stepsUr: [
        'وہ ایک کام سوچیں جو اس وقت آپ پر سب سے زیادہ بوجھ بن رہا ہے۔',
        'اسے وقت اور کام کے ساتھ صاف الفاظ میں بتائیں۔',
        'مثال کے طور پر: "کیا آپ رات 8 بجے آدھے گھنٹے کے لیے بچے کو پکڑ لیں گے تاکہ میں سکون سے نہا لوں؟"',
      ],
      domains: ['relationship', 'overwhelm'],
      goals: ['manage_stress'],
      copingPreferences: ['talking'],
      supportNeeds: ['practical_help', 'help_with_baby'],
      triggers: ['relationship_problems', 'household_work'],
      contextTags: ['household_pressure'],
      suitableRiskLevels: ['LOW', 'MODERATE'],
      estimatedMinutes: 4,
      iconName: 'specific_ask',
      evidenceFamily: 'problem_solving',
      evidenceNotes: 'Direct, clear delegation phrasing.',
      safetyRestrictions: ['unsafe_relationship', 'active_safety_concern'],
    ),

    // =========================================================================
    // CATEGORY 10: PHYSICAL WELLBEING & REST (5 activities)
    // =========================================================================
    Activity(
      id: 'body_check_in',
      category: ActivityCategory.physicalWellbeing,
      titleEn: 'Body Check-In',
      titleUr: 'اپنے جسم کا حال پوچھیں',
      shortDescriptionEn: 'Notice where you are holding tension and what your body needs.',
      shortDescriptionUr: 'دیکھیں کہ آپ کے جسم کے کس حصے میں تھکن یا کھنچاؤ ہے اور اسے ابھی کیا چاہیے۔',
      fullDescriptionEn:
          'Caring for an infant often draws attention outward. Spending a few minutes scanning your own physical posture restores bodily connection.',
      fullDescriptionUr:
          'بچے کے کاموں میں ماں اپنے جسم کو بالکل بھول جاتی ہے۔ دو منٹ رُک کر اپنے جسم کی تھکن محسوس کریں اور اسے تھوڑا آرام دیں۔',
      stepsEn: [
        'Start at your forehead and unclench your brow.',
        'Drop your shoulders, uncurl your toes, and soften your belly.',
        'Ask your body: "Do you need water, warmth, stretching, or simply to lie down?"',
      ],
      stepsUr: [
        'اپنے ماتھے کی شکنیں ڈھیلی چھوڑیں۔',
        'کندھوں کو نیچے گرائیں، ہاتھ پاؤں ڈھیلے چھوڑیں اور گہرا سانس لیں۔',
        'اپنے جسم سے پوچھیں: "کیا تمہیں اس وقت پانی چاہیے، تھوڑی گرمائش چاہیے، انگڑائی لینی ہے، یا بس تھوڑی دیر لیٹنا ہے؟"',
      ],
      domains: ['physical'],
      goals: ['more_energy', 'manage_stress'],
      copingPreferences: ['self_care', 'quiet', 'rest'],
      supportNeeds: ['time_for_myself'],
      triggers: ['poor_sleep', 'everything_at_once'],
      contextTags: ['baby_sleep_disruption'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH', 'CRITICAL'],
      estimatedMinutes: 4,
      iconName: 'body_checkin',
      evidenceFamily: 'mindfulness',
      evidenceNotes: 'Somatic awareness and gentle tension identification.',
    ),

    Activity(
      id: 'gentle_movement_break',
      category: ActivityCategory.physicalWellbeing,
      titleEn: 'Gentle Movement Break',
      titleUr: 'ہلکی پھلکی انگڑائی اور چہل قدمی',
      shortDescriptionEn: 'A very soft stretch or slow indoor walk to loosen stiff muscles.',
      shortDescriptionUr: 'جسم کی اکڑن دور کرنے کے لیے ہلکی سی انگڑائی لیں یا کمرے میں تھوڑا ٹہل لیں۔',
      fullDescriptionEn:
          'This is not strenuous exercise or a clinical routine. It is a gentle, restorative stretch to relieve nursing and carrying stiffness.',
      fullDescriptionUr:
          'یہ کوئی مشکل ورزش نہیں ہے۔ بس بچے کو اٹھانے اور دودھ پلانے سے کمر اور کندھوں میں جو اکڑن آ جاتی ہے، اسے دور کرنے کا ہلکا سا طریقہ ہے۔',
      stepsEn: [
        'Roll your shoulders backward five times slowly.',
        'Gently tilt your head toward each shoulder to stretch your neck.',
        'Take a slow walk across the room, feeling your feet solidly on the floor.',
      ],
      stepsUr: [
        'اپنے کندھوں کو آہستہ آہستہ پانچ بار پیچھے کی طرف گول گھمائیں۔',
        'گردن کو نرمی سے پہلے دائیں اور پھر بائیں کندھے کی طرف جھکائیں۔',
        'کمرے کے اندر ہی آرام آرام سے چند قدم چلیں۔',
      ],
      domains: ['physical', 'mood'],
      goals: ['more_energy', 'lift_mood'],
      copingPreferences: ['outside', 'self_care'],
      supportNeeds: ['time_for_myself'],
      triggers: ['being_alone', 'exhaustion'],
      contextTags: ['baby_1_to_3_months', 'baby_4_to_6_months'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 6,
      iconName: 'movement_leaf',
      evidenceFamily: 'behavioral_activation',
      evidenceNotes: 'Non-strenuous gentle stretching and mindful mobility.',
    ),

    Activity(
      id: 'hydration_pause',
      category: ActivityCategory.physicalWellbeing,
      titleEn: 'Hydration Pause',
      titleUr: 'پانی پینے کا وقفہ',
      shortDescriptionEn: 'Take a slow, mindful moment to drink a full glass of water.',
      shortDescriptionUr: 'آرام سے بیٹھ کر ایک پورا گلاس پانی پئیں۔',
      fullDescriptionEn:
          'Postpartum recovery and breastfeeding deplete body fluids rapidly, directly causing fatigue and headaches. Pause and hydrate.',
      fullDescriptionUr:
          'بچے کی پیدائش کے بعد اور دودھ پلانے کے دوران جسم میں پانی جلدی کم ہو جاتا ہے جس سے سر درد اور کمزوری محسوس ہوتی ہے۔ تھوڑا رُک کر پانی پئیں۔',
      stepsEn: [
        'Pour a tall glass of clean, cool or warm water.',
        'Sit down comfortably before taking a sip.',
        'Drink slowly, noticing the coolness refreshing your mouth and throat.',
      ],
      stepsUr: [
        'ایک گلاس تازہ یا نیم گرم پانی بھریں۔',
        'پینے سے پہلے آرام سے کسی جگہ بیٹھ جائیں۔',
        'سکون سے گھونٹ گھونٹ پانی پئیں اور جسم میں تازگی محسوس کریں۔',
      ],
      domains: ['physical'],
      goals: ['more_energy', 'manage_stress'],
      copingPreferences: ['self_care', 'rest'],
      supportNeeds: ['time_for_myself'],
      triggers: ['household_work', 'everything_at_once'],
      contextTags: ['household_pressure'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH', 'CRITICAL'],
      estimatedMinutes: 2,
      iconName: 'hydration_drop',
      evidenceFamily: 'self_compassion',
      evidenceNotes: 'Basic physiological self-care grounding.',
    ),

    Activity(
      id: 'five_minutes_for_me',
      category: ActivityCategory.physicalWellbeing,
      titleEn: 'Five Minutes for Me',
      titleUr: 'پانچ منٹ صرف میرے لیے',
      shortDescriptionEn: 'A brief pause dedicated purely to your own comfort.',
      shortDescriptionUr: 'صرف اپنی خوشی اور آرام کے لیے پانچ منٹ نکالیں۔',
      fullDescriptionEn:
          'Take 5 minutes to do something just for you: sip warm tea, listen to a song, step outside, wash your face, or sit quietly.',
      fullDescriptionUr:
          'پانچ منٹ صرف اپنے لیے نکالیں: گرم چائے کی چسکی لیں، کوئی اچھا گانا سنیں، کھلی ہوا میں کھڑی ہوں، منہ دھوئیں، یا بس آنکھیں بند کر کے بیٹھیں۔',
      stepsEn: [
        'Tell yourself: "For the next five minutes, I do not have to perform or achieve."',
        'Do one comfort ritual: hold a warm mug, feel the sunlight, or close your eyes.',
        'Savor the feeling of having space that belongs to you.',
      ],
      stepsUr: [
        'خود سے کہیں: "اگلے پانچ منٹ تک مجھے کوئی کام نہیں نبٹانا۔"',
        'اپنے سکون کا کوئی ایک کام کریں: گرم چائے کا کپ ہاتھ میں لیں، ہلکی دھوپ سینکیں، یا بس آنکھیں موند لیں۔',
        'اس احساس کا مزہ لیں کہ یہ پانچ منٹ صرف اور صرف آپ کے ہیں۔',
      ],
      domains: ['mood', 'physical', 'overwhelm'],
      goals: ['manage_stress', 'feel_better_about_myself'],
      copingPreferences: ['self_care', 'quiet', 'music', 'outside'],
      supportNeeds: ['time_for_myself'],
      triggers: ['everything_at_once', 'household_work'],
      contextTags: ['household_pressure', 'limited_support'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH'],
      estimatedMinutes: 5,
      iconName: 'five_minutes_cup',
      evidenceFamily: 'behavioral_activation',
      evidenceNotes: 'Dedicated micro-break tailored to mother preference.',
    ),

    Activity(
      id: 'quiet_time',
      category: ActivityCategory.physicalWellbeing,
      titleEn: 'Quiet Time',
      titleUr: 'تھوڑی دیر کی خاموشی',
      shortDescriptionEn: 'A short, sensory quiet period away from noise and screens.',
      shortDescriptionUr: 'شور شرابے اور موبائل سے دور، چند منٹ کا پُرسکون وقفہ۔',
      fullDescriptionEn:
          'Postpartum days are filled with sensory input: cries, alarms, advice, screens. Stepping into complete quiet calms the brain.',
      fullDescriptionUr:
          'سارا دن بچے کے رونے، گھر کی آوازوں، مشوروں اور فون دیکھنے سے دماغ تھک جاتا ہے۔ پانچ منٹ کی مکمل خاموشی ذہن کو بالکل ہلکا کر دیتی ہے۔',
      stepsEn: [
        'Turn off screens and place your phone out of sight.',
        'Sit somewhere comfortable where there is minimum noise.',
        'Rest your hands on your lap and let silence surround you for 5 minutes.',
      ],
      stepsUr: [
        'فون کی سکرین بند کریں اور اسے تھوڑی دور رکھ دیں۔',
        'کسی ایسی آرام دہ جگہ بیٹھیں جہاں شور کم سے کم ہو۔',
        'ہاتھ گود میں رکھیں اور پانچ منٹ کے لیے اس خاموشی کے سکون کو محسوس کریں۔',
      ],
      domains: ['mood', 'anxiety', 'overwhelm'],
      goals: ['calm_anxiety', 'manage_stress', 'quiet_overthinking'],
      copingPreferences: ['quiet', 'rest'],
      supportNeeds: ['time_for_myself', 'emotional_comfort'],
      triggers: ['everything_at_once', 'overthinking'],
      contextTags: ['household_pressure', 'baby_sleep_disruption'],
      suitableRiskLevels: ['LOW', 'MODERATE', 'HIGH', 'CRITICAL'],
      estimatedMinutes: 5,
      iconName: 'quiet_pause',
      evidenceFamily: 'mindfulness',
      evidenceNotes: 'Short sensory quietness pause.',
    ),
    ...kEmotionalAndMindfulnessActivities,
    ...kCreativeAndCognitiveActivities,
    ...kBodySleepAndOverwhelmActivities,
    ...kBondingSocialAndCareActivities,
  ];

  /// Fast lookup map by activity ID
  static final Map<String, Activity> _activityMap = {
    for (final act in allActivities) act.id: act,
  };

  /// Retrieves an activity by its ID
  static Activity? getById(String id) => _activityMap[id];

  /// Retrieves all activities belonging to a category
  static List<Activity> getByCategory(ActivityCategory category) {
    return allActivities.where((a) => a.category == category).toList();
  }
}
