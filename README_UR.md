# Akram Islamic 1122 — Android Flutter project

یہ پہلا قابلِ توسیع MVP ہے، مکمل تیار شدہ APK نہیں۔ اس میں Home، نماز کے اوقات (GPS + Karachi calculation method)، قبلہ کمپاس، محفوظ رہنے والی ڈیجیٹل تسبیح اور چند روزمرہ دعائیں شامل ہیں۔

## APK بنانے کا طریقہ
1. کمپیوٹر پر Flutter SDK اور Android Studio انسٹال کریں۔
2. اس فولڈر کو extract کریں۔
3. Terminal میں اس فولڈر کے اندر چلائیں:
   `flutter create . --platforms=android`
4. پھر:
   `flutter pub get`
5. AndroidManifest.xml میں دی گئی location permissions برقرار رکھیں۔
6. APK بنائیں:
   `flutter build apk --release`
7. APK یہاں ملے گی:
   `build/app/outputs/flutter-apk/app-release.apk`

## اہم نوٹس
- یہ source project ہے؛ اس ماحول میں Flutter/Android SDK دستیاب نہ ہونے کی وجہ سے APK compile اور device-test نہیں کی گئی۔
- نماز کے اوقات کراچی calculation method سے calculate ہوتے ہیں؛ اپنے مقامی مسجد کے timetable سے تصدیق کریں۔
- Qibla کے لیے GPS اور magnetometer/compass درکار ہیں؛ موبائل کو ہموار رکھیں اور compass calibrate کریں۔
- Quran مکمل متن، تراجم، آڈیو تلاوت، 99 اسماء اور Hijri calendar اگلے مرحلے میں مستند/مجاز ڈیٹا کے ساتھ شامل کیے جائیں گے۔
- اصل APK کی proprietary source code اس پراجیکٹ میں شامل نہیں؛ یہ نئی implementation ہے۔
