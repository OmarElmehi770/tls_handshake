import 'package:tls_handshake/domain/models/app_language.dart';

/// Centralized strict Arabic (AR) and pure English (EN) strings for all UI chrome.
abstract final class AppStrings {
  // App & Header
  static const appTitle = LocalizedText(
    ar: 'محاكي بروتوكول HTTPS / TLS',
    en: 'HTTPS / TLS Handshake Simulator',
  );

  static const headerSubtitlePrefix = LocalizedText(
    ar: 'تبادل المفاتيح الكلاسيكي RSA • الخطوة',
    en: 'Classic RSA Key Exchange • Step',
  );

  static String headerSubtitle(AppLanguage lang, int stepNumber) {
    if (lang.isArabic) {
      return '${headerSubtitlePrefix.ar} $stepNumber من 7';
    }
    return '${headerSubtitlePrefix.en} $stepNumber of 7';
  }

  // Legend Chips
  static const legendPublicKey = LocalizedText(
    ar: 'المفتاح العام',
    en: 'Public Key',
  );
  static const legendPrivateKey = LocalizedText(
    ar: 'المفتاح الخاص',
    en: 'Private Key',
  );
  static const legendCommonKey = LocalizedText(
    ar: 'المفتاح المشترك',
    en: 'Common Key',
  );
  static const legendCaCert = LocalizedText(
    ar: 'الشهادة / CA',
    en: 'Cert / CA',
  );

  // Network Nodes
  static const browserTitle = LocalizedText(
    ar: 'المتصفح',
    en: 'Browser',
  );
  static const browserSubtitle = LocalizedText(
    ar: 'تطبيق العميل',
    en: 'Client Application',
  );
  static const serverTitle = LocalizedText(
    ar: 'خادم الويب',
    en: 'Web Server',
  );
  static const serverSubtitle = LocalizedText(
    ar: 'خادم البنك (mybank.com)',
    en: 'mybank.com Host',
  );
  static const caTitle = LocalizedText(
    ar: 'جهة التصديق (CA)',
    en: 'Certificate Authority (CA)',
  );
  static const caSubtitle = LocalizedText(
    ar: 'الجهة الموثوقة للتحقق',
    en: 'Trusted Identity Verifier',
  );
  static const caIdleNotice = LocalizedText(
    ar: 'طرف ثالث موثوق للتحقق من هوية الخوادم',
    en: 'Trusted third party verifying server identity',
  );
  static const caScanningNotice = LocalizedText(
    ar: 'جاري فحص التوقيع والشهادة...',
    en: 'Scanning certificate & signature...',
  );
  static const caVerifiedNotice = LocalizedText(
    ar: '✔ الشهادة أصلية والموقع حقيقي',
    en: '✔ Genuine Certificate & Verified Site',
  );

  // Address Bar
  static const addressVerified = LocalizedText(
    ar: 'موثّق',
    en: 'Verified',
  );
  static const addressUnsafe = LocalizedText(
    ar: 'غير آمن',
    en: 'Unsafe',
  );
  static const addressNegotiating = LocalizedText(
    ar: 'جاري التحقق',
    en: 'Handshaking',
  );

  // Key Vault
  static const vaultTitle = LocalizedText(
    ar: 'خزنة المفاتيح والشهادات',
    en: 'Keyring / Vault',
  );
  static const vaultEmpty = LocalizedText(
    ar: 'لا توجد مفاتيح بعد',
    en: 'No keys stored yet',
  );

  // Micro-animations inside Browser & Server
  static const clientGeneratingKey = LocalizedText(
    ar: 'توليد المفتاح المشترك الجديد...',
    en: 'Generating new Common Key...',
  );
  static const clientLockingKey = LocalizedText(
    ar: 'تم قفل المفتاح المشترك بالمفتاح العام',
    en: 'Common Key locked with Public Key',
  );
  static const serverUnlockingKey = LocalizedText(
    ar: 'استخدام المفتاح الخاص لفتح الصندوق...',
    en: 'Unlocking box with Private Key...',
  );
  static const serverExtractedKey = LocalizedText(
    ar: 'تم فك القفل واستخراج المفتاح المشترك!',
    en: 'Unlocked! Common Key extracted',
  );

  // Packets
  static const packetHttpSub = LocalizedText(
    ar: 'نص مكشوف عبر HTTP',
    en: 'HTTP Plaintext',
  );
  static const packetClientHelloTitle = LocalizedText(
    ar: 'طلب اتصال آمن',
    en: 'Client Hello',
  );
  static const packetClientHelloSub = LocalizedText(
    ar: 'بدء جلسة HTTPS / TLS',
    en: 'HTTPS / TLS Request',
  );
  static const packetCertLabel = LocalizedText(
    ar: 'الشهادة الرقمية',
    en: 'Digital Cert',
  );
  static const packetPubKeyLabel = LocalizedText(
    ar: 'المفتاح العام',
    en: 'Public Key',
  );
  static const packetCaQueryTitle = LocalizedText(
    ar: 'التحقق من الشهادة؟',
    en: 'Verify Certificate?',
  );
  static const packetCaQuerySub = LocalizedText(
    ar: 'طلب فحص لجهة التصديق',
    en: 'Query to CA',
  );
  static const packetCaReplyTitle = LocalizedText(
    ar: '✔ موقع موثّق',
    en: '✔ Verified',
  );
  static const packetCaReplySub = LocalizedText(
    ar: 'الشهادة أصلية وحقيقية',
    en: 'Authentic Website',
  );
  static const packetEncBoxTitle = LocalizedText(
    ar: 'صندوق مشفر (المفتاح المشترك)',
    en: 'Enc(Common Key)',
  );
  static const packetEncBoxSub = LocalizedText(
    ar: 'مقفل بالمفتاح العام',
    en: 'Locked with Public Key',
  );
  static const packetSyncTitle = LocalizedText(
    ar: 'تطابق المفتاح المشترك ✔',
    en: 'Common Key Synced ✔',
  );
  static const packetSyncSub = LocalizedText(
    ar: 'الطرفان يملكان المفتاح نفسه الآن',
    en: 'Both sides share the exact key',
  );
  static const packetEncryptedState = LocalizedText(
    ar: 'مشفر على الشبكة',
    en: 'Encrypted on Wire',
  );
  static const packetDecryptedState = LocalizedText(
    ar: 'تم فك التشفير',
    en: 'Decrypted',
  );

  // Hacker Overlay
  static const hackerTitle = LocalizedText(
    ar: 'المتطفل',
    en: 'Eavesdropper',
  );
  static const hackerWaitingBadge = LocalizedText(
    ar: 'في الانتظار',
    en: 'Listening',
  );
  static const hackerWaitingPayload = LocalizedText(
    ar: 'مراقبة خط الشبكة...',
    en: 'Sniffing network wire...',
  );
  static const hackerWaitingHeadline = LocalizedText(
    ar: 'يراقب الحزم المارة عبر الشبكة...',
    en: 'Watching packets cross the wire...',
  );

  // Stage Paused Indicator & Summary
  static const pausedBadge = LocalizedText(
    ar: 'متوقف مؤقتاً',
    en: 'Paused',
  );
  static const pausedHint = LocalizedText(
    ar: 'اضغط Space للاستئناف',
    en: 'Press Space to resume',
  );

  static const step7SummaryBanner = LocalizedText(
    ar: 'المفتاح العام = مشاركة المفتاح بأمان  |  المفتاح المشترك = تشفير البيانات بسرعة',
    en: 'Public-key = Share Key Safely  |  Common-key = Encrypt Data Fast',
  );
  static const step7CompareShortBtn = LocalizedText(
    ar: 'لماذا لا نستخدم المفتاح العام لكل البيانات؟',
    en: 'Why not use Public Key for all data?',
  );

  // Explanation Panel
  static String stepCounter(AppLanguage lang, int stepNumber) {
    if (lang.isArabic) {
      return 'الخطوة $stepNumber من 7';
    }
    return 'Step $stepNumber of 7';
  }

  static const securityInsightLabel = LocalizedText(
    ar: 'الأسلوب الأمني المستخدم',
    en: 'Cryptographic Method (Security Insight)',
  );
  static const whatHappensTitle = LocalizedText(
    ar: 'ماذا يحدث في هذه الخطوة؟',
    en: 'What is happening?',
  );
  static const whyItMattersTitle = LocalizedText(
    ar: 'لماذا هذه الخطوة مهمة؟',
    en: 'Why does it matter?',
  );
  static const hackerInsightTitle = LocalizedText(
    ar: 'ماذا يرى المتطفل على الشبكة؟',
    en: 'What can the Eavesdropper see?',
  );
  static const step7ComparePanelBtn = LocalizedText(
    ar: 'مقارنة السرعة: المفتاح العام أم المشترك؟',
    en: 'Compare Speed: Common Key vs Public Key',
  );

  // Control Bar
  static const previousBtn = LocalizedText(
    ar: 'السابق',
    en: 'Previous',
  );
  static const replayBtn = LocalizedText(
    ar: 'إعادة الخطوة',
    en: 'Replay',
  );
  static const pauseBtn = LocalizedText(
    ar: 'إيقاف مؤقت',
    en: 'Pause',
  );
  static const resumeBtn = LocalizedText(
    ar: 'استئناف',
    en: 'Resume',
  );
  static const nextBtn = LocalizedText(
    ar: 'التالي',
    en: 'Next',
  );
  static const autoPlayLabel = LocalizedText(
    ar: 'تشغيل تلقائي',
    en: 'Auto-Play',
  );
  static const speedLabel = LocalizedText(
    ar: 'السرعة',
    en: 'Speed',
  );
  static const stepGuideBtn = LocalizedText(
    ar: 'شرح الخطوة',
    en: 'Step Guide',
  );
  static const autoShortLabel = LocalizedText(
    ar: 'تلقائي',
    en: 'Auto',
  );
  static const caCompactIdle = LocalizedText(
    ar: 'جهة موثوقة',
    en: 'Trusted CA',
  );
  static const zoomInTooltip = LocalizedText(
    ar: 'تكبير',
    en: 'Zoom In',
  );
  static const zoomOutTooltip = LocalizedText(
    ar: 'تصغير',
    en: 'Zoom Out',
  );
  static const resetViewTooltip = LocalizedText(
    ar: 'إعادة ضبط العرض',
    en: 'Reset View',
  );

  // Step 5 Box-Locking Micro-Animation (4 sequential phases)
  static const step5BoxTitle = LocalizedText(
    ar: 'تجهيز الصندوق المشفر',
    en: 'Encryption Box Stage',
  );
  static const step5Phase1Caption = LocalizedText(
    ar: 'إنشاء المفتاح المشترك...',
    en: 'Generating Common Key...',
  );
  static const step5Phase2Caption = LocalizedText(
    ar: 'وضع المفتاح المشترك داخل الصندوق',
    en: 'Placing Common Key inside box',
  );
  static const step5Phase3Caption = LocalizedText(
    ar: 'قفل الصندوق بالمفتاح العام للخادم',
    en: "Locking box with Server's Public Key",
  );
  static const step5Phase4Caption = LocalizedText(
    ar: 'إطلاق الصندوق المشفر عبر الشبكة',
    en: 'Launching encrypted box on wire',
  );

  // Step 6 Box-Unlocking Micro-Animation (3 sequential phases)
  static const step6BoxTitle = LocalizedText(
    ar: 'فك تشفير الصندوق',
    en: 'Decryption Box Stage',
  );
  static const step6Phase1Caption = LocalizedText(
    ar: 'فتح الصندوق بالمفتاح الخاص للخادم',
    en: "Unlocking box with Server's Private Key",
  );
  static const step6Phase2Caption = LocalizedText(
    ar: 'استخراج المفتاح المشترك',
    en: 'Extracting Common Key',
  );
  static const step6Phase3Caption = LocalizedText(
    ar: 'تمت إضافة المفتاح المشترك للخزنة',
    en: 'Common Key added to vault',
  );

  // Speed Comparison Modal
  static const modalTitle = LocalizedText(
    ar: 'لماذا لا نستخدم المفتاح العام لكل البيانات؟',
    en: 'Why not use Public Key for all data?',
  );
  static const modalSubtitle = LocalizedText(
    ar: 'مقارنة سرعة التشفير المتماثل مقابل غير المتماثل',
    en: 'Common-key vs Public-key Cryptography Speed',
  );
  static const commonKeyBarTitle = LocalizedText(
    ar: 'المفتاح المشترك (تشفير متماثل)',
    en: 'Common Key (Symmetric / AES)',
  );
  static const commonKeyBarBadge = LocalizedText(
    ar: '⚡ سريع جداً (~1000 مرة أسرع)',
    en: '⚡ Fast (~1000x faster)',
  );
  static const commonKeyBarCaption = LocalizedText(
    ar: 'عمليات خفيفة وفائقة السرعة؛ مثالية لتشفير صفحات الويب والفيديو والملفات الكبيرة.',
    en: 'Lightweight operations ideal for encrypting webpages, video streams, and bulk data.',
  );
  static const publicKeyBarTitle = LocalizedText(
    ar: 'المفتاح العام (تشفير غير متماثل RSA)',
    en: 'Public Key (Asymmetric / RSA)',
  );
  static const publicKeyBarBadge = LocalizedText(
    ar: '🐢 بطيء حسابياً',
    en: '🐢 Slow (Heavy Math)',
  );
  static const publicKeyBarCaption = LocalizedText(
    ar: 'يعتمد على حسابات رياضية ثقيلة بأعداد أولية ضخمة؛ ممتاز لتأمين المفتاح المشترك فقط.',
    en: 'Uses heavy prime-number modular arithmetic; great for securing the tiny Common Key only.',
  );
  static const modalTakeaway = LocalizedText(
    ar: 'الخلاصة الذهبية (التشفير الهجين):\n'
        'يجمع بروتوكول TLS بين أفضل ما في الطريقتين:\n'
        '1) المفتاح العام لتأمين ومشاركة المفتاح المشترك في البداية.\n'
        '2) المفتاح المشترك لتشفير جميع البيانات بسرعة فائقة طوال الجلسة.',
    en: 'Key Takeaway (Hybrid Cryptography):\n'
        'TLS combines the strengths of both methods:\n'
        '1) Public-key cryptography safely exchanges the Common Key at startup.\n'
        '2) Common-key cryptography encrypts all session traffic at high speed.',
  );
  static const modalReplayBtn = LocalizedText(
    ar: 'إعادة سباق السرعة',
    en: 'Replay Speed Race',
  );
  static const modalCloseBtn = LocalizedText(
    ar: 'فهمت!',
    en: 'Got it!',
  );
}
