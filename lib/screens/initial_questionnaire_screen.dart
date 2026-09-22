import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'talk_sessions_screen.dart';
import 'companion_screen.dart';
import '../repositories/initial_questionnaire_repository.dart';
import '../services/initial_questionnaire_mapping_service.dart';

// --- Assessment Option Model ---
class AssessmentOption {
  final String emoji;
  final String englishText;
  final String urduText;

  const AssessmentOption({
    required this.emoji,
    required this.englishText,
    required this.urduText,
  });
}

// --- Assessment Question Model ---
class AssessmentQuestion {
  final int id;
  final String section;
  final String englishQuestion;
  final String urduQuestion;
  final List<AssessmentOption> options;

  const AssessmentQuestion({
    required this.id,
    required this.section,
    required this.englishQuestion,
    required this.urduQuestion,
    required this.options,
  });
}

// --- Question Bank (All 34 Questions) ---
final List<AssessmentQuestion> kAssessmentQuestions = [
  // SECTION 1 — ABOUT YOU
  const AssessmentQuestion(
    id: 1,
    section: "About You 🌱",
    englishQuestion: "Which best describes your journey into motherhood?",
    urduQuestion: "آپ کے ماں بننے کے سفر کو کون سا جواب سب سے بہتر بیان کرتا ہے؟",
    options: [
      AssessmentOption(emoji: "🌱", englishText: "First-time mother", urduText: "پہلی بار ماں بنی ہوں"),
      AssessmentOption(emoji: "🌿", englishText: "Mother of one child", urduText: "ایک بچے کی ماں ہوں"),
      AssessmentOption(emoji: "🌳", englishText: "Mother of more than one child", urduText: "ایک سے زیادہ بچوں کی ماں ہوں"),
      AssessmentOption(emoji: "🪺", englishText: "Caring for a child who isn't biologically mine", urduText: "ایسے بچے کی دیکھ بھال کرتی ہوں جو میرا حیاتیاتی بچہ نہیں"),
      AssessmentOption(emoji: "🦋", englishText: "Something different", urduText: "کچھ مختلف"),
    ],
  ),
  const AssessmentQuestion(
    id: 2,
    section: "About You 🌱",
    englishQuestion: "How old is your baby?",
    urduQuestion: "آپ کا بچہ کتنے عرصے کا ہے؟",
    options: [
      AssessmentOption(emoji: "🐣", englishText: "Less than 1 month", urduText: "1 ماہ سے کم"),
      AssessmentOption(emoji: "🐤", englishText: "1–3 months", urduText: "1 سے 3 ماہ"),
      AssessmentOption(emoji: "🐥", englishText: "4–6 months", urduText: "4 سے 6 ماہ"),
      AssessmentOption(emoji: "🦋", englishText: "7–9 months", urduText: "7 سے 9 ماہ"),
      AssessmentOption(emoji: "🌻", englishText: "10–12 months", urduText: "10 سے 12 ماہ"),
      AssessmentOption(emoji: "🌳", englishText: "More than 1 year", urduText: "1 سال سے زیادہ"),
    ],
  ),
  const AssessmentQuestion(
    id: 3,
    section: "About You 🌱",
    englishQuestion: "Who do you usually live with?",
    urduQuestion: "آپ عام طور پر کن لوگوں کے ساتھ رہتی ہیں؟",
    options: [
      AssessmentOption(emoji: "🫶", englishText: "My partner and baby", urduText: "اپنے شریکِ حیات اور بچے کے ساتھ"),
      AssessmentOption(emoji: "🏡", englishText: "My extended family", urduText: "اپنے خاندان کے دوسرے افراد کے ساتھ"),
      AssessmentOption(emoji: "🌳", englishText: "My parents/family", urduText: "اپنے والدین / خاندان کے ساتھ"),
      AssessmentOption(emoji: "🪺", englishText: "Just me and my baby", urduText: "صرف میں اور میرا بچہ"),
      AssessmentOption(emoji: "🏕️", englishText: "Mostly by myself", urduText: "زیادہ تر اکیلی"),
      AssessmentOption(emoji: "🏘️", englishText: "Another arrangement", urduText: "کوئی اور صورتحال"),
    ],
  ),
  // SECTION 2 — HOW YOU FEEL
  const AssessmentQuestion(
    id: 4,
    section: "How You Feel 🌦️",
    englishQuestion: "If your feelings today were weather, what would they be?",
    urduQuestion: "اگر آج آپ کے جذبات موسم کی طرح ہوتے تو وہ کیسے ہوتے؟",
    options: [
      AssessmentOption(emoji: "🌞", englishText: "Clear skies — I feel good", urduText: "صاف آسمان — میں اچھا محسوس کر رہی ہوں"),
      AssessmentOption(emoji: "🌤️", englishText: "A little cloudy — I'm slightly unsettled", urduText: "ہلکے بادل — میں تھوڑی پریشان ہوں"),
      AssessmentOption(emoji: "🌦️", englishText: "Changing weather — I have mixed feelings", urduText: "بدلتا ہوا موسم — میرے جذبات ملے جلے ہیں"),
      AssessmentOption(emoji: "🌧️", englishText: "Heavy rain — I'm feeling low", urduText: "تیز بارش — میں اداس محسوس کر رہی ہوں"),
      AssessmentOption(emoji: "⛈️", englishText: "A storm — I'm really struggling", urduText: "طوفان — میں بہت مشکل محسوس کر رہی ہوں"),
    ],
  ),
  const AssessmentQuestion(
    id: 5,
    section: "How You Feel 🌦️",
    englishQuestion: "Which feeling has been closest to you lately?",
    urduQuestion: "حال ہی میں آپ کے سب سے قریب کون سا احساس رہا ہے؟",
    options: [
      AssessmentOption(emoji: "😌", englishText: "Peaceful", urduText: "پُرسکون"),
      AssessmentOption(emoji: "🥹", englishText: "Emotionally sensitive", urduText: "جذباتی طور پر حساس"),
      AssessmentOption(emoji: "😔", englishText: "Sad", urduText: "اداس"),
      AssessmentOption(emoji: "😟", englishText: "Worried", urduText: "پریشان"),
      AssessmentOption(emoji: "😣", englishText: "Overwhelmed", urduText: "بہت زیادہ بوجھ محسوس کرنا"),
      AssessmentOption(emoji: "😤", englishText: "Irritated", urduText: "چڑچڑا پن"),
      AssessmentOption(emoji: "😶‍🌫️", englishText: "Numb / disconnected", urduText: "بے حسی / جذباتی دوری"),
      AssessmentOption(emoji: "😵‍💫", englishText: "All over the place", urduText: "ذہنی الجھن / خیالات کا بکھراؤ"),
    ],
  ),
  const AssessmentQuestion(
    id: 6,
    section: "How You Feel 🌦️",
    englishQuestion: "How often do you enjoy things you normally like?",
    urduQuestion: "آپ کو اپنی پسندیدہ چیزوں سے کتنی بار لطف آتا ہے؟",
    options: [
      AssessmentOption(emoji: "🥰", englishText: "Almost always", urduText: "تقریباً ہمیشہ"),
      AssessmentOption(emoji: "😊", englishText: "Most of the time", urduText: "زیادہ تر"),
      AssessmentOption(emoji: "🙂", englishText: "Sometimes", urduText: "کبھی کبھی"),
      AssessmentOption(emoji: "😕", englishText: "Rarely", urduText: "بہت کم"),
      AssessmentOption(emoji: "😔", englishText: "Almost never", urduText: "تقریباً کبھی نہیں"),
      AssessmentOption(emoji: "😶‍🌫️", englishText: "I don't really feel much enjoyment anymore", urduText: "اب مجھے زیادہ چیزوں میں خوشی محسوس نہیں ہوتی"),
    ],
  ),
  const AssessmentQuestion(
    id: 7,
    section: "How You Feel 🌦️",
    englishQuestion: "How much do you feel like yourself these days?",
    urduQuestion: "آپ آج کل خود کو کتنا پہلے جیسا محسوس کرتی ہیں؟",
    options: [
      AssessmentOption(emoji: "🪞", englishText: "Very much myself", urduText: "میں خود کو بالکل پہلے جیسا محسوس کرتی ہوں"),
      AssessmentOption(emoji: "🌸", englishText: "Mostly myself", urduText: "زیادہ تر خود جیسا محسوس کرتی ہوں"),
      AssessmentOption(emoji: "🌫️", englishText: "A little disconnected from myself", urduText: "خود سے تھوڑی دوری محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🫧", englishText: "Very different from myself", urduText: "خود کو بہت مختلف محسوس کرتی ہوں"),
      AssessmentOption(emoji: "🧩", englishText: "I'm not sure anymore", urduText: "مجھے خود بھی یقین نہیں"),
    ],
  ),
  // SECTION 3 — ENERGY & DAILY LIFE
  const AssessmentQuestion(
    id: 8,
    section: "Energy & Daily Life 🔋",
    englishQuestion: "If your energy were a battery, how full would it be?",
    urduQuestion: "اگر آپ کی توانائی ایک بیٹری ہوتی تو وہ کتنی بھری ہوتی؟",
    options: [
      AssessmentOption(emoji: "⚡", englishText: "Buzzing with energy", urduText: "بہت زیادہ توانائی محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🔋", englishText: "Good charge", urduText: "اچھی توانائی ہے"),
      AssessmentOption(emoji: "🪫", englishText: "Running low", urduText: "توانائی کم ہو رہی ہے"),
      AssessmentOption(emoji: "🕯️", englishText: "Barely enough", urduText: "بمشکل توانائی ہے"),
      AssessmentOption(emoji: "🫗", englishText: "Completely drained", urduText: "بالکل ختم / نڈھال"),
    ],
  ),
  const AssessmentQuestion(
    id: 9,
    section: "Energy & Daily Life 🔋",
    englishQuestion: "How difficult do everyday tasks feel lately?",
    urduQuestion: "آج کل روزمرہ کے کام آپ کو کتنے مشکل محسوس ہوتے ہیں؟",
    options: [
      AssessmentOption(emoji: "🛼", englishText: "Easy — I manage normally", urduText: "آسان — میں معمول کے مطابق کر لیتی ہوں"),
      AssessmentOption(emoji: "🧺", englishText: "A little effort", urduText: "تھوڑی محنت لگتی ہے"),
      AssessmentOption(emoji: "🪵", englishText: "Quite heavy", urduText: "کافی مشکل / بوجھل"),
      AssessmentOption(emoji: "🧗‍♀️", englishText: "Very difficult", urduText: "بہت مشکل"),
      AssessmentOption(emoji: "🧱", englishText: "Everything feels like a wall", urduText: "ہر کام ایک دیوار جیسا لگتا ہے"),
    ],
  ),
  const AssessmentQuestion(
    id: 10,
    section: "Energy & Daily Life 🔋",
    englishQuestion: "How easy is it for you to concentrate?",
    urduQuestion: "کسی کام پر توجہ مرکوز کرنا آپ کے لیے کتنا آسان ہے؟",
    options: [
      AssessmentOption(emoji: "🤓", englishText: "Very easy", urduText: "بہت آسان"),
      AssessmentOption(emoji: "🙂", englishText: "Usually easy", urduText: "عام طور پر آسان"),
      AssessmentOption(emoji: "😕", englishText: "I lose focus sometimes", urduText: "کبھی کبھی توجہ ہٹ جاتی ہے"),
      AssessmentOption(emoji: "😵‍💫", englishText: "My thoughts jump everywhere", urduText: "میرے خیالات ہر طرف بھٹکتے ہیں"),
      AssessmentOption(emoji: "😣", englishText: "It's very difficult", urduText: "بہت مشکل ہے"),
      AssessmentOption(emoji: "😶‍🌫️", englishText: "I can barely concentrate", urduText: "میں بمشکل توجہ دے پاتی ہوں"),
    ],
  ),
  // SECTION 4 — SLEEP
  const AssessmentQuestion(
    id: 11,
    section: "Sleep 🌙",
    englishQuestion: "How has your sleep been lately?",
    urduQuestion: "آج کل آپ کی نیند کیسی رہتی ہے؟",
    options: [
      AssessmentOption(emoji: "🛌", englishText: "Restful", urduText: "پُرسکون / اچھی نیند"),
      AssessmentOption(emoji: "🌙", englishText: "Mostly okay", urduText: "زیادہ تر ٹھیک"),
      AssessmentOption(emoji: "🕰️", englishText: "Too little sleep", urduText: "نیند بہت کم ہوتی ہے"),
      AssessmentOption(emoji: "🔄", englishText: "Interrupted sleep", urduText: "بار بار نیند ٹوٹتی ہے"),
      AssessmentOption(emoji: "🌀", englishText: "My mind won't switch off", urduText: "میرے خیالات رکنے کا نام نہیں لیتے"),
      AssessmentOption(emoji: "🫠", englishText: "I wake up exhausted", urduText: "جاگنے کے بعد بھی بہت تھکن ہوتی ہے"),
    ],
  ),
  const AssessmentQuestion(
    id: 12,
    section: "Sleep 🌙",
    englishQuestion: "What is the biggest reason your sleep is difficult?",
    urduQuestion: "آپ کی نیند میں سب سے بڑی مشکل کی وجہ کیا ہے؟",
    options: [
      AssessmentOption(emoji: "🍼", englishText: "My baby wakes me", urduText: "میرا بچہ مجھے جگاتا ہے"),
      AssessmentOption(emoji: "🌀", englishText: "My thoughts don't stop", urduText: "میرے خیالات نہیں رکتے"),
      AssessmentOption(emoji: "🫀", englishText: "Worry or anxiety", urduText: "فکر یا بے چینی"),
      AssessmentOption(emoji: "🤕", englishText: "Physical discomfort or pain", urduText: "جسمانی تکلیف یا درد"),
      AssessmentOption(emoji: "🧹", englishText: "Household responsibilities", urduText: "گھر کی ذمہ داریاں"),
      AssessmentOption(emoji: "⏰", englishText: "I don't have enough time to sleep", urduText: "میرے پاس سونے کے لیے کافی وقت نہیں"),
      AssessmentOption(emoji: "🌙", englishText: "Something else", urduText: "کوئی اور وجہ"),
    ],
  ),
  // SECTION 5 — PHYSICAL WELLBEING
  const AssessmentQuestion(
    id: 13,
    section: "Physical Wellbeing 🧍‍♀️",
    englishQuestion: "How does your body feel most days?",
    urduQuestion: "زیادہ تر دنوں میں آپ کا جسم کیسا محسوس ہوتا ہے؟",
    options: [
      AssessmentOption(emoji: "🌿", englishText: "Comfortable and well", urduText: "آرام دہ اور ٹھیک"),
      AssessmentOption(emoji: "🍃", englishText: "A little tired", urduText: "تھوڑا تھکا ہوا"),
      AssessmentOption(emoji: "🪵", englishText: "Heavy and tired", urduText: "بھاری اور تھکا ہوا"),
      AssessmentOption(emoji: "🪨", englishText: "Achy or uncomfortable", urduText: "درد یا تکلیف محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🫠", englishText: "Completely exhausted", urduText: "بہت زیادہ تھکا ہوا"),
    ],
  ),
  const AssessmentQuestion(
    id: 14,
    section: "Physical Wellbeing 🧍‍♀️",
    englishQuestion: "How much physical discomfort are you experiencing?",
    urduQuestion: "آپ کو کتنی جسمانی تکلیف محسوس ہوتی ہے؟",
    options: [
      AssessmentOption(emoji: "🪷", englishText: "None", urduText: "کوئی تکلیف نہیں"),
      AssessmentOption(emoji: "🌱", englishText: "A little", urduText: "تھوڑی"),
      AssessmentOption(emoji: "🌿", englishText: "Noticeable", urduText: "واضح / قابلِ محسوس"),
      AssessmentOption(emoji: "🌵", englishText: "A lot", urduText: "کافی زیادہ"),
      AssessmentOption(emoji: "🩹", englishText: "Ongoing health problem", urduText: "صحت کا جاری مسئلہ"),
    ],
  ),
  // SECTION 6 — MOTHERHOOD
  const AssessmentQuestion(
    id: 15,
    section: "Motherhood 💗",
    englishQuestion: "Which thought feels most familiar to you?",
    urduQuestion: "ان میں سے کون سا خیال آپ کو سب سے زیادہ اپنا لگتا ہے؟",
    options: [
      AssessmentOption(emoji: "🌱", englishText: "\"I'm learning as I go.\"", urduText: "\"میں آہستہ آہستہ سیکھ رہی ہوں۔\""),
      AssessmentOption(emoji: "🧭", englishText: "\"I think I'm finding my way.\"", urduText: "\"مجھے لگتا ہے کہ میں اپنا راستہ تلاش کر رہی ہوں۔\""),
      AssessmentOption(emoji: "⚖️", englishText: "\"I'm worried I'm not doing enough.\"", urduText: "\"مجھے فکر ہے کہ میں کافی نہیں کر رہی۔\""),
      AssessmentOption(emoji: "🪞", englishText: "\"I feel like I'm failing.\"", urduText: "\"مجھے لگتا ہے کہ میں ناکام ہو رہی ہوں۔\""),
      AssessmentOption(emoji: "🎒", englishText: "\"Everything feels like too much to carry.\"", urduText: "\"مجھے لگتا ہے کہ سب کچھ میرے لیے بہت زیادہ ہے۔\""),
    ],
  ),
  const AssessmentQuestion(
    id: 16,
    section: "Motherhood 💗",
    englishQuestion: "How connected do you feel to your baby?",
    urduQuestion: "آپ اپنے بچے کے ساتھ کتنی قربت محسوس کرتی ہیں؟",
    options: [
      AssessmentOption(emoji: "🫶", englishText: "Very close", urduText: "بہت زیادہ قربت محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🧸", englishText: "Usually close", urduText: "زیادہ تر قربت محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🌗", englishText: "A mixture of feelings", urduText: "ملے جلے جذبات"),
      AssessmentOption(emoji: "🌉", englishText: "Sometimes there feels like a distance", urduText: "کبھی کبھی دوری محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🌫️", englishText: "I often feel emotionally distant", urduText: "اکثر جذباتی دوری محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🧩", englishText: "I'm not sure", urduText: "مجھے یقین نہیں"),
    ],
  ),
  const AssessmentQuestion(
    id: 17,
    section: "Motherhood 💗",
    englishQuestion: "What feels hardest about caring for your baby?",
    urduQuestion: "اپنے بچے کی دیکھ بھال میں آپ کو سب سے مشکل کیا لگتا ہے؟",
    options: [
      AssessmentOption(emoji: "🌙", englishText: "Lack of sleep", urduText: "نیند کی کمی"),
      AssessmentOption(emoji: "🍼", englishText: "Feeding", urduText: "دودھ پلانا / خوراک"),
      AssessmentOption(emoji: "🌊", englishText: "Crying or settling the baby", urduText: "بچے کا رونا یا اسے پرسکون کرنا"),
      AssessmentOption(emoji: "🧭", englishText: "Not knowing what to do", urduText: "یہ نہ جاننا کہ کیا کرنا ہے"),
      AssessmentOption(emoji: "🩺", englishText: "My baby's health", urduText: "میرے بچے کی صحت"),
      AssessmentOption(emoji: "🫂", englishText: "Not having enough help", urduText: "مناسب مدد نہ ہونا"),
      AssessmentOption(emoji: "🎒", englishText: "Everything feels heavy", urduText: "ہر چیز بوجھ محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🌱", englishText: "Nothing particularly difficult", urduText: "کوئی خاص مشکل نہیں"),
    ],
  ),
  // SECTION 7 — SUPPORT
  const AssessmentQuestion(
    id: 18,
    section: "Support 🫂",
    englishQuestion: "Who could you turn to on a difficult day?",
    urduQuestion: "اگر آپ کا دن بہت مشکل گزر رہا ہو تو آپ کس سے بات کریں گی؟",
    options: [
      AssessmentOption(emoji: "🫶", englishText: "My partner", urduText: "اپنے شریکِ حیات سے"),
      AssessmentOption(emoji: "🌷", englishText: "My mother", urduText: "اپنی والدہ سے"),
      AssessmentOption(emoji: "🏡", englishText: "My family", urduText: "اپنے خاندان سے"),
      AssessmentOption(emoji: "☕", englishText: "A friend or sister", urduText: "دوست یا بہن سے"),
      AssessmentOption(emoji: "🩺", englishText: "A healthcare professional", urduText: "کسی ماہرِ صحت سے"),
      AssessmentOption(emoji: "📞", englishText: "Someone else", urduText: "کسی اور سے"),
      AssessmentOption(emoji: "🏝️", englishText: "Nobody", urduText: "میرے پاس کوئی نہیں"),
    ],
  ),
  const AssessmentQuestion(
    id: 19,
    section: "Support 🫂",
    englishQuestion: "How supported do you feel at home?",
    urduQuestion: "آپ کو گھر میں کتنی مدد اور سہارا محسوس ہوتا ہے؟",
    options: [
      AssessmentOption(emoji: "🫂", englishText: "Very supported", urduText: "بہت زیادہ سہارا محسوس ہوتا ہے"),
      AssessmentOption(emoji: "🌷", englishText: "Mostly supported", urduText: "زیادہ تر سہارا ملتا ہے"),
      AssessmentOption(emoji: "🌱", englishText: "Sometimes supported", urduText: "کبھی کبھی سہارا ملتا ہے"),
      AssessmentOption(emoji: "🪶", englishText: "Barely supported", urduText: "بہت کم سہارا ملتا ہے"),
      AssessmentOption(emoji: "🏝️", englishText: "I feel alone", urduText: "میں خود کو اکیلا محسوس کرتی ہوں"),
    ],
  ),
  const AssessmentQuestion(
    id: 20,
    section: "Support 🫂",
    englishQuestion: "What kind of support do you need most?",
    urduQuestion: "آپ کو اس وقت سب سے زیادہ کس قسم کی مدد کی ضرورت ہے؟",
    options: [
      AssessmentOption(emoji: "👂", englishText: "Someone to listen to me", urduText: "کوئی میری بات سنے"),
      AssessmentOption(emoji: "👐", englishText: "Practical help", urduText: "عملی مدد"),
      AssessmentOption(emoji: "🫶", englishText: "Emotional comfort", urduText: "جذباتی سہارا"),
      AssessmentOption(emoji: "🧸", englishText: "Help with my baby", urduText: "بچے کی دیکھ بھال میں مدد"),
      AssessmentOption(emoji: "🩺", englishText: "Professional guidance", urduText: "ماہر سے رہنمائی"),
      AssessmentOption(emoji: "💰", englishText: "Financial support", urduText: "مالی مدد"),
      AssessmentOption(emoji: "🌸", englishText: "Time for myself", urduText: "اپنے لیے وقت"),
      AssessmentOption(emoji: "🧩", englishText: "I don't know yet", urduText: "مجھے ابھی معلوم نہیں"),
    ],
  ),
  // SECTION 8 — RELATIONSHIPS
  const AssessmentQuestion(
    id: 21,
    section: "Relationships ❤️",
    englishQuestion: "How would you describe your relationship with your partner?",
    urduQuestion: "آپ اپنے شریکِ حیات کے ساتھ اپنے تعلق کو کیسے بیان کریں گی؟",
    options: [
      AssessmentOption(emoji: "🫶", englishText: "Very close and supportive", urduText: "بہت قریبی اور مددگار"),
      AssessmentOption(emoji: "🌷", englishText: "Mostly good", urduText: "زیادہ تر اچھا"),
      AssessmentOption(emoji: "🌗", englishText: "Mixed", urduText: "ملے جلے"),
      AssessmentOption(emoji: "🌩️", englishText: "Often difficult", urduText: "اکثر مشکل"),
      AssessmentOption(emoji: "🧨", englishText: "Very difficult", urduText: "بہت مشکل"),
      AssessmentOption(emoji: "🪷", englishText: "I don't have a partner", urduText: "میرا کوئی شریکِ حیات نہیں"),
    ],
  ),
  const AssessmentQuestion(
    id: 22,
    section: "Relationships ❤️",
    englishQuestion: "What is currently taking up the most space in your mind?",
    urduQuestion: "اس وقت آپ کے ذہن میں سب سے زیادہ کیا چل رہا ہے؟",
    options: [
      AssessmentOption(emoji: "🍼", englishText: "My baby", urduText: "میرا بچہ"),
      AssessmentOption(emoji: "❤️", englishText: "My relationship", urduText: "میرا رشتہ"),
      AssessmentOption(emoji: "🏠", englishText: "Family problems", urduText: "خاندانی مسائل"),
      AssessmentOption(emoji: "💰", englishText: "Money", urduText: "مالی مسائل"),
      AssessmentOption(emoji: "🩺", englishText: "My health", urduText: "میری صحت"),
      AssessmentOption(emoji: "💼", englishText: "Work", urduText: "کام"),
      AssessmentOption(emoji: "📚", englishText: "Studies", urduText: "پڑھائی"),
      AssessmentOption(emoji: "🧹", englishText: "Household responsibilities", urduText: "گھر کے کام"),
      AssessmentOption(emoji: "🏝️", englishText: "Loneliness", urduText: "تنہائی"),
      AssessmentOption(emoji: "🌪️", englishText: "Everything at once", urduText: "بہت سی چیزیں ایک ساتھ"),
    ],
  ),
  // SECTION 9 — THOUGHTS & WORRIES
  const AssessmentQuestion(
    id: 23,
    section: "Thoughts & Worries 💭",
    englishQuestion: "When everything becomes quiet, what happens in your mind?",
    urduQuestion: "جب سب کچھ پرسکون ہو جاتا ہے تو آپ کے ذہن میں عموماً کیا ہوتا ہے؟",
    options: [
      AssessmentOption(emoji: "😌", englishText: "My mind becomes peaceful", urduText: "میرا ذہن پرسکون ہو جاتا ہے"),
      AssessmentOption(emoji: "😔", englishText: "I replay things that happened", urduText: "میں گزری ہوئی باتیں سوچتی رہتی ہوں"),
      AssessmentOption(emoji: "😟", englishText: "I worry about my baby", urduText: "مجھے اپنے بچے کی فکر ہونے لگتی ہے"),
      AssessmentOption(emoji: "😰", englishText: "I worry about the future", urduText: "مجھے مستقبل کی فکر ہونے لگتی ہے"),
      AssessmentOption(emoji: "🥺", englishText: "I think about things I did wrong", urduText: "میں اپنی غلطیوں کے بارے میں سوچتی ہوں"),
      AssessmentOption(emoji: "😵‍💫", englishText: "My thoughts race everywhere", urduText: "میرے خیالات بہت تیزی سے چلنے لگتے ہیں"),
      AssessmentOption(emoji: "😶‍🌫️", englishText: "I feel empty or numb", urduText: "میں خالی پن یا بے حسی محسوس کرتی ہوں"),
    ],
  ),
  const AssessmentQuestion(
    id: 24,
    section: "Thoughts & Worries 💭",
    englishQuestion: "Which thought about yourself feels closest lately?",
    urduQuestion: "حال ہی میں اپنے بارے میں کون سا خیال آپ کے سب سے قریب رہا ہے؟",
    options: [
      AssessmentOption(emoji: "🌱", englishText: "\"I'm growing.\"", urduText: "\"میں آگے بڑھ رہی ہوں۔\""),
      AssessmentOption(emoji: "🌤️", englishText: "\"I'm doing okay.\"", urduText: "\"میں ٹھیک کر رہی ہوں۔\""),
      AssessmentOption(emoji: "⚖️", englishText: "\"I'm not doing enough.\"", urduText: "\"میں کافی نہیں کر رہی۔\""),
      AssessmentOption(emoji: "🪞", englishText: "\"I'm not good enough.\"", urduText: "\"میں کافی اچھی نہیں ہوں۔\""),
      AssessmentOption(emoji: "🎒", englishText: "\"I can't carry everything.\"", urduText: "\"میں سب کچھ نہیں سنبھال سکتی۔\""),
      AssessmentOption(emoji: "🫂", englishText: "\"I need help.\"", urduText: "\"مجھے مدد کی ضرورت ہے۔\""),
      AssessmentOption(emoji: "🧩", englishText: "\"I don't know.\"", urduText: "\"مجھے معلوم نہیں۔\""),
    ],
  ),
  // SECTION 10 — MENTAL HEALTH HISTORY
  const AssessmentQuestion(
    id: 25,
    section: "Wellbeing History 🧠",
    englishQuestion: "Before motherhood, how would you describe your mental wellbeing?",
    urduQuestion: "ماں بننے سے پہلے آپ اپنی ذہنی صحت کو کیسے بیان کریں گی؟",
    options: [
      AssessmentOption(emoji: "😌", englishText: "Mostly good", urduText: "زیادہ تر اچھی"),
      AssessmentOption(emoji: "🙂", englishText: "Some difficult periods", urduText: "کبھی کبھار مشکل وقت آتا تھا"),
      AssessmentOption(emoji: "😔", englishText: "Frequently difficult", urduText: "اکثر مشکل رہتی تھی"),
      AssessmentOption(emoji: "🥺", englishText: "I sought professional help", urduText: "میں نے ماہر سے مدد لی"),
      AssessmentOption(emoji: "💊", englishText: "I received treatment or medication", urduText: "میں نے علاج یا دوا لی"),
      AssessmentOption(emoji: "🤷🏻‍♀️", englishText: "I'm not sure", urduText: "مجھے یقین نہیں"),
    ],
  ),
  const AssessmentQuestion(
    id: 26,
    section: "Wellbeing History 🧠",
    englishQuestion: "Which of these have you experienced before?",
    urduQuestion: "ان میں سے آپ کو پہلے کس چیز کا سامنا رہا ہے؟",
    options: [
      AssessmentOption(emoji: "🌧️", englishText: "Depression", urduText: "ڈپریشن"),
      AssessmentOption(emoji: "🌪️", englishText: "Anxiety", urduText: "بے چینی / اضطراب"),
      AssessmentOption(emoji: "🫀", englishText: "Panic attacks", urduText: "گھبراہٹ کے دورے"),
      AssessmentOption(emoji: "🔄", englishText: "Intrusive or unwanted thoughts", urduText: "بار بار آنے والے پریشان کن خیالات"),
      AssessmentOption(emoji: "🔥", englishText: "Severe stress", urduText: "شدید ذہنی دباؤ"),
      AssessmentOption(emoji: "🌱", englishText: "None of these", urduText: "ان میں سے کوئی نہیں"),
      AssessmentOption(emoji: "🧩", englishText: "I'm not sure", urduText: "مجھے یقین نہیں"),
    ],
  ),
  // SECTION 11 — WHAT HELPS YOU
  const AssessmentQuestion(
    id: 27,
    section: "Self-Care & Triggers 🌿",
    englishQuestion: "What usually helps you most on a difficult day?",
    urduQuestion: "مشکل دن میں کون سی چیز عموماً آپ کو سب سے زیادہ بہتر محسوس کرواتی ہے؟",
    options: [
      AssessmentOption(emoji: "🫂", englishText: "Talking to someone", urduText: "کسی سے بات کرنا"),
      AssessmentOption(emoji: "🎧", englishText: "Music", urduText: "موسیقی سننا"),
      AssessmentOption(emoji: "🕌", englishText: "Prayer / spiritual practice", urduText: "دعا / عبادت"),
      AssessmentOption(emoji: "🌳", englishText: "Going outside", urduText: "باہر جانا"),
      AssessmentOption(emoji: "🛌", englishText: "Resting", urduText: "آرام کرنا"),
      AssessmentOption(emoji: "🧴", englishText: "Taking care of myself", urduText: "اپنی دیکھ بھال کرنا"),
      AssessmentOption(emoji: "🧸", englishText: "Spending time with my baby", urduText: "بچے کے ساتھ وقت گزارنا"),
      AssessmentOption(emoji: "🎨", englishText: "Creating something", urduText: "تخلیقی کام کرنا"),
      AssessmentOption(emoji: "😂", englishText: "Something funny", urduText: "کچھ مزاحیہ دیکھنا"),
      AssessmentOption(emoji: "🪷", englishText: "Quiet time alone", urduText: "کچھ دیر اکیلے رہنا"),
      AssessmentOption(emoji: "🧩", englishText: "Nothing really helps", urduText: "کوئی خاص چیز مدد نہیں کرتی"),
    ],
  ),
  const AssessmentQuestion(
    id: 28,
    section: "Self-Care & Triggers 🌿",
    englishQuestion: "What tends to make a difficult day worse?",
    urduQuestion: "کون سی چیز مشکل دن کو مزید مشکل بنا دیتی ہے؟",
    options: [
      AssessmentOption(emoji: "🌙", englishText: "Poor sleep", urduText: "نیند کی کمی"),
      AssessmentOption(emoji: "💸", englishText: "Money worries", urduText: "مالی پریشانیاں"),
      AssessmentOption(emoji: "💔", englishText: "Relationship problems", urduText: "رشتے کے مسائل"),
      AssessmentOption(emoji: "🏠", englishText: "Family pressure", urduText: "خاندان کا دباؤ"),
      AssessmentOption(emoji: "🍼", englishText: "Baby difficulties", urduText: "بچے سے متعلق مشکلات"),
      AssessmentOption(emoji: "🗣️", englishText: "Criticism from others", urduText: "دوسروں کی تنقید"),
      AssessmentOption(emoji: "🧹", englishText: "Household work", urduText: "گھر کے کام"),
      AssessmentOption(emoji: "📱", englishText: "Social media", urduText: "سوشل میڈیا"),
      AssessmentOption(emoji: "🌀", englishText: "Overthinking", urduText: "بہت زیادہ سوچنا"),
      AssessmentOption(emoji: "🏝️", englishText: "Being alone", urduText: "اکیلا ہونا"),
      AssessmentOption(emoji: "🌪️", englishText: "Everything at once", urduText: "سب کچھ ایک ساتھ"),
    ],
  ),
  // SECTION 12 — YOUR GOALS
  const AssessmentQuestion(
    id: 29,
    section: "Nurture Goals 🎯",
    englishQuestion: "What would you most like NurtureAI to help you with?",
    urduQuestion: "آپ چاہتی ہیں کہ NurtureAI سب سے زیادہ کس چیز میں آپ کی مدد کرے؟",
    options: [
      AssessmentOption(emoji: "🌤️", englishText: "Lift my mood", urduText: "اپنا موڈ بہتر کرنا"),
      AssessmentOption(emoji: "🌪️", englishText: "Calm my anxiety", urduText: "اپنی بے چینی کم کرنا"),
      AssessmentOption(emoji: "🌙", englishText: "Improve my sleep", urduText: "بہتر نیند لینا"),
      AssessmentOption(emoji: "🌀", englishText: "Quiet my overthinking", urduText: "زیادہ سوچنے کو کم کرنا"),
      AssessmentOption(emoji: "🫂", englishText: "Feel less alone", urduText: "کم اکیلا محسوس کرنا"),
      AssessmentOption(emoji: "🧭", englishText: "Feel more confident as a mother", urduText: "ماں ہونے میں زیادہ اعتماد محسوس کرنا"),
      AssessmentOption(emoji: "🧸", englishText: "Feel closer to my baby", urduText: "بچے کے ساتھ زیادہ قربت محسوس کرنا"),
      AssessmentOption(emoji: "⚡", englishText: "Have more energy", urduText: "زیادہ توانائی محسوس کرنا"),
      AssessmentOption(emoji: "🪞", englishText: "Feel better about myself", urduText: "اپنے بارے میں بہتر محسوس کرنا"),
      AssessmentOption(emoji: "🌿", englishText: "Manage stress", urduText: "ذہنی دباؤ کو سنبھالنا"),
      AssessmentOption(emoji: "🧩", englishText: "Understand my feelings better", urduText: "اپنے جذبات کو بہتر سمجھنا"),
    ],
  ),
  // SECTION 13 — HOW NURTURE AI SHOULD TALK
  const AssessmentQuestion(
    id: 30,
    section: "Tone Preference 💬",
    englishQuestion: "How would you like NurtureAI to talk to you?",
    urduQuestion: "آپ چاہتی ہیں کہ NurtureAI آپ سے کس انداز میں بات کرے؟",
    options: [
      AssessmentOption(emoji: "🪷", englishText: "Soft & comforting", urduText: "نرم اور تسلی دینے والا"),
      AssessmentOption(emoji: "🔥", englishText: "Motivating", urduText: "حوصلہ بڑھانے والا"),
      AssessmentOption(emoji: "🧭", englishText: "Practical & clear", urduText: "عملی اور واضح"),
      AssessmentOption(emoji: "🫂", englishText: "Like a supportive friend", urduText: "ایک مددگار دوست کی طرح"),
      AssessmentOption(emoji: "🎈", englishText: "Light & playful", urduText: "ہلکا پھلکا اور خوش مزاج"),
      AssessmentOption(emoji: "📚", englishText: "Informative", urduText: "معلوماتی"),
      AssessmentOption(emoji: "🌙", englishText: "Quiet & gentle", urduText: "خاموش اور نرم"),
    ],
  ),
  const AssessmentQuestion(
    id: 31,
    section: "Tone Preference 💬",
    englishQuestion: "How often should NurtureAI check in with you?",
    urduQuestion: "آپ چاہتی ہیں کہ NurtureAI آپ سے کتنی بار خیریت پوچھے؟",
    options: [
      AssessmentOption(emoji: "🌱", englishText: "Occasionally", urduText: "کبھی کبھار"),
      AssessmentOption(emoji: "🌞", englishText: "Once a day", urduText: "دن میں ایک بار"),
      AssessmentOption(emoji: "🌿", englishText: "A few gentle check-ins", urduText: "دن میں چند مرتبہ نرمی سے"),
      AssessmentOption(emoji: "🏡", englishText: "Only when I open the app", urduText: "صرف جب میں خود ایپ کھولوں"),
      AssessmentOption(emoji: "🔔", englishText: "Remind me", urduText: "مجھے یاد دہانی کروائیں"),
    ],
  ),
  // SECTION 14 — ACCESSIBILITY
  const AssessmentQuestion(
    id: 32,
    section: "Accessibility 🗣️",
    englishQuestion: "How would you prefer to interact with NurtureAI?",
    urduQuestion: "آپ NurtureAI کے ساتھ کس طرح بات چیت کرنا پسند کریں گی؟",
    options: [
      AssessmentOption(emoji: "🎨", englishText: "Pictures & icons", urduText: "تصاویر اور آئیکنز"),
      AssessmentOption(emoji: "⌨️", englishText: "Typing", urduText: "لکھ کر"),
      AssessmentOption(emoji: "🎙️", englishText: "Speaking", urduText: "بول کر"),
      AssessmentOption(emoji: "🔊", englishText: "Listening", urduText: "سن کر"),
      AssessmentOption(emoji: "💬", englishText: "Chatting", urduText: "چیٹ کے ذریعے"),
    ],
  ),
  const AssessmentQuestion(
    id: 33,
    section: "Accessibility 🗣️",
    englishQuestion: "Which language feels most comfortable for you?",
    urduQuestion: "آپ کو کون سی زبان زیادہ آسان محسوس ہوتی ہے؟",
    options: [
      AssessmentOption(emoji: "🌙", englishText: "Urdu — اردو", urduText: "Urdu — اردو"),
      AssessmentOption(emoji: "☀️", englishText: "English — انگریزی", urduText: "English — انگریزی"),
      AssessmentOption(emoji: "🌗", englishText: "Both — دونوں", urduText: "Both — دونوں"),
    ],
  ),
  // SECTION 15 — SAFETY
  const AssessmentQuestion(
    id: 34,
    section: "Safety 🚨",
    englishQuestion: "When things become very difficult, have you recently had thoughts about not wanting to be alive or hurting yourself?",
    urduQuestion: "جب حالات بہت مشکل ہو جاتے ہیں، کیا حال ہی میں آپ کے ذہن میں زندہ نہ رہنے یا خود کو نقصان پہنچانے کے خیالات آئے ہیں؟",
    options: [
      AssessmentOption(emoji: "🌿", englishText: "No, I haven't had these thoughts", urduText: "نہیں، مجھے ایسے خیالات نہیں آئے"),
      AssessmentOption(emoji: "🌧️", englishText: "Sometimes I feel that I don't want to be here anymore", urduText: "کبھی کبھی مجھے لگتا ہے کہ میں مزید یہاں نہیں رہنا چاہتی"),
      AssessmentOption(emoji: "🩹", englishText: "I've thought about hurting myself", urduText: "مجھے خود کو نقصان پہنچانے کے خیالات آئے ہیں"),
      AssessmentOption(emoji: "🚨", englishText: "I don't feel safe right now", urduText: "میں اس وقت خود کو محفوظ محسوس نہیں کرتی"),
    ],
  ),
];

class InitialQuestionnaireScreen extends StatefulWidget {
  const InitialQuestionnaireScreen({super.key});

  @override
  State<InitialQuestionnaireScreen> createState() => _InitialQuestionnaireScreenState();
}

class _InitialQuestionnaireScreenState extends State<InitialQuestionnaireScreen> {
  // Screen views: 0 = Intro, 1 = Active Assessment, 2 = Completion summary, 3 = Crisis/Safety screen
  int _viewState = 0;

  // Language display configuration: 'Both', 'English', 'Urdu'
  String _selectedLanguageMode = 'Both';

  // Question Queue Management
  List<int> _currentQueue = [];
  int _currentIndexInQueue = 0;
  final Map<int, int> _answers = {};

  // Mock Text-To-Speech (TTS) Simulation state
  bool _ttsIsPlaying = false;
  String _ttsPlayingText = '';
  Timer? _ttsTimer;

  void _navigateBackToHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const HomeDashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 200),
        ),
      );
    }
  }

  // Starts the assessment, sets up the initial queue of core questions
  void _startAssessment() {
    setState(() {
      _answers.clear();
      _currentIndexInQueue = 0;
      _currentQueue = [1, 2, 3, 4, 5, 8, 16, 19, 22]; // Core baseline
      _viewState = 1;
      _ttsIsPlaying = false;
    });
  }

  // Re-evaluates queue dynamically as answers are selected
  void _updateDynamicQueue() {
    // Standard starting queue
    List<int> q = [1, 2, 3];

    // Section 2: How you feel core
    q.addAll([4, 5]);

    // Triggers from core questions
    bool heavyDay = false;
    if (_answers.containsKey(4)) {
      int ans4 = _answers[4]!;
      if (ans4 == 3 || ans4 == 4) heavyDay = true; // Heavy rain or Storm
    }
    if (_answers.containsKey(5)) {
      int ans5 = _answers[5]!;
      if (ans5 == 2 || ans5 == 4 || ans5 == 6) heavyDay = true; // Sad, Overwhelmed, Numb
    }

    if (heavyDay) {
      q.addAll([6, 7]);
    }

    // Section 3: Energy core
    q.add(8);
    bool energyLow = false;
    if (_answers.containsKey(8)) {
      int ans8 = _answers[8]!;
      if (ans8 == 2 || ans8 == 3 || ans8 == 4) energyLow = true; // Low / Barely / Drained
    }

    // Triggers for racing thoughts
    bool racingThoughts = false;
    if (_answers.containsKey(5)) {
      int ans5 = _answers[5]!;
      if (ans5 == 3 || ans5 == 7) racingThoughts = true; // Worried, All over the place
    }
    if (_answers.containsKey(22)) {
      int ans22 = _answers[22]!;
      if (ans22 == 9) racingThoughts = true; // Everything at once
    }

    if (energyLow) {
      q.add(9); // Tasks difficulty
    }
    if (racingThoughts || energyLow) {
      q.add(10); // Concentration
    }

    // Section 4: Sleep follow-ups
    if (energyLow) {
      q.add(11); // Sleep lately
      if (_answers.containsKey(11)) {
        int ans11 = _answers[11]!;
        if (ans11 != 0 && ans11 != 1) { // Not Restful or Mostly okay
          q.add(12); // sleep reason
        }
      }
    }

    // Section 5: Physical
    if (energyLow) {
      q.addAll([13, 14]);
    }

    // Section 6: Motherhood
    if (heavyDay) {
      q.add(15);
    }
    q.add(16); // Baby connection
    bool bondingStruggle = false;
    if (_answers.containsKey(16)) {
      int ans16 = _answers[16]!;
      if (ans16 != 0 && ans16 != 1) bondingStruggle = true;
    }
    if (bondingStruggle) {
      q.add(17);
    }

    // Section 7: Support
    q.add(19); // Support at home
    bool lowSupport = false;
    if (_answers.containsKey(19)) {
      int ans19 = _answers[19]!;
      if (ans19 == 3 || ans19 == 4) lowSupport = true; // Barely / Alone
    }

    if (lowSupport) {
      q.addAll([18, 20]);
    }

    // Section 8: Relationships
    if (lowSupport) {
      q.add(21);
    }
    q.add(22); // Space in mind

    // Section 9: Thoughts / worries
    if (racingThoughts || heavyDay) {
      q.addAll([23, 24]);
    }

    // Section 10: History
    if (heavyDay || racingThoughts) {
      q.add(25);
      if (_answers.containsKey(25)) {
        int ans25 = _answers[25]!;
        if (ans25 != 0) { // Not mostly good
          q.add(26);
        }
      }
    }

    // Section 11, 12, 13, 14, 15: Core closing
    q.addAll([27, 28, 29, 30, 31, 32, 33, 34]);

    setState(() {
      _currentQueue = q;
    });
  }

  // Toggles TTS simulation for a given string
  void _playTtsSimulation(String englishText, String urduText) {
    _ttsTimer?.cancel();
    String speakingText;
    if (_selectedLanguageMode == 'English') {
      speakingText = englishText;
    } else if (_selectedLanguageMode == 'Urdu') {
      speakingText = urduText;
    } else {
      speakingText = "$englishText. $urduText";
    }

    setState(() {
      _ttsIsPlaying = true;
      _ttsPlayingText = speakingText;
    });

    _ttsTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _ttsIsPlaying = false;
        });
      }
    });
  }

  void _onOptionSelected(int questionId, int optionIndex) {
    setState(() {
      _answers[questionId] = optionIndex;
    });
    _updateDynamicQueue();
  }

  void _nextQuestion() {
    final currentQuestionId = _currentQueue[_currentIndexInQueue];
    if (!_answers.containsKey(currentQuestionId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedLanguageMode == 'Urdu'
                ? "براہ کرم آگے بڑھنے کے لیے ایک جواب منتخب کریں"
                : "Please select an option to proceed",
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          ),
          duration: const Duration(seconds: 1),
          backgroundColor: const Color(0xFFE07A7F),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }

    // Dynamic Language Preference Update on Q33 Answer
    if (currentQuestionId == 33) {
      int? languageAns = _answers[33];
      if (languageAns == 0) {
        _selectedLanguageMode = 'Urdu';
      } else if (languageAns == 1) {
        _selectedLanguageMode = 'English';
      } else {
        _selectedLanguageMode = 'Both';
      }
    }

    // Check Safety Pathway trigger on Q34
    if (currentQuestionId == 34) {
      _saveAssessmentResult();
      int safetyAnswerIndex = _answers[34]!;
      if (safetyAnswerIndex != 0) {
        // Trigger Safety pathway view
        setState(() {
          _viewState = 3;
          _ttsIsPlaying = false;
        });
      } else {
        // Normal completion summary
        setState(() {
          _viewState = 2;
          _ttsIsPlaying = false;
        });
      }
      return;
    }

    if (_currentIndexInQueue < _currentQueue.length - 1) {
      setState(() {
        _currentIndexInQueue++;
        _ttsIsPlaying = false;
      });
    } else {
      _saveAssessmentResult();
      setState(() {
        _viewState = 2;
        _ttsIsPlaying = false;
      });
    }
  }

  void _saveAssessmentResult() {
    try {
      final result = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: Map<int, int>.from(_answers),
      );
      LocalInitialQuestionnaireRepository().saveResult(result).catchError((e) {
        debugPrint('Error saving initial questionnaire result: $e');
      });
    } catch (e) {
      debugPrint('Error evaluating questionnaire responses: $e');
    }
  }

  void _previousQuestion() {
    if (_currentIndexInQueue > 0) {
      setState(() {
        _currentIndexInQueue--;
        _ttsIsPlaying = false;
      });
    } else {
      setState(() {
        _viewState = 0; // Return to intro
      });
    }
  }

  // Get current active section metadata progress index
  double _getSectionProgress() {
    if (_currentQueue.isEmpty) return 0.0;
    return (_currentIndexInQueue + 1) / _currentQueue.length;
  }

  @override
  void dispose() {
    _ttsTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE7DF),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 430,
            maxHeight: 932,
          ),
          width: double.infinity,
          height: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFFAF6EE), // Exact warm off-white cream
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // --- Background Floral & Shapes Layers ---
              Positioned(
                top: -45,
                left: -35,
                width: 420,
                height: 420,
                child: Opacity(
                  opacity: 0.28,
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                  ),
                ),
              ),
              Positioned(
                top: 150,
                right: -15,
                width: 320,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/lets_talk_top_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 340,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/lets_talk_bottom_vector.png',
                    fit: BoxFit.fill,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),

              // --- Foreground content switch by ViewState ---
              SafeArea(
                child: _buildMainContent(),
              ),

              // --- Floating Speech Wave Overlay ---
              if (_ttsIsPlaying) _buildTtsWaveOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_viewState) {
      case 0:
        return _buildIntroView();
      case 1:
        return _buildAssessmentView();
      case 2:
        return _buildCompletionView();
      case 3:
        return _buildCrisisView();
      default:
        return _buildIntroView();
    }
  }

  // --- 1. Intro Screen View ---
  Widget _buildIntroView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C302E), size: 18),
                  onPressed: _navigateBackToHome,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            "initial\nquestionnaire",
            style: GoogleFonts.cormorantGaramond(
              fontSize: 44,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF233B27),
              height: 1.05,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "I'll ask a few\nquestions to\nunderstand how\nyou're feeling.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2C302E),
              height: 1.30,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "This warm, conversational baseline check helps tailor NurtureAI support to your unique needs, completely dynamically.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: const Color(0xFF5A665E),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 28),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE07A7F).withValues(alpha: 0.30),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _startAssessment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE07A7F),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'start conversation',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 17.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 15),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Assessment Wizard View ---
  Widget _buildAssessmentView() {
    if (_currentQueue.isEmpty || _currentIndexInQueue >= _currentQueue.length) {
      return const SizedBox.shrink();
    }

    final questionId = _currentQueue[_currentIndexInQueue];
    // Find the question object
    final question = kAssessmentQuestions.firstWhere((q) => q.id == questionId);
    final selectedOptionIndex = _answers[questionId];

    // Determine layout: Grid for short options, List for longer options
    bool useVerticalListLayout = false;
    for (var option in question.options) {
      if (option.englishText.length > 20 || option.urduText.length > 20) {
        useVerticalListLayout = true;
        break;
      }
    }
    // Also force Q34 to use vertical lists because of unique alert cards
    if (question.id == 34) {
      useVerticalListLayout = true;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Wizard controls
          _buildAssessmentHeader(),
          const SizedBox(height: 12),

          // Adaptive horizontal progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _getSectionProgress(),
              minHeight: 5,
              backgroundColor: const Color(0xFFE2DDD5),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF849467)),
            ),
          ),
          const SizedBox(height: 16),

          // Question section tag + conversational text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF849467).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  question.section,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF233B27),
                  ),
                ),
              ),
              // TTS Button next to question
              IconButton(
                icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF849467), size: 24),
                onPressed: () => _playTtsSimulation(question.englishQuestion, question.urduQuestion),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Bilingual Question Prompt Card
          _buildBilingualQuestionPrompt(question),
          const SizedBox(height: 18),

          // Question MCQ Options
          Expanded(
            child: useVerticalListLayout
                ? _buildVerticalOptionsList(question, selectedOptionIndex)
                : _buildGridOptionsList(question, selectedOptionIndex),
          ),
          const SizedBox(height: 14),

          // Footer buttons: Back & Next
          _buildAssessmentFooter(selectedOptionIndex),
        ],
      ),
    );
  }

  Widget _buildAssessmentHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C302E), size: 18),
          onPressed: _previousQuestion,
        ),
        // Faded language control switcher buttons
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFEBE6DD),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageTab('English', 'EN'),
              _buildLanguageTab('Both', 'EN+UR'),
              _buildLanguageTab('Urdu', 'اردو'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageTab(String value, String label) {
    final isActive = _selectedLanguageMode == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLanguageMode = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isActive
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 1))]
              : [],
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: isActive ? const Color(0xFF2C302E) : const Color(0xFF7A827D),
          ),
        ),
      ),
    );
  }

  Widget _buildBilingualQuestionPrompt(AssessmentQuestion question) {
    final showEng = _selectedLanguageMode == 'English' || _selectedLanguageMode == 'Both';
    final showUrdu = _selectedLanguageMode == 'Urdu' || _selectedLanguageMode == 'Both';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.70),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showEng)
            Text(
              question.englishQuestion,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF233B27),
                height: 1.25,
              ),
            ),
          if (showEng && showUrdu) const SizedBox(height: 8),
          if (showUrdu)
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                question.urduQuestion,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF233B27),
                  height: 1.35,
                  fontFamily: 'sans-serif',
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Large MCQ grid layout (2 Columns)
  Widget _buildGridOptionsList(AssessmentQuestion question, int? selectedOptionIndex) {
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.15,
      ),
      itemCount: question.options.length,
      itemBuilder: (context, index) {
        final option = question.options[index];
        final isSelected = selectedOptionIndex == index;
        return _buildMcqCard(question, option, index, isSelected, isGrid: true);
      },
    );
  }

  // Large MCQ list layout (1 Column)
  Widget _buildVerticalOptionsList(AssessmentQuestion question, int? selectedOptionIndex) {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: question.options.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final option = question.options[index];
        final isSelected = selectedOptionIndex == index;
        return _buildMcqCard(question, option, index, isSelected, isGrid: false);
      },
    );
  }

  // Reusable MCQ Option card builder
  Widget _buildMcqCard(AssessmentQuestion question, AssessmentOption option, int index, bool isSelected, {required bool isGrid}) {
    final showEng = _selectedLanguageMode == 'English' || _selectedLanguageMode == 'Both';
    final showUrdu = _selectedLanguageMode == 'Urdu' || _selectedLanguageMode == 'Both';

    // Different theme styling for safety question Q34
    final isSafetyQuestion = question.id == 34;
    Color activeBgColor = isSafetyQuestion ? const Color(0xFFFDECEE) : const Color(0xFFF1F5EE);
    Color activeBorderColor = isSafetyQuestion ? const Color(0xFFE07A7F) : const Color(0xFF849467);
    Color idleBorderColor = isSafetyQuestion ? const Color(0xFFE8E2D7) : const Color(0xFFEEE8DF);

    return InkWell(
      onTap: () => _onOptionSelected(question.id, index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? activeBgColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeBorderColor : idleBorderColor,
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: activeBorderColor.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 4))]
              : [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: isGrid
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Large Emoji
                  Text(option.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 8),
                  if (showEng)
                    Text(
                      option.englishText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: const Color(0xFF2C302E),
                      ),
                    ),
                  if (showUrdu)
                    Text(
                      option.urduText,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4C524F),
                        fontFamily: 'sans-serif',
                      ),
                    ),
                ],
              )
            : Row(
                children: [
                  // Large Emoji Left side
                  Text(option.emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (showEng)
                          Text(
                            option.englishText,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              color: const Color(0xFF2C302E),
                            ),
                          ),
                        if (showUrdu)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              option.urduText,
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4C524F),
                                fontFamily: 'sans-serif',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Row TTS sound button
                  IconButton(
                    icon: const Icon(Icons.volume_down_rounded, color: Color(0xFFA5ACA8), size: 20),
                    onPressed: () => _playTtsSimulation(option.englishText, option.urduText),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildAssessmentFooter(int? selectedOptionIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OutlinedButton(
          onPressed: _previousQuestion,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFF849467), width: 1.2),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: Text(
            _selectedLanguageMode == 'Urdu' ? "پیچھے" : "Back",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF849467),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF849467).withValues(alpha: selectedOptionIndex != null ? 0.20 : 0.0),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _nextQuestion,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF849467),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _selectedLanguageMode == 'Urdu' ? "آگے" : "Next",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- 3. Speech Playback Wave Overlay ---
  Widget _buildTtsWaveOverlay() {
    return Positioned(
      bottom: 24,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF2C3E2D), // Deep dark green banner
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 15, offset: const Offset(0, 5)),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.volume_up_rounded, color: Color(0xFFFFF0F1), size: 24),
              const SizedBox(width: 12),
              // Animated pulsing visual dots represent sound waves
              const _TtsWaveformAnimation(),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _ttsPlayingText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.stop_circle_rounded, color: Color(0xFFE07A7F), size: 26),
                onPressed: () {
                  setState(() {
                    _ttsIsPlaying = false;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 4. Normal Completion Screen ---
  Widget _buildCompletionView() {
    // Evaluate full profile dynamically from the centralized mapping service
    final result = InitialQuestionnaireMappingService.evaluateResponses(
      rawResponses: Map<int, int>.from(_answers),
    );

    // Identify top support domain signals
    final topSignals = result.domainProfile.topDomainSignals(limit: 3)
        .where((e) => e.value > 0.15)
        .map((e) => e.key[0].toUpperCase() + e.key.substring(1))
        .toList();

    final supportFocusEng = topSignals.isNotEmpty
        ? topSignals.join(", ")
        : "Balanced Wellbeing";

    // Dynamic emotional climate message based on actual evaluated signals or weather Q4
    String moodSummaryEng = "You are finding your rhythm, mama!";
    String moodSummaryUrdu = "آپ بہت اچھا کام کر رہی ہیں، ماما!";

    if (_answers.containsKey(4) && (_answers[4] == 3 || _answers[4] == 4)) {
      moodSummaryEng = "Lately has felt like heavy rains. We hear you.";
      moodSummaryUrdu = "حالیہ دن بوجھل اور اداس رہے ہیں۔ ہم آپ کے جذبات سمجھتے ہیں۔";
    } else if (result.domainProfile.mood > 0.4 || result.domainProfile.overwhelm > 0.4) {
      moodSummaryEng = "Lately has felt heavy or overwhelming. We hear you.";
      moodSummaryUrdu = "حالیہ دن بوجھل اور مشکل رہے ہیں۔ ہم آپ کے جذبات سمجھتے ہیں۔";
    } else if (result.domainProfile.sleep > 0.4) {
      moodSummaryEng = "Rest and sleep need gentle care right now.";
      moodSummaryUrdu = "اس وقت آرام اور نیند پر توجہ کی ضرورت ہے۔";
    } else if (result.domainProfile.anxiety > 0.4) {
      moodSummaryEng = "A lot has been on your mind lately. We're here for you.";
      moodSummaryUrdu = "حالیہ دنوں میں ذہن پر کافی بوجھ رہا ہے۔ ہم آپ کے ساتھ ہیں۔";
    }

    // Stated Support Needed from Q20
    String supportNeededEng;
    if (_answers.containsKey(20) && _answers[20]! < kAssessmentQuestions[19].options.length) {
      supportNeededEng = kAssessmentQuestions[19].options[_answers[20]!].englishText;
    } else if (topSignals.isNotEmpty) {
      supportNeededEng = "${topSignals.first} Guidance";
    } else {
      supportNeededEng = "Gentle daily support";
    }

    // Stated Goal from Q29
    String? userGoalEng;
    if (_answers.containsKey(29) && _answers[29]! < kAssessmentQuestions[28].options.length) {
      userGoalEng = kAssessmentQuestions[28].options[_answers[29]!].englishText;
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5EE),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text("🌸", style: TextStyle(fontSize: 32)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "baseline complete",
            style: GoogleFonts.cormorantGaramond(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF233B27),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Your wellbeing baseline has been safely recorded to personalize your space in NurtureAI.",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: const Color(0xFF5A665E),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),

          // User baseline summary card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFEEE8DF)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "YOUR PROFILE BASELINE",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF849467),
                    letterSpacing: 0.8,
                  ),
                ),
                const Divider(height: 18),
                _buildSummaryLine("Journey", _answers.containsKey(1) ? kAssessmentQuestions[0].options[_answers[1]!].englishText : "First-time mother"),
                _buildSummaryLine("Baby's Age", _answers.containsKey(2) ? kAssessmentQuestions[1].options[_answers[2]!].englishText : "Set"),
                _buildSummaryLine("Type of Support", supportNeededEng, valueColor: const Color(0xFF849467)),
                _buildSummaryLine("Priority Focus", supportFocusEng),
                if (userGoalEng != null) _buildSummaryLine("Your Goal", userGoalEng),
                const SizedBox(height: 12),

                // Dedicated Emotional Climate Card with Full Wrapping (Zero Truncation)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F7F2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEFE8DD)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "EMOTIONAL CLIMATE",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF849467),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        moodSummaryEng,
                        softWrap: true,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C302E),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          moodSummaryUrdu,
                          textDirection: TextDirection.rtl,
                          softWrap: true,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF7A827D),
                            fontFamily: 'sans-serif',
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Recommended Actions",
              style: GoogleFonts.cormorantGaramond(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF233B27),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Action Items
          _buildCompletionActionItem(
            title: "Check with AI Companion",
            subtitle: "Discuss these results with your compassionate support buddy.",
            icon: Icons.psychology_outlined,
            color: const Color(0xFF849467),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CompanionScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          _buildCompletionActionItem(
            title: "Book a Motherhood Session",
            subtitle: "Talk to expert counselors specializing in maternal care.",
            icon: Icons.forum_outlined,
            color: const Color(0xFFE07A7F),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const TalkSessionsScreen()),
              );
            },
          ),
          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const HomeDashboardScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF849467),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: Text(
                    "Finish to Dashboard",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(String title, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF7A827D),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              softWrap: true,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: valueColor ?? const Color(0xFF2C302E),
                fontWeight: FontWeight.bold,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionActionItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEEE8DF)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF2C302E))),
                  const SizedBox(height: 2),
                  Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: const Color(0xFF7A827D))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFC7C0B5), size: 14),
          ],
        ),
      ),
    );
  }

  // --- 5. Dedicated Safety Pathway / Crisis Screen View ---
  Widget _buildCrisisView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0F1),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.support_agent_rounded, color: Color(0xFFDC6A73), size: 36),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "you are not alone. 🤍",
            style: GoogleFonts.cormorantGaramond(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFB32631),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "ہم آپ کی حفاظت اور سکون چاہتے ہیں۔",
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8F2830),
              fontFamily: 'sans-serif',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Please reach out to these free, confidential, 24/7 helplines right away. Talking to someone can bring light in the darkest moments.",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: const Color(0xFF6B726E),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          // Helpline 1
          _buildHelplineWidget(
            name: "National Maternal Mental Health Hotline",
            urduName: "مادرانہ ذہنی صحت کی قومی ہاٹ لائن",
            number: "1-833-852-6262 (1-833-TLC-MAMA)",
          ),
          const SizedBox(height: 14),

          // Helpline 2
          _buildHelplineWidget(
            name: "988 Suicide & Crisis Lifeline",
            urduName: "988 خودکشی اور بحران لائف لائن",
            number: "Call or Text 988",
          ),
          const SizedBox(height: 28),

          // Emergency Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Simulate phone call action
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Simulating Call Hotline to 988...", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                        backgroundColor: const Color(0xFF2C3E2D),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.phone_rounded, color: Colors.white),
                  label: Text(
                    "Call 988 Now",
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC6A73),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const TalkSessionsScreen()),
                    );
                  },
                  icon: const Icon(Icons.local_hospital_outlined, color: Colors.white),
                  label: Text(
                    "Talk to Therapist",
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF849467),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const HomeDashboardScreen()),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFEEE8DF), width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: Text(
                    "Go to Dashboard",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF7A827D),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHelplineWidget({required String name, required String urduName, required String number}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFF0F1)),
        boxShadow: [BoxShadow(color: const Color(0xFFDC6A73).withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF2C302E))),
          const SizedBox(height: 2),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              urduName,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7A827D),
                fontFamily: 'sans-serif',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            number,
            style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFDC6A73)),
          ),
        ],
      ),
    );
  }
}

// --- Helper Speech Waveform Pulsing Animation ---
class _TtsWaveformAnimation extends StatefulWidget {
  const _TtsWaveformAnimation();

  @override
  State<_TtsWaveformAnimation> createState() => _TtsWaveformAnimationState();
}

class _TtsWaveformAnimationState extends State<_TtsWaveformAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.4, end: 1.0).animate(
            CurvedAnimation(
              parent: _animController,
              curve: Interval(index * 0.15, 1.0, curve: Curves.easeInOut),
            ),
          ),
          child: Container(
            width: 3.5,
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
