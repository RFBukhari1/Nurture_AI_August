import '../models/activity.dart';

/// Comprehensive in-memory catalogue of 35 evidence-informed activities.
///
/// Features:
/// - 10 content categories (Explore UI organization).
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
      titleUr: 'ایک چھوٹی سی بات',
      shortDescriptionEn: 'Choose one tiny thing to make the next 10 minutes nicer.',
      shortDescriptionUr: 'اگلے 10 منٹ کو کچھ آسان یا خوشگوار بنانے کے لیے ایک چھوٹا سا کام منتخب کریں۔',
      fullDescriptionEn:
          'The purpose is not to fix the day or solve everything at once. It is simply to choose one tiny positive action that is possible right now.',
      fullDescriptionUr:
          'اس کا مقصد پورا دن ٹھیک کرنا یا تمام مسائل حل کرنا نہیں ہے۔ صرف ایک چھوٹا سا مثبت عمل منتخب کرنا ہے جو ابھی ممکن ہو۔',
      stepsEn: [
        'Notice how you feel in this moment without judging yourself.',
        'Pick one tiny, simple thing: make a cup of warm tea, open a window for fresh air, wash your face, or play a favorite song.',
        'Do that one thing slowly, allowing yourself to enjoy just those few minutes.',
      ],
      stepsUr: [
        'بغیر کسی فیصلے کے محسوس کریں کہ آپ اس وقت کیسا محسوس کر رہی ہیں۔',
        'کوئی ایک چھوٹی چیز چنیں: چائے کا کپ بنائیں، تازہ ہوا کے لیے کھڑکی کھولیں، یا چہرے پر پانی کے چھینٹے ڈالیں۔',
        'یہ چھوٹا سا کام اطمینان سے کریں اور ان چند لمحوں کو محسوس کریں۔',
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
      titleUr: 'آج کی چھوٹی سی کامیابی',
      shortDescriptionEn: 'Acknowledge one small thing you managed to do today.',
      shortDescriptionUr: 'آج کے دن کی کسی ایک چھوٹی سی کامیابی کو تسلیم کریں۔',
      fullDescriptionEn:
          'Motherhood is made of invisible effort. Give yourself credit for one small thing: feeding your baby, resting, or getting through a difficult moment.',
      fullDescriptionUr:
          'مادرانہ زندگی پوشیدہ محنت سے بھری ہے۔ کسی ایک چھوٹی بات کا اعتراف کریں: بچے کو دودھ پلانا، آرام کرنا یا کسی مشکل گھڑی سے گزرنا۔',
      stepsEn: [
        'Think back gently over today.',
        'Find one small thing you did: comforted baby, drank water, took a breath, or survived a tough hour.',
        'Silently tell yourself: "I did that, and it mattered today."',
      ],
      stepsUr: [
        'آج کے دن پر آہستہ سے نظر ڈالیں۔',
        'ایک چھوٹی سی بات تلاش کریں: بچے کو چپ کرایا، پانی پیا، یا ایک مشکل وقت برداشت کیا۔',
        'اپنے دل میں کہیں: "میں نے یہ کیا، اور یہ واقعی اہم تھا۔"',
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
      titleUr: 'جو اب بھی خوشی دے',
      shortDescriptionEn: 'Reflect on one small thing you still enjoy, even on tough days.',
      shortDescriptionUr: 'کسی ایسی چھوٹی بات پر غور کریں جو مشکل دنوں میں بھی آپ کو خوشی دیتی ہے۔',
      fullDescriptionEn:
          'Difficult seasons can make us feel disconnected from our pleasures. Reconnecting to one small joy helps maintain your emotional tether.',
      fullDescriptionUr:
          'مشکل ادوار میں انسان چھوٹی چھوٹی خوشیوں سے کٹ جاتا ہے۔ ایک چھوٹی سی پسندیدہ چیز کو یاد کرنا دل کو تسلی دیتا ہے۔',
      stepsEn: [
        'Think of one flavor, sound, memory, or ritual that still brings you a spark of warmth.',
        'Notice that your capacity for warmth is still inside you, even when obscured.',
        'If possible, invite a trace of that joy into your day.',
      ],
      stepsUr: [
        'کسی ایسی آواز، ذائقے، یا یاد کے بارے میں سوچیں جو دل کو سکون دے۔',
        'محسوس کریں کہ آپ کے اندر اچھے احساسات کی صلاحیت اب بھی موجود ہے۔',
        'اگر ممکن ہو تو اس چھوٹی سی خوشی کی ہلکی سی جھلک آج اپنے دن میں لائیں۔',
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
      titleUr: '5-4-3-2-1 حواس کا ارتکاز',
      shortDescriptionEn: 'Gently ground your mind using your five senses.',
      shortDescriptionUr: 'اپنے پانچ حواس کے ذریعے ذہن کو پرسکون اور حاضر کریں۔',
      fullDescriptionEn:
          'When thoughts race or anxiety surges, bringing awareness back to your immediate surroundings helps calm the nervous system.',
      fullDescriptionUr:
          'جب ذہن پریشان ہو یا خیالات کا طوفان ہو، تو اپنے اردگرد کے ماحول پر توجہ مرکوز کرنا اعصاب کو پرسکون کرتا ہے۔',
      stepsEn: [
        'Look around and name 5 things you can see.',
        'Notice 4 things you can physically touch or feel.',
        'Listen closely for 3 distinct sounds around you.',
        'Identify 2 things you can smell right now.',
        'Notice 1 kind thing about yourself in this moment.',
      ],
      stepsUr: [
        'اردگرد دیکھیں اور 5 چیزیں تلاش کریں جو نظر آ رہی ہوں۔',
        '4 ایسی چیزوں کو چھوئیں یا محسوس کریں جو پاس ہوں۔',
        '3 مختلف آوازیں غور سے سنیں جو سنائی دے رہی ہوں۔',
        '2 خوشبو یا مہک محسوس کرنے کی کوشش کریں۔',
        'اس وقت اپنے بارے میں 1 مہربان بات سوچیں۔',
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
      titleUr: 'ساٹھ سیکنڈ کا وقفہ',
      shortDescriptionEn: 'A one-minute calming breath pause.',
      shortDescriptionUr: 'ایک منٹ کا پرسکون گہرا سانس۔',
      fullDescriptionEn:
          'Even sixty seconds of conscious, slow breathing can shift your body out of an urgent fight-or-flight response into a calmer state.',
      fullDescriptionUr:
          'صرف ساٹھ سیکنڈ کا پرسکون سانس آپ کے جسم کے تناؤ کو کم کر کے دلی سکون پیدا کر سکتا ہے۔',
      stepsEn: [
        'Drop your shoulders away from your ears and soften your jaw.',
        'Inhale slowly through your nose for 4 counts.',
        'Exhale gently and smoothly through your mouth for 6 counts.',
        'Repeat three times. You are safe in this minute.',
      ],
      stepsUr: [
        'کندھوں کو ڈھیلا چھوڑیں اور جبڑے کا تناؤ ختم کریں۔',
        'ناک سے 4 سیکنڈ تک گہرا سانس لیں۔',
        'منہ سے 6 سیکنڈ میں آہستہ آہستہ سانس باہر نکالیں۔',
        'تین بار دہرائیں۔ اس ایک منٹ میں آپ محفوظ ہیں۔',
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
      titleUr: 'پریشانی کو ایک طرف رکھنا',
      shortDescriptionEn: 'Put one worry down and decide whether it needs attention right now.',
      shortDescriptionUr: 'کسی ایک پریشانی کو ایک طرف رکھیں اور دیکھیں کہ کیا اس پر ابھی توجہ ضروری ہے۔',
      fullDescriptionEn:
          'Ask: What is worrying me? Can I do something about it today? If not, you do not have to solve it right now.',
      fullDescriptionUr:
          'سوچیں: مجھے کیا پریشان کر رہا ہے؟ کیا میں آج اس کے لیے کچھ کر سکتی ہوں؟ اگر نہیں، تو اسے ابھی حل کرنا ضروری نہیں۔',
      stepsEn: [
        'Identify the specific worry that is loudest right now.',
        'Ask yourself: "Can I take one constructive action on this in the next hour?"',
        'If yes, write down that one small step. If no, imagine gently parking this thought in a safe box until tomorrow.',
      ],
      stepsUr: [
        'سب سے بڑی پریشانی کو ذہن میں واضح کریں۔',
        'سوچیں: "کیا میں اگلے ایک گھنٹے میں اس کے لیے کوئی عملی قدم اٹھا سکتی ہوں؟"',
        'اگر ہاں، تو وہ قدم لکھ لیں۔ اگر نہیں، تو اس سوچ کو کل تک کے لیے ایک طرف رکھ دیں۔',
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
      titleUr: 'اس وقت مجھے کیا معلوم ہے؟',
      shortDescriptionEn: 'Separate clear facts from fears and uncertainties.',
      shortDescriptionUr: 'واضح حقیقت کو خوف اور وسوسوں سے الگ کریں۔',
      fullDescriptionEn:
          'Anxiety often confuses fears with facts. Writing down what is genuinely known right now brings grounded clarity.',
      fullDescriptionUr:
          'بے چینی اکثر خوف کو سچ سمجھنے لگتی ہے۔ جو بات یقینی ہے اسے الگ کر کے دیکھنا دل کو تسلی دیتا ہے۔',
      stepsEn: [
        'Notice the anxious thought running through your mind.',
        'Ask: "What do I actually know for certain right now?"',
        'Ask: "What is a fear or projection that hasn\'t happened yet?"',
        'Anchor your focus strictly on what is known and right here.',
      ],
      stepsUr: [
        'اپنے ذہن میں گردش کرنے والے خوف پر غور کریں۔',
        'پوچھیں: "اس وقت حقیقت میں مجھے کیا پتا ہے؟"',
        'پوچھیں: "کون سی بات صرف میرا اندیشہ یا وسوسہ ہے جو ابھی ہوا نہیں؟"',
        'صرف اس بات پر توجہ رکھیں جو اس وقت آپ کے سامنے ہے۔',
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
      titleUr: 'ایک وقت میں ایک کام',
      shortDescriptionEn: 'If you could only deal with ONE thing right now, what would it be?',
      shortDescriptionUr: 'اگر اس وقت آپ صرف ایک کام نمٹا سکتی ہوں، تو وہ کیا ہوگا؟',
      fullDescriptionEn:
          'Overwhelm happens when ten different demands compete for your attention. Cut through the noise by choosing just one task to focus on.',
      fullDescriptionUr:
          'جب بہت سے کام ایک ساتھ سامنے آئیں تو انسان گھبرا جاتا ہے۔ شور کو کم کریں اور صرف ایک کام چنیں۔',
      stepsEn: [
        'Look at everything competing for your mental energy.',
        'Choose the single task that would bring the most relief if gently addressed.',
        'Mentally grant yourself permission to let all other tasks wait until this one is done.',
      ],
      stepsUr: [
        'ان تمام کاموں کو ذہن میں لائیں جو آپ پر بوجھ بن رہے ہیں۔',
        'کسی ایک ایسے کام کو منتخب کریں جس کے مکمل ہونے سے سب سے زیادہ سکون ملے۔',
        'باقی تمام چیزوں کو فی الحال انتظار کرنے کی اجازت دیں۔',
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
      titleUr: 'آج، بعد میں، یا میرا نہیں',
      shortDescriptionEn: 'Sort your mental load into three clear boundaries.',
      shortDescriptionUr: 'اپنے ذہنی بوجھ کو تین واضح حصوں میں تقسیم کریں۔',
      fullDescriptionEn:
          'Not everything on your mind belongs to today, and not everything is your responsibility. Sort tasks into: TODAY, LATER, and NOT MINE.',
      fullDescriptionUr:
          'ہر کام آج کا نہیں ہوتا اور نہ ہی ہر بوجھ آپ کی ذمہ داری ہے۔ کاموں کو چھانٹ کر الگ کریں۔',
      stepsEn: [
        'TODAY: Identify 1-2 truly necessary items for today.',
        'LATER: Place things that can safely wait for tomorrow or next week.',
        'NOT MINE: Identify expectations or responsibilities that belong to someone else.',
      ],
      stepsUr: [
        'آج: صرف 1 یا 2 انتہائی ضروری کام چنیں۔',
        'بعد میں: وہ کام جو کل یا اگلے ہفتے بھی ہو سکتے ہیں۔',
        'میرا نہیں: وہ ذمہ داریاں جو دوسروں کی ہیں اور آپ کا بوجھ نہیں ہیں۔',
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
      titleUr: 'دس منٹ کی بحالی',
      shortDescriptionEn: 'A short reset sequence: breathe, hydrate, clear, rest.',
      shortDescriptionUr: 'ایک مختصر بحالی کا عمل: سانس، پانی، صفائی، اور آرام۔',
      fullDescriptionEn:
          'Take a structured 10-minute micro-break: 1 min breathe, 2 min water, 3 min clear one small space, 4 min sit quietly.',
      fullDescriptionUr:
          'دس منٹ کا مختصر وقفہ: 1 منٹ سانس لیں، 2 منٹ پانی پئیں، 3 منٹ کوئی چھوٹی جگہ سمیٹیں، 4 منٹ پرسکون بیٹھیں۔',
      stepsEn: [
        'Minute 1: Close your eyes and take 5 slow, deep breaths.',
        'Minutes 2-3: Drink a full glass of cool or warm water.',
        'Minutes 4-6: Clear one small visible surface (e.g. bed corner or table).',
        'Minutes 7-10: Sit or lie down in total stillness.',
      ],
      stepsUr: [
        'پہلا منٹ: آنکھیں بند کر کے 5 گہرے سانس لیں۔',
        'دوسرا اور تیسرا منٹ: اطمینان سے ایک گلاس پانی پئیں۔',
        'چوتھا سے چھٹا منٹ: کوئی ایک چھوٹی جگہ صاف یا سیدھی کریں۔',
        'ساتواں سے دسواں منٹ: بالکل خاموشی سے بیٹھ کر آرام کریں۔',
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
      titleUr: 'ایک چھوٹی مدد مانگیں',
      shortDescriptionEn: 'Identify one specific request that would make today 10% easier.',
      shortDescriptionUr: 'ایک ایسی واضح بات سوچیں جو آج کے دن کو 10 فیصد آسان بنا دے۔',
      fullDescriptionEn:
          'Asking for help is a skill. Choose whether you need practical help, baby holding, food, or quiet, and prepare a gentle request.',
      fullDescriptionUr:
          'مدد مانگنا کمزوری نہیں حکمت ہے۔ فیصلہ کریں کہ آپ کو کس چیز کی ضرورت ہے: بچے کو سنبھالنا، کھانا، یا خاموشی۔',
      stepsEn: [
        'Ask yourself: "What would make my burden 10% lighter right now?"',
        'Pick one category: bringing a meal, holding baby for 20 minutes, or running an errand.',
        'Prepare a short, polite message: "Could you please help me with [X] today so I can rest?"',
      ],
      stepsUr: [
        'سوچیں: "اس وقت کون سی مدد میرے بوجھ کو تھوڑا ہلکا کر دے گی؟"',
        'ایک چیز منتخب کریں: کھانا لانا، 20 منٹ بچے کو گود لینا، یا کوئی کام کرنا۔',
        'ایک سادہ پیغام تیار کریں: "کیا آپ آج میرے لیے یہ چھوٹا سا کام کر سکتے ہیں؟"',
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
      titleUr: 'آرام کا وقفہ محفوظ کریں',
      shortDescriptionEn: 'Plan and protect 20-30 minutes of uninterrupted rest.',
      shortDescriptionUr: 'دن میں 20 سے 30 منٹ کا پرسکون وقت طے کریں۔',
      fullDescriptionEn:
          'When night sleep is fragmented, protecting one predictable daytime rest window provides vital nervous system recovery.',
      fullDescriptionUr:
          'جب رات کی نیند بار بار ٹوٹتی ہو، تو دن کے وقت آرام کا ایک چھوٹا سا وقفہ بھی نئی توانائی دیتا ہے۔',
      stepsEn: [
        'Identify a realistic 20-30 minute window during the day.',
        'Communicate clearly with family/partner to watch baby during this time.',
        'Lie down in a dim, quiet room without looking at your phone.',
      ],
      stepsUr: [
        'دن کے وقت 20 سے 30 منٹ کا ایک مناسب وقت منتخب کریں۔',
        'گھر والوں یا ساتھی سے کہیں کہ وہ اس دوران بچے کا خیال رکھیں۔',
        'موبائل فون کو دور رکھ کر ہلکی روشنی والے کمرے میں لیٹ جائیں۔',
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
      titleUr: 'سوچوں کو باہر نکالیں',
      shortDescriptionEn: 'Unload racing nighttime thoughts so your head feels lighter.',
      shortDescriptionUr: 'سونے سے پہلے گردش کرنے والی سوچوں کو کاغذ پر منتقل کریں۔',
      fullDescriptionEn:
          'Putting thoughts outside your head onto paper allows your brain to stop holding onto them through the night.',
      fullDescriptionUr:
          'سوچوں کو ذہن سے نکال کر لکھ لینے سے دماغ کو تسلی ملتی ہے کہ کوئی بات ضائع نہیں ہوگی اور وہ آرام کر سکتا ہے۔',
      stepsEn: [
        'Write or type out everything still spinning in your head.',
        'Look at the list and ask: "Does any single item need solving before sunrise?"',
        'If not, tell your mind: "These are saved safely. Now it is time to rest."',
      ],
      stepsUr: [
        'تمام گردش کرنے والے خیالات کو بغیر ترتیب کے لکھ لیں۔',
        'فہرست دیکھ کر پوچھیں: "کیا ان میں سے کوئی ایک بات بھی ایسی ہے جسے صبح سے پہلے حل کرنا ضروری ہے؟"',
        'اگر نہیں، تو ذہن کو سمجھائیں: "یہ سب محفوظ ہے، اب آرام کا وقت ہے۔"',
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
      titleUr: 'پانچ منٹ کا پرسکون وقت',
      shortDescriptionEn: 'A short calming sequence before attempting to sleep.',
      shortDescriptionUr: 'سونے سے پہلے اعصاب کو پرسکون کرنے کا مختصر طریقہ۔',
      fullDescriptionEn:
          'A predictable 5-minute wind down routine signals to your autonomic nervous system that it is safe to surrender into sleep.',
      fullDescriptionUr:
          'سونے سے پہلے کا پانچ منٹ کا باقاعدہ سکون جسم کو یہ اشارہ دیتا ہے کہ اب جاگتے رہنے کی ضرورت نہیں ہے۔',
      stepsEn: [
        'Dim all bright lights and set your phone to silent/do-not-disturb.',
        'Place one hand on your heart and one on your abdomen.',
        'Take five slow breaths, feeling the gentle rise and fall under your hands.',
      ],
      stepsUr: [
        'تیز روشنیاں مدہم کر دیں اور فون کو سائلنٹ کر دیں۔',
        'ایک ہاتھ دل پر اور ایک پیٹ پر رکھیں۔',
        'پانچ پرسکون گہرے سانس لیں اور ہاتھوں کے نیچے حرکت کو محسوس کریں۔',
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
      titleUr: 'آرام بھی نیند جتنا اہم ہے',
      shortDescriptionEn: 'Remember that quiet resting restores your body even without sleep.',
      shortDescriptionUr: 'یاد رکھیں کہ سوئے بغیر بھی پرسکون لیٹنا جسم کو توانائی دیتا ہے۔',
      fullDescriptionEn:
          'Lying awake worrying about not sleeping creates secondary anxiety. Resting with closed eyes still restores your cardiovascular and muscular systems.',
      fullDescriptionUr:
          'نیند نہ آنے پر پریشان ہونا بے چینی بڑھاتا ہے۔ آنکھیں بند کر کے پرسکون لیٹنا بھی جسم کو بھرپور آرام دیتا ہے۔',
      stepsEn: [
        'Release the pressure that you "must fall asleep right now."',
        'Close your eyes and allow your muscles to sink into the mattress.',
        'Remind yourself: "Resting my body is deeply restorative on its own."',
      ],
      stepsUr: [
        'اس دباؤ کو چھوڑ دیں کہ آپ کو "ابھی فورا سونا ہی ہے۔"',
        'آنکھیں بند کر کے جسم کے پٹھوں کو بستر پر ڈھیلا چھوڑ دیں۔',
        'خود کو تسلی دیں: "صرف آرام سے لیٹنا بھی میرے جسم کے لیے فائدہ مند ہے۔"',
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
      titleUr: 'خیالات کا آزادانہ اخراج',
      shortDescriptionEn: 'Put everything on your mind here. It does not have to make sense.',
      shortDescriptionUr: 'جو کچھ بھی ذہن میں آ رہا ہے لکھ لیں، اس کا بامعنی ہونا ضروری نہیں۔',
      fullDescriptionEn:
          'Clear out mental clutter by writing continuously for 5 minutes without editing, judging, or organizing your thoughts.',
      fullDescriptionUr:
          'پانچ منٹ تک جو بھی خیالات ذہن میں آئیں انہیں بغیر کسی جھجھک کے لکھ کر ذہن کو بوجھ سے آزاد کریں۔',
      stepsEn: [
        'Grab a piece of paper or open a blank note.',
        'Write continuously for 3-5 minutes whatever pops into your mind.',
        'Do not worry about neatness, spelling, or logic. Just empty the cup.',
      ],
      stepsUr: [
        'کاغذ اور قلم لیں یا خالی سکرین کھولیں۔',
        'تین سے پانچ منٹ تک جو کچھ ذہن میں آئے لکھتی جائیں۔',
        'ترتیب یا خوبصورتی کی پرواہ نہ کریں، بس خیالات کو باہر نکالیں۔',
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
      shortDescriptionUr: 'تمام سوچوں کو گڈمڈ کرنے کے بجائے ایک ایک کر کے دیکھیں۔',
      fullDescriptionEn:
          'When thoughts arrive in a tangled swarm, gently isolate one single thought and inspect it with calm curiosity.',
      fullDescriptionUr:
          'جب خیالات کا ہجوم گھیر لے تو کسی ایک سوچ کو الگ کر کے پرسکون انداز میں دیکھیں۔',
      stepsEn: [
        'Notice the cluster of thoughts currently buzzing in your head.',
        'Gently pluck just ONE thought out of the swarm.',
        'Look at it as if reading a sentence in a book: "I am having the thought that..."',
      ],
      stepsUr: [
        'سوچوں کے ہجوم کو محسوس کریں۔',
        'ان میں سے صرف ایک سوچ کو باہر نکالیں۔',
        'اسے ایک غیر جانبدار جملے کی طرح دیکھیں: "مجھے یہ سوچ آ رہی ہے کہ..."',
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
      titleUr: 'سوچ کی قسم پہچانیں',
      shortDescriptionEn: 'Label thoughts as worry, planning, self-criticism, or uncertainty.',
      shortDescriptionUr: 'سوچ کو پہچانیں: کیا یہ فکر ہے، منصوبہ ہے، خود پر تنقید ہے یا محض اندیشہ؟',
      fullDescriptionEn:
          'Labeling your thoughts helps create healthy psychological distance so you observe thoughts rather than becoming them.',
      fullDescriptionUr:
          'سوچ کو نام دینے سے اس کا دباؤ کم ہو جاتا ہے اور انسان اسے بہتر طریقے سے سمجھ سکتا ہے۔',
      stepsEn: [
        'Notice a thought that feels heavy or distressing.',
        'Choose a gentle label: "Worry", "Planning", "Self-criticism", or "Uncertainty".',
        'Say to yourself: "Ah, that is just self-criticism talking. I don\'t have to believe it."',
      ],
      stepsUr: [
        'کسی ایسی سوچ کو دیکھیں جو پریشان کر رہی ہو۔',
        'اسے ایک نام دیں: "پریشانی"، "منصوبہ بندی"، "خود پر تنقید"، یا "بے یقینی"۔',
        'خود سے کہیں: "یہ صرف ایک وسوسہ ہے، اسے سچ ماننا ضروری نہیں۔"',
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
      titleUr: 'مادرانہ کامیابی کا احساس',
      shortDescriptionEn: 'What did you do for your baby today that mattered?',
      shortDescriptionUr: 'آج آپ نے اپنے بچے کے لیے ایسا کیا کیا جو اہم تھا؟',
      fullDescriptionEn:
          'So much of motherhood is quiet, invisible labor. Name one thing you provided for your baby today with care.',
      fullDescriptionUr:
          'ماں کی زیادہ تر محنت خاموش ہوتی ہے۔ کوئی ایک بات یاد کریں جو آپ نے آج پیار سے کی۔',
      stepsEn: [
        'Think of one moment today with your baby.',
        'Did you hold them, change them, speak gently, feed them, or check their warmth?',
        'Recognize that this care is the foundation of their world.',
      ],
      stepsUr: [
        'آج بچے کے ساتھ گزرے کسی ایک لمحے کو یاد کریں۔',
        'کیا آپ نے اسے گود میں لیا، پیار سے دیکھا، دودھ پلایا یا سکون دیا؟',
        'تسلیم کریں کہ یہ چھوٹا سا عمل بچے کی دنیا کا اہم ترین سہارا ہے۔',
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
      titleUr: 'آج کون سی بات بہتر رہی؟',
      shortDescriptionEn: 'Identify one small thing that went a little smoother today.',
      shortDescriptionUr: 'کسی ایسی بات کو یاد کریں جو آج کے دن تھوڑی آسان یا بہتر رہی۔',
      fullDescriptionEn:
          'When fatigue sets in, the mind naturally magnifies what went wrong. Intentionally noting what worked builds balanced perspective.',
      fullDescriptionUr:
          'تھکن میں انسان کو صرف خرابیاں یاد رہتی ہیں۔ جو بات اچھی گزری اسے یاد کرنا دل میں حوصلہ پیدا کرتا ہے۔',
      stepsEn: [
        'Scan today not for perfection, but for small moments of ease.',
        'Did a feeding go well? Did baby nap for 20 minutes? Did someone smile?',
        'Notice that good moments exist alongside the hard ones.',
      ],
      stepsUr: [
        'آج کے دن میں کسی پرفیکٹ چیز کے بجائے کسی آسان لمحے کو تلاش کریں۔',
        'کیا بچے نے آرام سے دودھ پیا؟ کیا وہ تھوڑی دیر سکون سے سویا؟',
        'محسوس کریں کہ مشکلات کے ساتھ ساتھ اچھے لمحات بھی موجود ہیں۔',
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
      shortDescriptionUr: 'غور کریں کہ آپ نے کیا سیکھا اور کن باتوں کو سمجھنے میں وقت درکار ہے۔',
      fullDescriptionEn:
          'Motherhood is an ongoing apprenticeship. You and your baby are learning about each other one day at a time.',
      fullDescriptionUr:
          'ماں بننا ایک سفر ہے جس میں ہر روز کچھ نیا سیکھا جاتا ہے۔ آپ اور آپ کا بچہ روز ایک دوسرے کو سمجھتے ہیں۔',
      stepsEn: [
        'Complete this sentence: "Something I learned about my baby is..."',
        'Complete this sentence: "Something I am still learning is..."',
        'Affirm: "It is completely normal that I do not know everything right away."',
      ],
      stepsUr: [
        'یہ جملہ مکمل کریں: "ایک بات جو میں نے اپنے بچے کے بارے میں سمجھی وہ یہ ہے کہ..."',
        'یہ جملہ مکمل کریں: "ایک بات جو میں ابھی سیکھ رہی ہوں وہ یہ ہے کہ..."',
        'خود کو تسلی دیں: "ہر چیز فورا نہ جاننا بالکل فطری ہے۔"',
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
      shortDescriptionUr: 'ہر چیز کامل بنانے کا دباؤ چھوڑیں اور مناسب کوشش کو تسلیم کریں۔',
      fullDescriptionEn:
          'You do not have to be a flawless mother today. Being a loving, responsive, good-enough mother is more than enough.',
      fullDescriptionUr:
          'آپ کو ہر معاملے میں کامل ہونے کی ضرورت نہیں ہے۔ محبت کرنے والی ایک عام اچھی ماں ہونا ہی بہترین ہے۔',
      stepsEn: [
        'Notice any unrealistic expectations weighing on you today.',
        'Ask: "Are my baby and I safe right now? Have basic needs been met?"',
        'Give yourself permission to let the rest go for tonight.',
      ],
      stepsUr: [
        'ان غیر ضروری توقعات کو ذہن سے نکالیں جو آپ کو تھکا رہی ہیں۔',
        'سوچیں: "کیا میرا بچہ اور میں محفوظ ہیں؟ کیا بنیادی ضروریات پوری ہو گئیں؟"',
        'اگر ہاں، تو باقی سب کچھ کل پر چھوڑ دیں۔',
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
      titleUr: 'ایک بات پر توجہ دیں',
      shortDescriptionEn: 'Spend a quiet moment noticing one small detail about your baby.',
      shortDescriptionUr: 'بغیر کسی دباؤ کے اپنے بچے کی کسی ایک چھوٹی سی بات پر پیار سے نظر ڈالیں۔',
      fullDescriptionEn:
          'You do not need to force a wave of overwhelming emotion. Simply observing your baby with quiet curiosity fosters genuine connection.',
      fullDescriptionUr:
          'کسی خاص جذبے کو زبردستی محسوس کرنے کی ضرورت نہیں۔ بچے کو خاموشی اور توجہ سے دیکھنا ہی تعلق کو گہرا کرتا ہے۔',
      stepsEn: [
        'Look at your baby while they are resting or playing.',
        'Notice one specific physical detail: their eyelashes, their fingernails, or the rhythm of their breathing.',
        'Let your mind rest gently on that detail for one quiet minute.',
      ],
      stepsUr: [
        'جب بچہ آرام سے ہو تو اسے نرمی سے دیکھیں۔',
        'کسی ایک بات پر غور کریں: اس کی پلکیں، اس کے ننھے ہاتھ، یا اس کے سانس لینے کا انداز۔',
        'ایک منٹ تک اپنا دھیان اسی خوبصورت بات پر رہنے دیں۔',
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
      titleUr: 'بچے کی پیاری تفصیلات',
      shortDescriptionEn: 'Cherish something you noticed, something they did, or something to remember.',
      shortDescriptionUr: 'بچے کی کسی حرکت، مسکراہٹ یا یادگار بات کو دل میں محفوظ کریں۔',
      fullDescriptionEn:
          'Children grow quickly. Preserving one tiny observation in your heart creates a positive, affectionate memory anchor.',
      fullDescriptionUr:
          'بچے بہت تیزی سے بڑے ہوتے ہیں۔ اس دور کی کسی ایک چھوٹی بات کو یاد رکھنا ماں کے دل کو تسکین بخشتا ہے۔',
      stepsEn: [
        'Think of a sound, expression, or movement your baby made recently.',
        'Acknowledge how unique this fleeting stage of life is.',
        'Hold that gentle memory in your mind with a soft breath.',
      ],
      stepsUr: [
        'بچے کی کسی حالیہ آواز، مسکراہٹ یا حرکت کو یاد کریں۔',
        'سوچیں کہ وقت کتنی تیزی سے گزر رہا ہے۔',
        'اس پیاری سی یاد کو دل میں سمیٹ کر ایک پرسکون سانس لیں۔',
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
      titleUr: 'مل کر گنگنائیں',
      shortDescriptionEn: 'Hum, sing, or speak softly to soothe both yourself and your baby.',
      shortDescriptionUr: 'اپنے اور بچے کے سکون کے لیے دھیمی آواز میں گنگنائیں یا بات کریں۔',
      fullDescriptionEn:
          'Your voice is the most familiar, calming melody your baby knows. Singing or humming activates your own vagal nerve, calming you both.',
      fullDescriptionUr:
          'آپ کی آواز آپ کے بچے کے لیے دنیا کی سب سے پرسکون دھن ہے۔ دھیمی آواز میں بولنا یا گنگنانا دونوں کو سکون دیتا ہے۔',
      stepsEn: [
        'Hold your baby close or sit near them.',
        'Hum a gentle lullaby, recite a soft prayer, or whisper warm words.',
        'Feel the soothing vibration in your own chest as you speak.',
      ],
      stepsUr: [
        'بچے کو پاس بٹھائیں یا گود میں لیں۔',
        'کوئی لوری، دعا، یا نرم بات دھیمی آواز میں گنگنائیں۔',
        'بولتے ہوئے اپنے سینے میں پیدا ہونے والے پرسکون ارتعاش کو محسوس کریں۔',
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
      titleUr: 'ایک پیغام بھیجیں',
      shortDescriptionEn: 'Reach out to one trusted person with a simple, low-pressure message.',
      shortDescriptionUr: 'کسی ایک قریبی شخص کو ایک سادہ اور آسان پیغام بھیجیں۔',
      fullDescriptionEn:
          'Isolation makes struggles feel heavier. You do not need to explain everything; a simple greeting breaks the feeling of being alone.',
      fullDescriptionUr:
          'تنہائی بوجھ کو بھاری کر دیتی ہے۔ لمبی بات کرنا ضروری نہیں، صرف ایک مختصر خیریت کا پیغام بھی دل کو ہلکا کر دیتا ہے۔',
      stepsEn: [
        'Think of one friend, sister, or family member who makes you feel safe.',
        'Send a simple text: "Thinking of you today, hoping you are well."',
        'Know that taking that step connects you to the wider world.',
      ],
      stepsUr: [
        'کسی ایسی بہن، سہیلی یا عزیز کے بارے میں سوچیں جن سے بات کر کے اچھا لگتا ہو۔',
        'ایک مختصر میسج بھیجیں: "آج آپ کی یاد آئی، امید ہے آپ خیریت سے ہوں گی۔"',
        'محسوس کریں کہ یہ چھوٹا سا رابطہ تنہائی کا احساس کم کرتا ہے۔',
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
      titleUr: 'اپنے معتمد شخص کی پہچان',
      shortDescriptionEn: 'Map out the people in your life you can safely lean on.',
      shortDescriptionUr: 'اپنے اردگرد ان افراد کی نشاندہی کریں جن پر آپ بھروسہ کر سکتی ہیں۔',
      fullDescriptionEn:
          'Support comes in many forms: listeners, helpers, advisors, and comforters. Identifying who fulfills each role brings clarity.',
      fullDescriptionUr:
          'مدد مختلف شکلوں میں ہوتی ہے: سننے والے، کام میں ہاتھ بٹانے والے، یا تسلی دینے والے۔ ان کی پہچان کریں۔',
      stepsEn: [
        'Think of someone who is good at listening without giving unwanted advice.',
        'Think of someone who is reliable for practical tasks.',
        'Save their names mentally as your personal support anchors.',
      ],
      stepsUr: [
        'کسی ایسے شخص کا سوچیں جو بغیر تنقید کے سنتا ہو۔',
        'کسی ایسے فرد کو سوچیں جو عملی مدد کرنے کے لیے تیار رہتا ہو۔',
        'ان ناموں کو اپنے ذہن میں محفوظ رکھیں تاکہ ضرورت کے وقت یاد رہیں۔',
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
      titleUr: 'ویلیج میں حاضری',
      shortDescriptionEn: 'Connect with other mothers sharing this exact journey in The Village.',
      shortDescriptionUr: 'دی ویلیج میں دوسری ماؤں کے تجربات پڑھیں اور اپنائیت محسوس کریں۔',
      fullDescriptionEn:
          'You are not the first mother to feel this way, and you are not alone right now. Read stories from other mothers in the Village.',
      fullDescriptionUr:
          'آپ پہلی ماں نہیں ہیں جو یہ سب محسوس کر رہی ہیں، اور آپ اکیلی نہیں ہیں۔ دوسری ماؤں کی باتیں پڑھیں۔',
      stepsEn: [
        'Open the Village community section.',
        'Read 1-2 honest posts from mothers walking the postpartum road.',
        'Remind yourself: "My feelings are shared and understood by many."',
      ],
      stepsUr: [
        'کمیونٹی سیکشن (دی ویلیج) میں جائیں۔',
        'دوسری ماؤں کی چند تحریریں پڑھیں جو اسی راستے سے گزر رہی ہیں۔',
        'خود کو یاد دلائیں: "میرے جذبات اور مشکلات فطری ہیں اور بہت سی مائیں انہیں سمجھتی ہیں۔"',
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
      titleUr: 'اپنی ضرورت کا اظہار',
      shortDescriptionEn: 'Clarify what you wish someone understood about your day.',
      shortDescriptionUr: 'واضح کریں کہ آپ کیا چاہتی ہیں کہ کوئی آپ کے دن کے بارے میں سمجھے۔',
      fullDescriptionEn:
          'Partners and family often want to help but do not know how. Translating feelings into a clear statement builds bridges.',
      fullDescriptionUr:
          'گھر والے اکثر مدد کرنا چاہتے ہیں مگر سمجھ نہیں پاتے۔ اپنے جذبات کو ایک سیدھے جملے میں ڈھالنا غلط فہمیاں دور کرتا ہے۔',
      stepsEn: [
        'Complete this sentence in your thoughts: "What I wish you understood is..."',
        'Frame your need gently without accusations: "I feel tired when [X], and I would love it if [Y]."',
        'Choose a calm moment to share this quietly.',
      ],
      stepsUr: [
        'پہلے اپنے ذہن میں جملہ بنائیں: "کاش تم یہ سمجھ سکو کہ..."',
        'شکایت کے بغیر اپنی ضرورت بتائیں: "میں بہت تھک جاتی ہوں، اگر آپ یہ کر دیں تو مجھے آسانی ہوگی۔"',
        'کسی پرسکون وقت پر نرمی سے بات کریں۔',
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
      titleUr: 'ایک واضح درخواست',
      shortDescriptionEn: 'Turn "I need more help" into a concrete, easy request.',
      shortDescriptionUr: '"مجھے مدد چاہیے" کو ایک واضح اور آسان فرمائش میں تبدیل کریں۔',
      fullDescriptionEn:
          'Vague requests like "help more" often lead to confusion. Transforming it into "Could you handle dishes tonight so I can sleep?" gets results.',
      fullDescriptionUr:
          'صرف یہ کہنا کہ "میری مدد کریں" اکثر الجھن پیدا کرتا ہے۔ واضح فرمائش کریں جیسے "کیا آپ برتن دھو سکتے ہیں تاکہ میں سو سکوں؟"',
      stepsEn: [
        'Identify the exact chore or task that is overwhelming you.',
        'Phrase it as a specific, time-bounded ask.',
        'Example: "Could you take baby for 30 minutes at 8 PM so I can take a shower?"',
      ],
      stepsUr: [
        'اس خاص کام کی نشاندہی کریں جو آپ پر سب سے زیادہ بوجھ ہے۔',
        'اسے ایک واضح وقت اور طریقے کے ساتھ بیان کریں۔',
        'مثال: "کیا آپ رات 8 بجے 30 منٹ کے لیے بچے کو سنبھال سکتے ہیں تاکہ میں نہا سکوں؟"',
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
      titleUr: 'جسمانی جائزہ',
      shortDescriptionEn: 'Notice where you are holding tension and what your body needs.',
      shortDescriptionUr: 'دیکھیں کہ جسم کے کس حصے میں تناؤ ہے اور اسے کس چیز کی ضرورت ہے۔',
      fullDescriptionEn:
          'Caring for an infant often draws attention outward. Spending a few minutes scanning your own physical posture restores bodily connection.',
      fullDescriptionUr:
          'بچے کی دیکھ بھال میں ماں اپنے جسم کو بھول جاتی ہے۔ چند منٹ اپنے جسمانی تناؤ کو محسوس کر کے اسے آرام دیں۔',
      stepsEn: [
        'Start at your forehead and unclench your brow.',
        'Drop your shoulders, uncurl your toes, and soften your belly.',
        'Ask your body: "Do you need water, warmth, stretching, or simply to lie down?"',
      ],
      stepsUr: [
        'پیشانی سے شروع کریں اور ماتھے کا کھنچاؤ ختم کریں۔',
        'کندھوں کو ڈھیلا کریں، پاؤں کی انگلیاں سیدھی کریں، اور پیٹ کے پٹھے پرسکون کریں۔',
        'اپنے جسم سے پوچھیں: "کیا تمہیں پانی، گرمائش، انگڑائی، یا آرام کی ضرورت ہے؟"',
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
      titleUr: 'ہلکی پھلکی حرکت کا وقفہ',
      shortDescriptionEn: 'A very soft stretch or slow indoor walk to loosen stiff muscles.',
      shortDescriptionUr: 'اکڑے ہوئے پٹھوں کو کھولنے کے لیے ہلکی انگڑائی یا دھیمی چہل قدمی۔',
      fullDescriptionEn:
          'This is not strenuous exercise or a clinical routine. It is a gentle, restorative stretch to relieve nursing and carrying stiffness.',
      fullDescriptionUr:
          'یہ کوئی سخت ورزش نہیں ہے، بلکہ بچے کو اٹھانے اور دودھ پلانے سے ہونے والے جسمانی کھنچاؤ کو دور کرنے کی نرم حرکت ہے۔',
      stepsEn: [
        'Roll your shoulders backward five times slowly.',
        'Gently tilt your head toward each shoulder to stretch your neck.',
        'Take a slow walk across the room, feeling your feet solidly on the floor.',
      ],
      stepsUr: [
        'کندھوں کو پانچ بار آہستہ آہستہ گول گھمائیں۔',
        'گردن کے پٹھوں کو نرمی سے دائیں اور بائیں جھکا کر کھینچیں۔',
        'کمرے میں آہستہ سے چلیں اور زمین پر اپنے قدموں کو محسوس کریں۔',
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
      shortDescriptionUr: 'توجہ اور سکون کے ساتھ ایک گلاس پانی پینے کا وقفہ لیں۔',
      fullDescriptionEn:
          'Postpartum recovery and breastfeeding deplete body fluids rapidly, directly causing fatigue and headaches. Pause and hydrate.',
      fullDescriptionUr:
          'بچے کی پیدائش اور دودھ پلانے سے جسم میں پانی کی کمی ہو جاتی ہے جس سے سر درد اور تھکن ہوتی ہے۔ پانی پئیں۔',
      stepsEn: [
        'Pour a tall glass of clean, cool or warm water.',
        'Sit down comfortably before taking a sip.',
        'Drink slowly, noticing the coolness refreshing your mouth and throat.',
      ],
      stepsUr: [
        'ایک گلاس صاف تازہ پانی بھریں۔',
        'گھونٹ لینے سے پہلے آرام سے بیٹھ جائیں۔',
        'آہستہ آہستہ پانی پئیں اور تازگی کو اپنے اندر محسوس کریں۔',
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
      shortDescriptionUr: 'صرف اپنے سکون اور آرام کے لیے مخصوص پانچ منٹ۔',
      fullDescriptionEn:
          'Take 5 minutes to do something just for you: sip warm tea, listen to a song, step outside, wash your face, or sit quietly.',
      fullDescriptionUr:
          'پانچ منٹ صرف اپنی ذات کے لیے نکالیں: گرم چائے پئیں، گانا سنیں، تازہ ہوا لیں، یا آنکھیں بند کر کے بیٹھیں۔',
      stepsEn: [
        'Tell yourself: "For the next five minutes, I do not have to perform or achieve."',
        'Do one comfort ritual: hold a warm mug, feel the sunlight, or close your eyes.',
        'Savor the feeling of having space that belongs to you.',
      ],
      stepsUr: [
        'خود سے کہیں: "اگلے پانچ منٹ تک مجھے کوئی کام ثابت نہیں کرنا ہے۔"',
        'کوئی آرام دہ بات کریں: گرم چائے کا کپ تھامیں، دھوپ محسوس کریں، یا آنکھیں موند لیں۔',
        'اس احساس کا مزہ لیں کہ یہ وقت صرف اور صرف آپ کا ہے۔',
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
      titleUr: 'خاموشی کے چند لمحات',
      shortDescriptionEn: 'A short, sensory quiet period away from noise and screens.',
      shortDescriptionUr: 'شور اور موبائل سکرین سے دور خاموشی اور سکون کا وقفہ۔',
      fullDescriptionEn:
          'Postpartum days are filled with sensory input: cries, alarms, advice, screens. Stepping into complete quiet calms the brain.',
      fullDescriptionUr:
          'بچے کے رونے، موبائل اور آوازوں سے ذہن تھک جاتا ہے۔ پانچ منٹ کی خاموشی اعصاب کو دوبارہ تازہ کر دیتی ہے۔',
      stepsEn: [
        'Turn off screens and place your phone out of sight.',
        'Sit somewhere comfortable where there is minimum noise.',
        'Rest your hands on your lap and let silence surround you for 5 minutes.',
      ],
      stepsUr: [
        'موبائل سکرین بند کریں اور فون کو دور رکھ دیں۔',
        'کسی ایسی جگہ پرسکون بیٹھ جائیں جہاں کم سے کم آوازیں ہوں۔',
        'ہاتھوں کو گود میں رکھیں اور پانچ منٹ کے لیے خاموشی کو محسوس کریں۔',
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
