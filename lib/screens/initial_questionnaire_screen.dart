import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'home_dashboard_screen.dart';
import 'companion_screen.dart';
import '../repositories/initial_questionnaire_repository.dart';
import '../services/initial_questionnaire_mapping_service.dart';
import '../services/local_storage_service.dart';
import '../services/tts_service.dart';
import '../services/app_language_service.dart';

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
    urduQuestion: "ماں بننے کے حوالے سے آپ کے لیے کون سی بات درست ہے؟",
    options: [
      AssessmentOption(emoji: "🌱", englishText: "First-time mother", urduText: "پہلی بار ماں بنی ہوں"),
      AssessmentOption(emoji: "🌿", englishText: "Mother of one child", urduText: "ایک بچے کی ماں ہوں"),
      AssessmentOption(emoji: "🌳", englishText: "Mother of more than one child", urduText: "ایک سے زیادہ بچوں کی ماں ہوں"),
      AssessmentOption(emoji: "👩‍👧", englishText: "Caring for a child who isn't biologically mine", urduText: "ایسے بچے کو پال رہی ہوں جو میرا اپنا پیدا کیا ہوا نہیں ہے"),
      AssessmentOption(emoji: "🦋", englishText: "Something different", urduText: "کچھ اور صورتحال ہے"),
    ],
  ),
  const AssessmentQuestion(
    id: 2,
    section: "About You 🌱",
    englishQuestion: "How old is your baby?",
    urduQuestion: "آپ کا بچہ کتنے مہینے کا ہے؟",
    options: [
      AssessmentOption(emoji: "🐣", englishText: "Less than 1 month", urduText: "1 مہینے سے چھوٹا"),
      AssessmentOption(emoji: "🍼", englishText: "1–3 months", urduText: "1 سے 3 مہینے"),
      AssessmentOption(emoji: "👶", englishText: "4–6 months", urduText: "4 سے 6 مہینے"),
      AssessmentOption(emoji: "🧸", englishText: "7–9 months", urduText: "7 سے 9 مہینے"),
      AssessmentOption(emoji: "🐥", englishText: "10–12 months", urduText: "10 سے 12 مہینے"),
      AssessmentOption(emoji: "🏃‍♂️", englishText: "More than 1 year", urduText: "1 سال سے بڑا"),
    ],
  ),
  const AssessmentQuestion(
    id: 3,
    section: "About You 🌱",
    englishQuestion: "Who do you usually live with?",
    urduQuestion: "آپ گھر میں کن لوگوں کے ساتھ رہتی ہیں؟",
    options: [
      AssessmentOption(emoji: "🫶", englishText: "My partner and baby", urduText: "اپنے شوہر اور بچے کے ساتھ"),
      AssessmentOption(emoji: "🏡", englishText: "My extended family", urduText: "سسرال یا جوائنٹ فیملی کے ساتھ"),
      AssessmentOption(emoji: "🌳", englishText: "My parents/family", urduText: "اپنے امی ابو / گھر والوں کے ساتھ"),
      AssessmentOption(emoji: "👩‍👦", englishText: "Just me and my baby", urduText: "صرف میں اور میرا بچہ"),
      AssessmentOption(emoji: "👤", englishText: "Mostly by myself", urduText: "زیادہ تر اکیلی"),
      AssessmentOption(emoji: "🏘️", englishText: "Another arrangement", urduText: "کسی اور طرح رہائش ہے"),
    ],
  ),
  // SECTION 2 — HOW YOU FEEL
  const AssessmentQuestion(
    id: 4,
    section: "How You Feel 🌦️",
    englishQuestion: "If your feelings today were weather, what would they be?",
    urduQuestion: "اگر آج آپ کے موڈ کو موسم سے ملایا جائے تو وہ کیسا ہوگا؟",
    options: [
      AssessmentOption(emoji: "🌞", englishText: "Clear skies — I feel good", urduText: "کھلا آسمان — میں اچھا محسوس کر رہی ہوں"),
      AssessmentOption(emoji: "🌤️", englishText: "A little cloudy — I'm slightly unsettled", urduText: "ہلکے بادل — دل تھوڑا بے چین ہے"),
      AssessmentOption(emoji: "🌦️", englishText: "Changing weather — I have mixed feelings", urduText: "بدلتا موسم — ملے جلے جذبات ہیں"),
      AssessmentOption(emoji: "🌧️", englishText: "Heavy rain — I'm feeling low", urduText: "تیز بارش — دل کافی اداس ہے"),
      AssessmentOption(emoji: "⛈️", englishText: "A storm — I'm really struggling", urduText: "طوفان — میں بہت زیادہ مشکل میں ہوں"),
    ],
  ),
  const AssessmentQuestion(
    id: 5,
    section: "How You Feel 🌦️",
    englishQuestion: "Which feeling has been closest to you lately?",
    urduQuestion: "آج کل آپ کو سب سے زیادہ کیسا محسوس ہوتا ہے؟",
    options: [
      AssessmentOption(emoji: "😌", englishText: "Peaceful", urduText: "پُرسکون"),
      AssessmentOption(emoji: "🥹", englishText: "Emotionally sensitive", urduText: "چھوٹی باتوں پر دل بھر آتا ہے"),
      AssessmentOption(emoji: "😔", englishText: "Sad", urduText: "اداس"),
      AssessmentOption(emoji: "😟", englishText: "Worried", urduText: "فکرمند / پریشان"),
      AssessmentOption(emoji: "😣", englishText: "Overwhelmed", urduText: "ذہن پر بہت بوجھ لگتا ہے"),
      AssessmentOption(emoji: "😤", englishText: "Irritated", urduText: "چڑچڑا پن"),
      AssessmentOption(emoji: "😶‍🌫️", englishText: "Numb / disconnected", urduText: "اندر سے سُن یا خالی پن"),
      AssessmentOption(emoji: "😵‍💫", englishText: "All over the place", urduText: "سمجھ نہیں آ رہا کیا ہو رہا ہے"),
    ],
  ),
  const AssessmentQuestion(
    id: 6,
    section: "How You Feel 🌦️",
    englishQuestion: "How often do you enjoy things you normally like?",
    urduQuestion: "جو کام آپ کو پہلے اچھے لگتے تھے، ان میں اب کتنی خوشی ملتی ہے؟",
    options: [
      AssessmentOption(emoji: "🥰", englishText: "Almost always", urduText: "ہمیشہ کی طرح"),
      AssessmentOption(emoji: "😊", englishText: "Most of the time", urduText: "زیادہ تر اچھا لگتا ہے"),
      AssessmentOption(emoji: "🙂", englishText: "Sometimes", urduText: "کبھی کبھی"),
      AssessmentOption(emoji: "😕", englishText: "Rarely", urduText: "بہت کم"),
      AssessmentOption(emoji: "😔", englishText: "Almost never", urduText: "نہ ہونے کے برابر"),
      AssessmentOption(emoji: "😶‍🌫️", englishText: "I don't really feel much enjoyment anymore", urduText: "اب کسی چیز میں خوشی محسوس نہیں ہوتی"),
    ],
  ),
  const AssessmentQuestion(
    id: 7,
    section: "How You Feel 🌦️",
    englishQuestion: "How much do you feel like yourself these days?",
    urduQuestion: "آج کل آپ خود کو کتنا پہلے جیسا محسوس کرتی ہیں؟",
    options: [
      AssessmentOption(emoji: "🌟", englishText: "Very much myself", urduText: "بالکل پہلے جیسی ہوں"),
      AssessmentOption(emoji: "🌸", englishText: "Mostly myself", urduText: "زیادہ تر پہلے جیسی ہی ہوں"),
      AssessmentOption(emoji: "🌫️", englishText: "A little disconnected from myself", urduText: "خود سے تھوڑی دوری محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🧩", englishText: "Very different from myself", urduText: "خود کو بہت بدلا ہوا محسوس کرتی ہوں"),
      AssessmentOption(emoji: "🤔", englishText: "I'm not sure anymore", urduText: "کچھ سمجھ نہیں آ رہا"),
    ],
  ),
  // SECTION 3 — ENERGY & DAILY LIFE
  const AssessmentQuestion(
    id: 8,
    section: "Energy & Daily Life 🔋",
    englishQuestion: "If your energy were a battery, how full would it be?",
    urduQuestion: "اگر آپ کی ہمت اور طاقت ایک بیٹری ہو تو وہ کتنی چارج ہے؟",
    options: [
      AssessmentOption(emoji: "⚡", englishText: "Buzzing with energy", urduText: "فل چارج اور تازہ دم"),
      AssessmentOption(emoji: "🔋", englishText: "Good charge", urduText: "اچھی بھلی ہمت ہے"),
      AssessmentOption(emoji: "🪫", englishText: "Running low", urduText: "طاقت کم ہو رہی ہے"),
      AssessmentOption(emoji: "🕯️", englishText: "Barely enough", urduText: "بس گزارا ہو رہا ہے"),
      AssessmentOption(emoji: "🫗", englishText: "Completely drained", urduText: "بالکل نڈھال اور ختم"),
    ],
  ),
  const AssessmentQuestion(
    id: 9,
    section: "Energy & Daily Life 🔋",
    englishQuestion: "How difficult do everyday tasks feel lately?",
    urduQuestion: "آج کل روز کے عام کام کرنا کتنا مشکل لگتا ہے؟",
    options: [
      AssessmentOption(emoji: "👍", englishText: "Easy — I manage normally", urduText: "آسان — آرام سے کر لیتی ہوں"),
      AssessmentOption(emoji: "🧺", englishText: "A little effort", urduText: "تھوڑی ہمت لگانی پڑتی ہے"),
      AssessmentOption(emoji: "⚖️", englishText: "Quite heavy", urduText: "کافی بوجھ لگتا ہے"),
      AssessmentOption(emoji: "🧗‍♀️", englishText: "Very difficult", urduText: "بہت مشکل لگتا ہے"),
      AssessmentOption(emoji: "🧱", englishText: "Everything feels like a wall", urduText: "ہر چھوٹا کام پہاڑ لگتا ہے"),
    ],
  ),
  const AssessmentQuestion(
    id: 10,
    section: "Energy & Daily Life 🔋",
    englishQuestion: "How easy is it for you to concentrate?",
    urduQuestion: "کسی بات یا کام پر دھیان لگانا کتنا آسان ہے؟",
    options: [
      AssessmentOption(emoji: "🤓", englishText: "Very easy", urduText: "بہت آسان ہے"),
      AssessmentOption(emoji: "🙂", englishText: "Usually easy", urduText: "زیادہ تر دھیان لگ جاتا ہے"),
      AssessmentOption(emoji: "😕", englishText: "I lose focus sometimes", urduText: "کبھی کبھی دھیان ہٹ جاتا ہے"),
      AssessmentOption(emoji: "😵‍💫", englishText: "My thoughts jump everywhere", urduText: "دماغ ہر طرف بھٹکتا رہتا ہے"),
      AssessmentOption(emoji: "😣", englishText: "It's very difficult", urduText: "بہت مشکل ہوتا ہے"),
      AssessmentOption(emoji: "😶‍🌫️", englishText: "I can barely concentrate", urduText: "بالکل دھیان نہیں لگتا"),
    ],
  ),
  // SECTION 4 — SLEEP
  const AssessmentQuestion(
    id: 11,
    section: "Sleep 🌙",
    englishQuestion: "How has your sleep been lately?",
    urduQuestion: "آج کل آپ کی نیند کیسی جا رہی ہے؟",
    options: [
      AssessmentOption(emoji: "🛌", englishText: "Restful", urduText: "پُرسکون اور اچھی"),
      AssessmentOption(emoji: "🌙", englishText: "Mostly okay", urduText: "زیادہ تر ٹھیک ہی رہتی ہے"),
      AssessmentOption(emoji: "🕰️", englishText: "Too little sleep", urduText: "نیند بہت کم ملتی ہے"),
      AssessmentOption(emoji: "🔄", englishText: "Interrupted sleep", urduText: "بار بار آنکھ کھلتی ہے"),
      AssessmentOption(emoji: "🌀", englishText: "My mind won't switch off", urduText: "سوچوں کی وجہ سے نیند نہیں آتی"),
      AssessmentOption(emoji: "🥱", englishText: "I wake up exhausted", urduText: "سو کر اٹھنے کے بعد بھی تھکن رہتی ہے"),
    ],
  ),
  const AssessmentQuestion(
    id: 12,
    section: "Sleep 🌙",
    englishQuestion: "What is the biggest reason your sleep is difficult?",
    urduQuestion: "نیند پوری نہ ہونے کی سب سے بڑی وجہ کیا ہے؟",
    options: [
      AssessmentOption(emoji: "🍼", englishText: "My baby wakes me", urduText: "بچہ رات کو جگاتا ہے"),
      AssessmentOption(emoji: "🌀", englishText: "My thoughts don't stop", urduText: "دماغ میں سوچیں چلتی رہتی ہیں"),
      AssessmentOption(emoji: "🫀", englishText: "Worry or anxiety", urduText: "ٹینشن یا گھبراہٹ"),
      AssessmentOption(emoji: "🤕", englishText: "Physical discomfort or pain", urduText: "جسم میں درد یا بے آرامی"),
      AssessmentOption(emoji: "🏡", englishText: "Household responsibilities", urduText: "گھر کے کام کاج"),
      AssessmentOption(emoji: "⏰", englishText: "I don't have enough time to sleep", urduText: "سونے کا ٹائم ہی نہیں ملتا"),
      AssessmentOption(emoji: "🌙", englishText: "Something else", urduText: "کوئی اور وجہ ہے"),
    ],
  ),
  // SECTION 5 — PHYSICAL WELLBEING
  const AssessmentQuestion(
    id: 13,
    section: "Physical Wellbeing 🧍‍♀️",
    englishQuestion: "How does your body feel most days?",
    urduQuestion: "زیادہ تر دنوں میں آپ کو اپنے جسم میں کیسا محسوس ہوتا ہے؟",
    options: [
      AssessmentOption(emoji: "🌿", englishText: "Comfortable and well", urduText: "تازہ دم اور ٹھیک"),
      AssessmentOption(emoji: "🍃", englishText: "A little tired", urduText: "تھوڑی سی تھکن"),
      AssessmentOption(emoji: "⚖️", englishText: "Heavy and tired", urduText: "جسم بھاری اور تھکا ہوا لگتا ہے"),
      AssessmentOption(emoji: "🪨", englishText: "Achy or uncomfortable", urduText: "جسم میں درد یا بے آرامی رہتی ہے"),
      AssessmentOption(emoji: "🥱", englishText: "Completely exhausted", urduText: "حد سے زیادہ تھکن اور کمزوری"),
    ],
  ),
  const AssessmentQuestion(
    id: 14,
    section: "Physical Wellbeing 🧍‍♀️",
    englishQuestion: "How much physical discomfort are you experiencing?",
    urduQuestion: "کیا آپ کو جسم میں کوئی درد یا تکلیف محسوس ہو رہی ہے؟",
    options: [
      AssessmentOption(emoji: "🪷", englishText: "None", urduText: "بالکل نہیں"),
      AssessmentOption(emoji: "🌱", englishText: "A little", urduText: "تھوڑی بہت"),
      AssessmentOption(emoji: "🌿", englishText: "Noticeable", urduText: "کافی محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🌵", englishText: "A lot", urduText: "بہت زیادہ تکلیف ہے"),
      AssessmentOption(emoji: "🩹", englishText: "Ongoing health problem", urduText: "صحت کا کوئی مسئلہ چل رہا ہے"),
    ],
  ),
  // SECTION 6 — MOTHERHOOD
  const AssessmentQuestion(
    id: 15,
    section: "Motherhood 💗",
    englishQuestion: "Which thought feels most familiar to you?",
    urduQuestion: "ان میں سے کون سی بات آپ کے دل کی حالت کے سب سے قریب ہے؟",
    options: [
      AssessmentOption(emoji: "🌱", englishText: "\"I'm learning as I go.\"", urduText: "\"میں وقت کے ساتھ آہستہ آہستہ سیکھ رہی ہوں۔\""),
      AssessmentOption(emoji: "🧭", englishText: "\"I think I'm finding my way.\"", urduText: "\"مجھے لگتا ہے اب میں چیزیں سمجھ رہی ہوں۔\""),
      AssessmentOption(emoji: "⚖️", englishText: "\"I'm worried I'm not doing enough.\"", urduText: "\"مجھے لگتا ہے شاید میں بچے کا ٹھیک سے خیال نہیں رکھ پا رہی۔\""),
      AssessmentOption(emoji: "😔", englishText: "\"I feel like I'm failing.\"", urduText: "\"مجھے لگتا ہے میں ایک اچھی ماں نہیں بن پا رہی۔\""),
      AssessmentOption(emoji: "🎒", englishText: "\"Everything feels like too much to carry.\"", urduText: "\"یہ سب کچھ سنبھالنا میرے بس سے باہر لگتا ہے۔\""),
    ],
  ),
  const AssessmentQuestion(
    id: 16,
    section: "Motherhood 💗",
    englishQuestion: "How connected do you feel to your baby?",
    urduQuestion: "آپ کو اپنے بچے کے ساتھ کتنا لگاؤ اور نزدیکی محسوس ہوتی ہے؟",
    options: [
      AssessmentOption(emoji: "🫶", englishText: "Very close", urduText: "بہت زیادہ پیار اور نزدیکی"),
      AssessmentOption(emoji: "🧸", englishText: "Usually close", urduText: "زیادہ تر اچھا لگاؤ محسوس ہوتا ہے"),
      AssessmentOption(emoji: "🌗", englishText: "A mixture of feelings", urduText: "ملے جلے جذبات ہیں"),
      AssessmentOption(emoji: "🌉", englishText: "Sometimes there feels like a distance", urduText: "کبھی کبھی تھوڑی دوری سی لگتی ہے"),
      AssessmentOption(emoji: "🌫️", englishText: "I often feel emotionally distant", urduText: "اکثر اندر سے دوری محسوس ہوتی ہے"),
      AssessmentOption(emoji: "🧩", englishText: "I'm not sure", urduText: "مجھے خود سمجھ نہیں آ رہا"),
    ],
  ),
  const AssessmentQuestion(
    id: 17,
    section: "Motherhood 💗",
    englishQuestion: "What feels hardest about caring for your baby?",
    urduQuestion: "بچے کو سنبھالنے میں سب سے مشکل چیز کیا لگتی ہے؟",
    options: [
      AssessmentOption(emoji: "🌙", englishText: "Lack of sleep", urduText: "نیند پوری نہ ہونا"),
      AssessmentOption(emoji: "🍼", englishText: "Feeding", urduText: "دودھ پلانا"),
      AssessmentOption(emoji: "🌊", englishText: "Crying or settling the baby", urduText: "بچے کا رونا یا اسے چپ کرانا"),
      AssessmentOption(emoji: "🧭", englishText: "Not knowing what to do", urduText: "سمجھ نہ آنا کہ کیا کروں"),
      AssessmentOption(emoji: "🩺", englishText: "My baby's health", urduText: "بچے کی صحت کی فکر"),
      AssessmentOption(emoji: "🫂", englishText: "Not having enough help", urduText: "مدد کرنے والا کوئی نہ ہونا"),
      AssessmentOption(emoji: "🎒", englishText: "Everything feels heavy", urduText: "سب کچھ ہی بہت مشکل لگتا ہے"),
      AssessmentOption(emoji: "🌱", englishText: "Nothing particularly difficult", urduText: "کوئی خاص مشکل نہیں ہے"),
    ],
  ),
  // SECTION 7 — SUPPORT
  const AssessmentQuestion(
    id: 18,
    section: "Support 🫂",
    englishQuestion: "Who could you turn to on a difficult day?",
    urduQuestion: "جب دن بہت بھاری ہو تو آپ کس سے دل کی بات کر سکتی ہیں؟",
    options: [
      AssessmentOption(emoji: "🫶", englishText: "My partner", urduText: "اپنے شوہر سے"),
      AssessmentOption(emoji: "🌷", englishText: "My mother", urduText: "اپنی امی سے"),
      AssessmentOption(emoji: "🏡", englishText: "My family", urduText: "گھر والوں سے"),
      AssessmentOption(emoji: "☕", englishText: "A friend or sister", urduText: "کسی سہیلی یا بہن سے"),
      AssessmentOption(emoji: "🩺", englishText: "A healthcare professional", urduText: "ڈاکٹر یا کاؤنسلر سے"),
      AssessmentOption(emoji: "📞", englishText: "Someone else", urduText: "کسی اور سے"),
      AssessmentOption(emoji: "🏝️", englishText: "Nobody", urduText: "کوئی بھی نہیں ہے"),
    ],
  ),
  const AssessmentQuestion(
    id: 19,
    section: "Support 🫂",
    englishQuestion: "How supported do you feel at home?",
    urduQuestion: "گھر میں آپ کا کتنا ساتھ دیا جاتا ہے؟",
    options: [
      AssessmentOption(emoji: "🫂", englishText: "Very supported", urduText: "سب بہت ساتھ دیتے ہیں"),
      AssessmentOption(emoji: "🌷", englishText: "Mostly supported", urduText: "زیادہ تر مدد مل جاتی ہے"),
      AssessmentOption(emoji: "🌱", englishText: "Sometimes supported", urduText: "کبھی کبھی مدد ملتی ہے"),
      AssessmentOption(emoji: "🪶", englishText: "Barely supported", urduText: "بہت کم ساتھ ملتا ہے"),
      AssessmentOption(emoji: "🏝️", englishText: "I feel alone", urduText: "میں بالکل اکیلی پڑ گئی ہوں"),
    ],
  ),
  const AssessmentQuestion(
    id: 20,
    section: "Support 🫂",
    englishQuestion: "What kind of support do you need most?",
    urduQuestion: "اس وقت آپ کو سب سے زیادہ کس طرح کی مدد چاہیے؟",
    options: [
      AssessmentOption(emoji: "👂", englishText: "Someone to listen to me", urduText: "کوئی بس میری بات سن لے"),
      AssessmentOption(emoji: "👐", englishText: "Practical help", urduText: "کام کاج میں ہاتھ بٹانا"),
      AssessmentOption(emoji: "🫶", englishText: "Emotional comfort", urduText: "پیار اور حوصلہ"),
      AssessmentOption(emoji: "🧸", englishText: "Help with my baby", urduText: "بچے کو سنبھالنے میں مدد"),
      AssessmentOption(emoji: "🩺", englishText: "Professional guidance", urduText: "کسی ڈاکٹر یا ماہر کا مشورہ"),
      AssessmentOption(emoji: "💰", englishText: "Financial support", urduText: "مالی مدد"),
      AssessmentOption(emoji: "🌸", englishText: "Time for myself", urduText: "تھوڑا سا وقت اپنے لیے"),
      AssessmentOption(emoji: "🧩", englishText: "I don't know yet", urduText: "ابھی سمجھ نہیں آ رہا"),
    ],
  ),
  // SECTION 8 — RELATIONSHIPS
  const AssessmentQuestion(
    id: 21,
    section: "Relationships ❤️",
    englishQuestion: "How would you describe your relationship with your partner?",
    urduQuestion: "اپنے شوہر کے ساتھ آپ کا تعلق کیسا چل رہا ہے؟",
    options: [
      AssessmentOption(emoji: "🫶", englishText: "Very close and supportive", urduText: "بہت اچھا اور پیار بھرا"),
      AssessmentOption(emoji: "🌷", englishText: "Mostly good", urduText: "زیادہ تر اچھا ہے"),
      AssessmentOption(emoji: "🌗", englishText: "Mixed", urduText: "کبھی اچھا، کبھی کھچاؤ"),
      AssessmentOption(emoji: "🌩️", englishText: "Often difficult", urduText: "اکثر ان بن رہتی ہے"),
      AssessmentOption(emoji: "💔", englishText: "Very difficult", urduText: "بہت زیادہ تناؤ ہے"),
      AssessmentOption(emoji: "🪷", englishText: "I don't have a partner", urduText: "میرے شوہر ساتھ نہیں ہیں"),
    ],
  ),
  const AssessmentQuestion(
    id: 22,
    section: "Relationships ❤️",
    englishQuestion: "What is currently taking up the most space in your mind?",
    urduQuestion: "آج کل آپ کے دماغ میں سب سے زیادہ کس بات کی فکر رہتی ہے؟",
    options: [
      AssessmentOption(emoji: "🍼", englishText: "My baby", urduText: "بچے کی فکر"),
      AssessmentOption(emoji: "❤️", englishText: "My relationship", urduText: "آپس کے رشتے کی فکر"),
      AssessmentOption(emoji: "🏠", englishText: "Family problems", urduText: "گھر کے جھگڑے یا مسائل"),
      AssessmentOption(emoji: "💰", englishText: "Money", urduText: "پیسوں کی پریشانی"),
      AssessmentOption(emoji: "🩺", englishText: "My health", urduText: "اپنی صحت"),
      AssessmentOption(emoji: "💼", englishText: "Work", urduText: "ملازمت / کام"),
      AssessmentOption(emoji: "📚", englishText: "Studies", urduText: "پڑھائی"),
      AssessmentOption(emoji: "🏡", englishText: "Household responsibilities", urduText: "گھر کی ذمہ داریاں"),
      AssessmentOption(emoji: "🏝️", englishText: "Loneliness", urduText: "اکیلا پن"),
      AssessmentOption(emoji: "🌪️", englishText: "Everything at once", urduText: "ساری پریشانیاں ایک ساتھ"),
    ],
  ),
  // SECTION 9 — THOUGHTS & WORRIES
  const AssessmentQuestion(
    id: 23,
    section: "Thoughts & Worries 💭",
    englishQuestion: "When everything becomes quiet, what happens in your mind?",
    urduQuestion: "جب آپ اکیلی یا خاموش بیٹھی ہوں تو دماغ میں کیا چلتا ہے؟",
    options: [
      AssessmentOption(emoji: "😌", englishText: "My mind becomes peaceful", urduText: "ذہن پُرسکون ہو جاتا ہے"),
      AssessmentOption(emoji: "😔", englishText: "I replay things that happened", urduText: "پرانی باتیں بار بار یاد آتی ہیں"),
      AssessmentOption(emoji: "😟", englishText: "I worry about my baby", urduText: "بچے کی فکر لگی رہتی ہے"),
      AssessmentOption(emoji: "😰", englishText: "I worry about the future", urduText: "آنے والے کل کا ڈر لگتا ہے"),
      AssessmentOption(emoji: "🥺", englishText: "I think about things I did wrong", urduText: "اپنی غلطیوں کا سوچتی رہتی ہوں"),
      AssessmentOption(emoji: "😵‍💫", englishText: "My thoughts race everywhere", urduText: "ہزار طرح کی سوچیں چلتی ہیں"),
      AssessmentOption(emoji: "😶‍🌫️", englishText: "I feel empty or numb", urduText: "اندر سے بالکل خالی پن لگتا ہے"),
    ],
  ),
  const AssessmentQuestion(
    id: 24,
    section: "Thoughts & Worries 💭",
    englishQuestion: "Which thought about yourself feels closest lately?",
    urduQuestion: "آج کل اپنے بارے میں آپ کے دل میں کون سا خیال سب سے زیادہ آتا ہے؟",
    options: [
      AssessmentOption(emoji: "🌱", englishText: "\"I'm growing.\"", urduText: "\"میں پہلے سے بہتر ہو رہی ہوں۔\""),
      AssessmentOption(emoji: "🌤️", englishText: "\"I'm doing okay.\"", urduText: "\"میں ٹھیک جا رہی ہوں۔\""),
      AssessmentOption(emoji: "⚖️", englishText: "\"I'm not doing enough.\"", urduText: "\"میں جتنا کرنا چاہیے اتنا نہیں کر پا رہی۔\""),
      AssessmentOption(emoji: "😔", englishText: "\"I'm not good enough.\"", urduText: "\"مجھ میں ہی کوئی کمی ہے۔\""),
      AssessmentOption(emoji: "🎒", englishText: "\"I can't carry everything.\"", urduText: "\"مجھ سے یہ سارا بوجھ نہیں اٹھایا جا رہا۔\""),
      AssessmentOption(emoji: "🫂", englishText: "\"I need help.\"", urduText: "\"مجھے کسی کے سہارے کی ضرورت ہے۔\""),
      AssessmentOption(emoji: "🤔", englishText: "\"I don't know.\"", urduText: "\"مجھے کچھ سمجھ نہیں آ رہا۔\""),
    ],
  ),
  // SECTION 10 — MENTAL HEALTH HISTORY
  const AssessmentQuestion(
    id: 25,
    section: "Wellbeing History 🧠",
    englishQuestion: "Before motherhood, how would you describe your mental wellbeing?",
    urduQuestion: "ماں بننے سے پہلے آپ کی ذہنی حالت اور موڈ کیسا رہتا تھا؟",
    options: [
      AssessmentOption(emoji: "😌", englishText: "Mostly good", urduText: "زیادہ تر اچھا رہتا تھا"),
      AssessmentOption(emoji: "🙂", englishText: "Some difficult periods", urduText: "کبھی کبھی مشکل وقت آتا تھا"),
      AssessmentOption(emoji: "😔", englishText: "Frequently difficult", urduText: "اکثر اداسی یا پریشانی رہتی تھی"),
      AssessmentOption(emoji: "🥺", englishText: "I sought professional help", urduText: "میں نے ڈاکٹر یا کاؤنسلر سے مدد لی تھی"),
      AssessmentOption(emoji: "💊", englishText: "I received treatment or medication", urduText: "میں نے اس کے لیے دوائی یا علاج کروایا تھا"),
      AssessmentOption(emoji: "🤷🏻‍♀️", englishText: "I'm not sure", urduText: "کچھ خاص یاد نہیں"),
    ],
  ),
  const AssessmentQuestion(
    id: 26,
    section: "Wellbeing History 🧠",
    englishQuestion: "Which of these have you experienced before?",
    urduQuestion: "کیا آپ کو پہلے کبھی ان میں سے کسی مسئلے کا سامنا رہا ہے؟",
    options: [
      AssessmentOption(emoji: "🌧️", englishText: "Depression", urduText: "ڈپریشن (شدید اداسی)"),
      AssessmentOption(emoji: "🌪️", englishText: "Anxiety", urduText: "بے چینی یا گھبراہٹ (اینگزائٹی)"),
      AssessmentOption(emoji: "🫀", englishText: "Panic attacks", urduText: "اچانک شدید گھبراہٹ کا دورہ (پینک اٹیک)"),
      AssessmentOption(emoji: "🔄", englishText: "Intrusive or unwanted thoughts", urduText: "ذہن میں بار بار آنے والے برے خیالات"),
      AssessmentOption(emoji: "🔥", englishText: "Severe stress", urduText: "بہت زیادہ ذہنی ٹینشن"),
      AssessmentOption(emoji: "🌱", englishText: "None of these", urduText: "ان میں سے کچھ نہیں"),
      AssessmentOption(emoji: "🤔", englishText: "I'm not sure", urduText: "پتہ نہیں"),
    ],
  ),
  // SECTION 11 — WHAT HELPS YOU
  const AssessmentQuestion(
    id: 27,
    section: "Self-Care & Triggers 🌿",
    englishQuestion: "What usually helps you most on a difficult day?",
    urduQuestion: "جب آپ اداس یا پریشان ہوں تو کس چیز سے دل ہلکا ہوتا ہے؟",
    options: [
      AssessmentOption(emoji: "🫂", englishText: "Talking to someone", urduText: "کسی اپنے سے بات کرنا"),
      AssessmentOption(emoji: "🎧", englishText: "Music", urduText: "کچھ سننا / میوزک"),
      AssessmentOption(emoji: "🕌", englishText: "Prayer / spiritual practice", urduText: "نماز، دعا یا ذکر"),
      AssessmentOption(emoji: "🌳", englishText: "Going outside", urduText: "کھلی ہوا میں باہر نکلنا"),
      AssessmentOption(emoji: "🛌", englishText: "Resting", urduText: "تھوڑی دیر آرام کرنا"),
      AssessmentOption(emoji: "🧴", englishText: "Taking care of myself", urduText: "اپنا خیال رکھنا"),
      AssessmentOption(emoji: "🧸", englishText: "Spending time with my baby", urduText: "بچے کے ساتھ وقت گزارنا"),
      AssessmentOption(emoji: "🎨", englishText: "Creating something", urduText: "اپنی پسند کا کوئی کام کرنا"),
      AssessmentOption(emoji: "😂", englishText: "Something funny", urduText: "کوئی ہنسی مذاق والی چیز دیکھنا"),
      AssessmentOption(emoji: "🪷", englishText: "Quiet time alone", urduText: "کچھ دیر اکیلے سکون سے بیٹھنا"),
      AssessmentOption(emoji: "🧩", englishText: "Nothing really helps", urduText: "کسی چیز سے فرق نہیں پڑتا"),
    ],
  ),
  const AssessmentQuestion(
    id: 28,
    section: "Self-Care & Triggers 🌿",
    englishQuestion: "What tends to make a difficult day worse?",
    urduQuestion: "کون سی بات آپ کی پریشانی کو اور زیادہ بڑھا دیتی ہے؟",
    options: [
      AssessmentOption(emoji: "🌙", englishText: "Poor sleep", urduText: "نیند پوری نہ ہونا"),
      AssessmentOption(emoji: "💸", englishText: "Money worries", urduText: "پیسوں کی ٹینشن"),
      AssessmentOption(emoji: "💔", englishText: "Relationship problems", urduText: "شوہر سے ان بن"),
      AssessmentOption(emoji: "🏠", englishText: "Family pressure", urduText: "گھر والوں کا دباؤ"),
      AssessmentOption(emoji: "🍼", englishText: "Baby difficulties", urduText: "بچے کو سنبھالنے کی مشکل"),
      AssessmentOption(emoji: "🗣️", englishText: "Criticism from others", urduText: "لوگوں کی باتیں یا طعنے"),
      AssessmentOption(emoji: "🧺", englishText: "Household work", urduText: "گھر کے کاموں کا بوجھ"),
      AssessmentOption(emoji: "📱", englishText: "Social media", urduText: "سوشل میڈیا دیکھنا"),
      AssessmentOption(emoji: "🌀", englishText: "Overthinking", urduText: "حد سے زیادہ سوچنا"),
      AssessmentOption(emoji: "🏝️", englishText: "Being alone", urduText: "اکیلا پن"),
      AssessmentOption(emoji: "🌪️", englishText: "Everything at once", urduText: "سب کچھ ایک ساتھ سر پر آ جانا"),
    ],
  ),
  // SECTION 12 — YOUR GOALS
  const AssessmentQuestion(
    id: 29,
    section: "Nurture Goals 🎯",
    englishQuestion: "What would you most like NurtureAI to help you with?",
    urduQuestion: "آپ کیا چاہتی ہیں کہ NurtureAI کس چیز میں آپ کا سب سے زیادہ ساتھ دے؟",
    options: [
      AssessmentOption(emoji: "🌤️", englishText: "Lift my mood", urduText: "میرا موڈ بہتر کرنے میں"),
      AssessmentOption(emoji: "🌪️", englishText: "Calm my anxiety", urduText: "میری گھبراہٹ اور بے چینی کم کرنے میں"),
      AssessmentOption(emoji: "🌙", englishText: "Improve my sleep", urduText: "نیند بہتر کرنے میں"),
      AssessmentOption(emoji: "🌀", englishText: "Quiet my overthinking", urduText: "التو فالتو سوچوں کو روکنے میں"),
      AssessmentOption(emoji: "🫂", englishText: "Feel less alone", urduText: "اکیلا پن دور کرنے میں"),
      AssessmentOption(emoji: "🧭", englishText: "Feel more confident as a mother", urduText: "ایک پُراعتماد ماں بننے میں"),
      AssessmentOption(emoji: "🧸", englishText: "Feel closer to my baby", urduText: "بچے کے ساتھ لگاؤ بڑھانے میں"),
      AssessmentOption(emoji: "⚡", englishText: "Have more energy", urduText: "جسم میں ہمت اور توانائی لانے میں"),
      AssessmentOption(emoji: "🌟", englishText: "Feel better about myself", urduText: "اپنے آپ سے خوش رہنے میں"),
      AssessmentOption(emoji: "🌿", englishText: "Manage stress", urduText: "ذہنی ٹینشن کم کرنے میں"),
      AssessmentOption(emoji: "🧩", englishText: "Understand my feelings better", urduText: "اپنے جذبات کو سمجھنے میں"),
    ],
  ),
  // SECTION 13 — HOW NURTURE AI SHOULD TALK
  const AssessmentQuestion(
    id: 30,
    section: "Tone Preference 💬",
    englishQuestion: "How would you like NurtureAI to talk to you?",
    urduQuestion: "آپ کو کس انداز میں بات کرنا اچھا لگے گا؟",
    options: [
      AssessmentOption(emoji: "🪷", englishText: "Soft & comforting", urduText: "پيار اور تسلی سے"),
      AssessmentOption(emoji: "🔥", englishText: "Motivating", urduText: "حوصلہ بڑھانے والے انداز میں"),
      AssessmentOption(emoji: "🧭", englishText: "Practical & clear", urduText: "سیدھے اور آسان مشوروں کے ساتھ"),
      AssessmentOption(emoji: "🫂", englishText: "Like a supportive friend", urduText: "ایک اچھی سہیلی کی طرح"),
      AssessmentOption(emoji: "🎈", englishText: "Light & playful", urduText: "ہلکے پھلکے اور خوشگوار انداز میں"),
      AssessmentOption(emoji: "📚", englishText: "Informative", urduText: "معلومات اور رہنمائی کے ساتھ"),
      AssessmentOption(emoji: "🌙", englishText: "Quiet & gentle", urduText: "نرمی اور سکون سے"),
    ],
  ),
  const AssessmentQuestion(
    id: 31,
    section: "Tone Preference 💬",
    englishQuestion: "How often should NurtureAI check in with you?",
    urduQuestion: "NurtureAI آپ سے کتنی بار آپ کا حال پوچھے؟",
    options: [
      AssessmentOption(emoji: "🌱", englishText: "Occasionally", urduText: "کبھی کبھار"),
      AssessmentOption(emoji: "🌞", englishText: "Once a day", urduText: "دن میں ایک بار"),
      AssessmentOption(emoji: "🌿", englishText: "A few gentle check-ins", urduText: "دن میں دو تین بار پیار سے"),
      AssessmentOption(emoji: "🏡", englishText: "Only when I open the app", urduText: "صرف جب میں خود ایپ کھولوں"),
      AssessmentOption(emoji: "🔔", englishText: "Remind me", urduText: "مجھے یاد کراتے رہیں"),
    ],
  ),
  // SECTION 14 — ACCESSIBILITY
  const AssessmentQuestion(
    id: 32,
    section: "Accessibility 🗣️",
    englishQuestion: "How would you prefer to interact with NurtureAI?",
    urduQuestion: "آپ کس طرح بات کرنا زیادہ پسند کریں گی؟",
    options: [
      AssessmentOption(emoji: "🎨", englishText: "Pictures & icons", urduText: "تصویروں اور آئیکنز سے"),
      AssessmentOption(emoji: "⌨️", englishText: "Typing", urduText: "ٹائپ کر کے"),
      AssessmentOption(emoji: "🎙️", englishText: "Speaking", urduText: "بول کر"),
      AssessmentOption(emoji: "🔊", englishText: "Listening", urduText: "سن کر"),
      AssessmentOption(emoji: "💬", englishText: "Chatting", urduText: "میسج / چیٹ کر کے"),
    ],
  ),
  const AssessmentQuestion(
    id: 33,
    section: "Accessibility 🗣️",
    englishQuestion: "Which language feels most comfortable for you?",
    urduQuestion: "آپ کے لیے کون سی زبان سب سے آسان ہے؟",
    options: [
      AssessmentOption(emoji: "🌙", englishText: "Urdu — اردو", urduText: "اردو — Urdu"),
      AssessmentOption(emoji: "☀️", englishText: "English — انگریزی", urduText: "انگریزی — English"),
      AssessmentOption(emoji: "🌗", englishText: "Both — دونوں", urduText: "دونوں — Both"),
    ],
  ),
  // SECTION 15 — SAFETY
  const AssessmentQuestion(
    id: 34,
    section: "Safety 🆘",
    englishQuestion: "When things become very difficult, have you recently had thoughts about not wanting to be alive or hurting yourself?",
    urduQuestion: "جب حالات بہت مشکل ہوں، تو کیا کبھی آپ کے دل میں یہ خیال آیا کہ اب جینے کا دل نہیں چاہتا یا خود کو نقصان پہنچا لوں؟",
    options: [
      AssessmentOption(emoji: "🌿", englishText: "No, I haven't had these thoughts", urduText: "نہیں، ایسا خیال نہیں آیا"),
      AssessmentOption(emoji: "🌧️", englishText: "Sometimes I feel that I don't want to be here anymore", urduText: "کبھی کبھی لگتا ہے بس اب اور ہمت نہیں رہی"),
      AssessmentOption(emoji: "😔", englishText: "I've thought about hurting myself", urduText: "ہاں، خود کو نقصان پہنچانے کا خیال آیا ہے"),
      AssessmentOption(emoji: "🆘", englishText: "I don't feel safe right now", urduText: "میں اس وقت خود کو محفوظ محسوس نہیں کر رہی"),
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

  @override
  void initState() {
    super.initState();
    if (AppLanguageService.instance.isUrdu) {
      _selectedLanguageMode = 'Urdu';
    }
  }

  // Question Queue Management
  List<int> _currentQueue = [];
  int _currentIndexInQueue = 0;
  final Map<int, int> _answers = {};

  // Text-To-Speech (TTS) Service & playback state
  final TtsService _ttsService = TtsService();
  bool _ttsIsPlaying = false;
  String _ttsPlayingText = '';
  bool _ttsPlayingIsUrdu = false;
  Timer? _ttsTimer;

  void _stopSpeech() {
    _ttsTimer?.cancel();
    _ttsService.stop();
    if (mounted && (_ttsIsPlaying || _ttsPlayingText.isNotEmpty)) {
      setState(() {
        _ttsIsPlaying = false;
        _ttsPlayingText = '';
      });
    }
  }

  void _navigateBackToHome() {
    _stopSpeech();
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
    _stopSpeech();
    setState(() {
      _answers.clear();
      _currentIndexInQueue = 0;
      _currentQueue = [1, 2, 3, 4, 5, 8, 16, 19, 22]; // Core baseline
      _viewState = 1;
      _ttsIsPlaying = false;
      _ttsPlayingText = '';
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

  // Speaks text in English or Urdu via TtsService
  void _playSpeech(String text, {required bool isUrdu}) {
    _ttsTimer?.cancel();
    if (_ttsIsPlaying && _ttsPlayingText == text && _ttsPlayingIsUrdu == isUrdu) {
      _ttsService.stop();
      setState(() {
        _ttsIsPlaying = false;
        _ttsPlayingText = '';
      });
      return;
    }

    _ttsService.stop();
    setState(() {
      _ttsIsPlaying = true;
      _ttsPlayingText = text;
      _ttsPlayingIsUrdu = isUrdu;
    });

    _ttsService.speak(text, isUrdu: isUrdu);

    _ttsTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _ttsIsPlaying = false;
          _ttsPlayingText = '';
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
    _stopSpeech();
    final currentQuestionId = _currentQueue[_currentIndexInQueue];
    if (!_answers.containsKey(currentQuestionId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        content: Text(
            _selectedLanguageMode == 'Urdu'
                ? "آگے جانے کے لیے کوئی ایک جواب چن لیں"
                : "Please select an option to proceed",
            style: _selectedLanguageMode == 'Urdu'
                ? GoogleFonts.notoNastaliqUrdu(fontSize: 13, fontWeight: FontWeight.bold, height: 1.75)
                : GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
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

  Future<void>? _pendingSaveFuture;

  Future<void> _saveAssessmentResult() {
    final future = () async {
      try {
        final currentUid = FirebaseAuth.instance.currentUser?.uid;
        final result = InitialQuestionnaireMappingService.evaluateResponses(
          rawResponses: Map<int, int>.from(_answers),
          userId: currentUid,
        );
        await LocalInitialQuestionnaireRepository().saveResult(result);

        // Mark initial questionnaire as completed for the current user
        if (currentUid != null) {
          await LocalStorageService.instance.setInitialQuestionnaireCompleted(
            currentUid,
            completed: true,
          );
        }
      } catch (e) {
        debugPrint('Error saving initial questionnaire result: $e');
      }
    }();
    _pendingSaveFuture = future;
    return future;
  }

  void _previousQuestion() {
    _stopSpeech();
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
    _ttsService.stop();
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
              // --- Background Layer: Misty Blossom Valley on Results Views (2 & 3), Floral Shapes on Intro/Quiz ---
              if (_viewState == 2 || _viewState == 3) ...[
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/results_blossom_valley_bg.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.06),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.10),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Positioned(
                  top: -45,
                  left: -35,
                  width: 420,
                  height: 420,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.58,
                      child: Image.asset(
                        'assets/images/organic_blobs.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.topLeft,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 150,
                  right: -15,
                  width: 320,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.85,
                      child: Image.asset(
                        'assets/images/lets_talk_top_vector.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 340,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.88,
                      child: Image.asset(
                        'assets/images/lets_talk_bottom_vector.png',
                        fit: BoxFit.fill,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              ],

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
                  color: Colors.white.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C302E), size: 18),
                  onPressed: _navigateBackToHome,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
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
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(right: 80.0),
            child: Text(
              "I'll ask a few\nquestions to\nunderstand how\nyou're feeling.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF233B27),
                height: 1.30,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 60.0),
            child: Text(
              "This warm, conversational baseline check helps tailor NurtureAI support to your unique needs, completely dynamically.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF5A665E),
                height: 1.45,
              ),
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
          const SizedBox(height: 10),

          // Adaptive horizontal progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _getSectionProgress(),
              minHeight: 5,
              backgroundColor: Colors.white.withValues(alpha: 0.55),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF849467)),
            ),
          ),
          const SizedBox(height: 12),

          // Continuous scrollable flow: Section tag + Question + Options blend directly over background art
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question section tag + TTS audio controls (EN / Urdu)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF3E6).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF849467).withValues(alpha: 0.35),
                          ),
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
                      if (_selectedLanguageMode == 'Both')
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildTtsPillButton(
                              question.englishQuestion,
                              label: 'EN',
                              isUrdu: false,
                            ),
                            const SizedBox(width: 6),
                            _buildTtsPillButton(
                              question.urduQuestion,
                              label: 'اردو',
                              isUrdu: true,
                            ),
                          ],
                        )
                      else
                        _buildTtsIconButton(
                          _selectedLanguageMode == 'Urdu'
                              ? question.urduQuestion
                              : question.englishQuestion,
                          isUrdu: _selectedLanguageMode == 'Urdu',
                          size: 32,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Soft Cream Gradient Veil Bilingual Question Prompt
                  _buildBilingualQuestionPrompt(question),
                  const SizedBox(height: 16),

                  // Question MCQ Options flowing continuously in the same scroll view
                  useVerticalListLayout
                      ? _buildVerticalOptionsList(question, selectedOptionIndex)
                      : _buildGridOptionsList(question, selectedOptionIndex),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Footer buttons: Back & Next
          _buildAssessmentFooter(selectedOptionIndex),
        ],
      ),
    );
  }

  Widget _buildTtsIconButton(String text, {required bool isUrdu, double size = 28}) {
    final isPlayingThis = _ttsIsPlaying && _ttsPlayingText == text && _ttsPlayingIsUrdu == isUrdu;
    return Semantics(
      button: true,
      label: isUrdu ? "آواز سنیں" : "Listen",
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _playSpeech(text, isUrdu: isUrdu),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isPlayingThis
                  ? const Color(0xFF233B27)
                  : Colors.white.withValues(alpha: 0.70),
              shape: BoxShape.circle,
              border: Border.all(
                color: isPlayingThis
                    ? const Color(0xFF233B27)
                    : const Color(0xFF849467).withValues(alpha: 0.45),
                width: 1.0,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.volume_up_rounded,
                size: size * 0.54,
                color: isPlayingThis ? Colors.white : const Color(0xFF233B27),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTtsPillButton(String text, {required String label, required bool isUrdu}) {
    final isPlayingThis = _ttsIsPlaying && _ttsPlayingText == text && _ttsPlayingIsUrdu == isUrdu;
    return Semantics(
      button: true,
      label: isUrdu ? "اردو میں سنیں" : "Listen in English",
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _playSpeech(text, isUrdu: isUrdu),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: isPlayingThis
                  ? const Color(0xFF233B27)
                  : Colors.white.withValues(alpha: 0.70),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isPlayingThis
                    ? const Color(0xFF233B27)
                    : const Color(0xFF849467).withValues(alpha: 0.45),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.volume_up_rounded,
                  size: 13,
                  color: isPlayingThis ? Colors.white : const Color(0xFF233B27),
                ),
                const SizedBox(width: 3),
                Text(
                  label,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          height: 1.35,
                          color: isPlayingThis ? Colors.white : const Color(0xFF233B27),
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isPlayingThis ? Colors.white : const Color(0xFF233B27),
                        ),
                ),
              ],
            ),
          ),
        ),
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
        // Soft Cream language control switcher buttons
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF3E6).withValues(alpha: 0.80),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.80), width: 1.0),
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
    final isUrduLabel = value == 'Urdu';
    return GestureDetector(
      onTap: () {
        if (_selectedLanguageMode != value) {
          _stopSpeech();
          setState(() {
            _selectedLanguageMode = value;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF233B27) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: isUrduLabel
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                  color: isActive ? Colors.white : const Color(0xFF3A433C),
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.white : const Color(0xFF3A433C),
                ),
        ),
      ),
    );
  }

  Widget _buildBilingualQuestionPrompt(AssessmentQuestion question) {
    final showEng = _selectedLanguageMode == 'English' || _selectedLanguageMode == 'Both';
    final showUrdu = _selectedLanguageMode == 'Urdu' || _selectedLanguageMode == 'Both';
    final isUrduOnly = _selectedLanguageMode == 'Urdu';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: isUrduOnly ? Alignment.centerRight : Alignment.centerLeft,
          end: isUrduOnly ? Alignment.centerLeft : Alignment.centerRight,
          stops: const [0.0, 0.68, 1.0],
          colors: [
            const Color(0xFFF0E3CC).withValues(alpha: 0.92),
            const Color(0xFFFAF3E6).withValues(alpha: 0.78),
            const Color(0xFFFAF6EE).withValues(alpha: 0.22),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showEng)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    question.englishQuestion,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF233B27),
                      height: 1.22,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _buildTtsIconButton(question.englishQuestion, isUrdu: false, size: 28),
              ],
            ),
          if (showEng && showUrdu) const SizedBox(height: 8),
          if (showUrdu)
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      question.urduQuestion,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.notoNastaliqUrdu(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF233B27),
                        height: 1.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildTtsIconButton(question.urduQuestion, isUrdu: true, size: 28),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Large MCQ grid layout (2 Columns) inside continuous scroll view
  Widget _buildGridOptionsList(AssessmentQuestion question, int? selectedOptionIndex) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.05,
      ),
      itemCount: question.options.length,
      itemBuilder: (context, index) {
        final option = question.options[index];
        final isSelected = selectedOptionIndex == index;
        return _buildMcqCard(question, option, index, isSelected, isGrid: true);
      },
    );
  }

  // Large MCQ list layout (1 Column) inside continuous scroll view
  Widget _buildVerticalOptionsList(AssessmentQuestion question, int? selectedOptionIndex) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: question.options.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final option = question.options[index];
        final isSelected = selectedOptionIndex == index;
        return _buildMcqCard(question, option, index, isSelected, isGrid: false);
      },
    );
  }

  // Reusable MCQ Option item — Soft Cream Gradient Veil (Style 2)
  Widget _buildMcqCard(AssessmentQuestion question, AssessmentOption option, int index, bool isSelected, {required bool isGrid}) {
    final showEng = _selectedLanguageMode == 'English' || _selectedLanguageMode == 'Both';
    final showUrdu = _selectedLanguageMode == 'Urdu' || _selectedLanguageMode == 'Both';
    final isUrduOnly = _selectedLanguageMode == 'Urdu';

    // Different theme styling for safety question Q34
    final isSafetyQuestion = question.id == 34;
    Color activeBorderColor = isSafetyQuestion ? const Color(0xFFE07A7F) : const Color(0xFF849467);

    final List<Color> gradientColors = isSelected
        ? (isSafetyQuestion
            ? [
                const Color(0xFFF9DADE).withValues(alpha: 0.94),
                const Color(0xFFFCECEF).withValues(alpha: 0.84),
                const Color(0xFFFAF6EE).withValues(alpha: 0.45),
              ]
            : [
                const Color(0xFFDDE5CF).withValues(alpha: 0.95),
                const Color(0xFFEEF3E6).withValues(alpha: 0.85),
                const Color(0xFFFAF6EE).withValues(alpha: 0.45),
              ])
        : [
            const Color(0xFFF0E3CC).withValues(alpha: 0.94),
            const Color(0xFFFAF3E6).withValues(alpha: 0.82),
            const Color(0xFFFAF6EE).withValues(alpha: 0.30),
          ];

    return InkWell(
      onTap: () => _onOptionSelected(question.id, index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: isGrid ? 10 : 14, vertical: isGrid ? 10 : 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: isUrduOnly ? Alignment.centerRight : Alignment.centerLeft,
            end: isUrduOnly ? Alignment.centerLeft : Alignment.centerRight,
            stops: const [0.0, 0.65, 1.0],
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeBorderColor : Colors.white.withValues(alpha: 0.82),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: isGrid
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top row with Emoji + English/Urdu TTS buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showEng && showUrdu)
                        _buildTtsPillButton(option.englishText, label: 'EN', isUrdu: false)
                      else
                        const SizedBox(width: 26),
                      Text(option.emoji, style: const TextStyle(fontSize: 26)),
                      if (showEng && showUrdu)
                        _buildTtsPillButton(option.urduText, label: 'اردو', isUrdu: true)
                      else
                        _buildTtsIconButton(
                          showUrdu ? option.urduText : option.englishText,
                          isUrdu: showUrdu,
                          size: 26,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (showEng)
                    Text(
                      option.englishText,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C302E),
                        height: 1.65,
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
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option.englishText,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: const Color(0xFF2C302E),
                                  ),
                                ),
                              ),
                              if (showEng && showUrdu) ...[
                                const SizedBox(width: 6),
                                _buildTtsIconButton(option.englishText, isUrdu: false, size: 26),
                              ],
                            ],
                          ),
                        if (showEng && showUrdu) const SizedBox(height: 4),
                        if (showUrdu)
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    option.urduText,
                                    textDirection: TextDirection.rtl,
                                    style: GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2C302E),
                                      height: 1.75,
                                    ),
                                  ),
                                ),
                                if (showEng && showUrdu) ...[
                                  const SizedBox(width: 6),
                                  _buildTtsIconButton(option.urduText, isUrdu: true, size: 26),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!(showEng && showUrdu)) ...[
                    const SizedBox(width: 8),
                    _buildTtsIconButton(
                      showUrdu ? option.urduText : option.englishText,
                      isUrdu: showUrdu,
                      size: 28,
                    ),
                  ],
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
            backgroundColor: Colors.white.withValues(alpha: 0.25),
            side: const BorderSide(color: Color(0xFF849467), width: 1.2),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: Text(
            _selectedLanguageMode == 'Urdu' ? "واپس" : "Back",
            style: _selectedLanguageMode == 'Urdu'
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 13.0,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF849467),
                    height: 1.6,
                  )
                : GoogleFonts.plusJakartaSans(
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
                  style: _selectedLanguageMode == 'Urdu'
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 13.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.6,
                        )
                      : GoogleFonts.plusJakartaSans(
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
                  textDirection: _ttsPlayingIsUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: _ttsPlayingIsUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          height: 1.7,
                        )
                      : GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.stop_circle_rounded, color: Color(0xFFE07A7F), size: 26),
                onPressed: _stopSpeech,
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
    String moodSummaryUrdu = "آپ بہت اچھا کر رہی ہیں، ماما!";

    if (_answers.containsKey(4) && (_answers[4] == 3 || _answers[4] == 4)) {
      moodSummaryEng = "Lately has felt like heavy rains. We hear you.";
      moodSummaryUrdu = "پچھلے کچھ دن کافی بوجھل اور اداس گزرے ہیں۔ ہم آپ کی بات سمجھتے ہیں۔";
    } else if (result.domainProfile.mood > 0.4 || result.domainProfile.overwhelm > 0.4) {
      moodSummaryEng = "Lately has felt heavy or overwhelming. We hear you.";
      moodSummaryUrdu = "پچھلے کچھ دن کافی مشکل اور تھکا دینے والے رہے ہیں۔ ہم آپ کے ساتھ ہیں۔";
    } else if (result.domainProfile.sleep > 0.4) {
      moodSummaryEng = "Rest and sleep need gentle care right now.";
      moodSummaryUrdu = "اس وقت آپ کے آرام اور نیند کا خاص خیال رکھنے کی ضرورت ہے۔";
    } else if (result.domainProfile.anxiety > 0.4) {
      moodSummaryEng = "A lot has been on your mind lately. We're here for you.";
      moodSummaryUrdu = "آج کل آپ کے ذہن پر کافی بوجھ رہا ہے۔ ہم آپ کے ساتھ ہیں۔";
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
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.45),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.70),
                width: 1.2,
              ),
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
              color: const Color(0xFF1E2D20),
              shadows: [
                Shadow(
                  color: Colors.white.withValues(alpha: 0.85),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Your wellbeing baseline has been safely recorded to personalize your space in NurtureAI.",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2E21),
              height: 1.45,
              shadows: [
                Shadow(
                  color: Colors.white.withValues(alpha: 0.8),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // User baseline summary (Translucent Frosted Glass)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.34),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.62), width: 1.1),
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
                Divider(height: 18, color: const Color(0xFF849467).withValues(alpha: 0.20)),
                _buildSummaryLine("Journey", _answers.containsKey(1) ? kAssessmentQuestions[0].options[_answers[1]!].englishText : "First-time mother"),
                _buildSummaryLine("Baby's Age", _answers.containsKey(2) ? kAssessmentQuestions[1].options[_answers[2]!].englishText : "Set"),
                _buildSummaryLine("Type of Support", supportNeededEng, valueColor: const Color(0xFF849467)),
                _buildSummaryLine("Priority Focus", supportFocusEng),
                if (userGoalEng != null) _buildSummaryLine("Your Goal", userGoalEng),
                Divider(height: 22, color: const Color(0xFF849467).withValues(alpha: 0.20)),

                // Emotional Climate flowing continuously without a nested compartment box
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
                    style: GoogleFonts.notoNastaliqUrdu(
                      fontSize: 12.5,
                      color: const Color(0xFF3A433C),
                      height: 1.75,
                    ),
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
                MaterialPageRoute(builder: (context) => const CompanionScreen()),
              );
            },
          ),
          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    if (_pendingSaveFuture != null) {
                      await _pendingSaveFuture;
                    }
                    if (!context.mounted) return;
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
              color: const Color(0xFF3A433C),
              fontWeight: FontWeight.w600,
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
          color: Colors.white.withValues(alpha: 0.34),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.62), width: 1.1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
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
                  Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: const Color(0xFF3A433C))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF849467), size: 14),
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
            decoration: BoxDecoration(
              color: const Color(0xFFE07A7F).withValues(alpha: 0.16),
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
            "آپ اکیلی نہیں ہیں، ہم آپ کے ساتھ ہیں۔",
            textDirection: TextDirection.rtl,
            style: GoogleFonts.notoNastaliqUrdu(
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF8F2830),
              height: 1.75,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Please reach out to these free, confidential, 24/7 helplines right away. Talking to someone can bring light in the darkest moments.",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: const Color(0xFF3A433C),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          // Helpline 1
          _buildHelplineWidget(
            name: "National Maternal Mental Health Hotline",
            urduName: "ماؤں کی ذہنی صحت کی ہیلپ لائن",
            number: "1-833-852-6262 (1-833-TLC-MAMA)",
          ),
          const SizedBox(height: 14),

          // Helpline 2
          _buildHelplineWidget(
            name: "988 Suicide & Crisis Lifeline",
            urduName: "988 ایمرجنسی سپورٹ ہیلپ لائن",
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
        width: 340,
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
                      MaterialPageRoute(builder: (context) => const CompanionScreen()),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white),
                  label: Text(
                    "Talk to Companion",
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
                    backgroundColor: const Color(0xFFF0E3CC).withValues(alpha: 0.75),
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.72), width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: Text(
                    "Go to Dashboard",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF3A433C),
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
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFFF0E3CC).withValues(alpha: 0.94),
            const Color(0xFFFAF3E6).withValues(alpha: 0.82),
            const Color(0xFFFAF6EE).withValues(alpha: 0.30),
          ],
          stops: const [0.0, 0.65, 1.0],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.72), width: 1.1),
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
              style: GoogleFonts.notoNastaliqUrdu(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF3A433C),
                height: 1.75,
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
