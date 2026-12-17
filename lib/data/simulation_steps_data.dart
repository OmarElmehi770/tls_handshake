import 'package:tls_handshake/domain/models/app_language.dart';
import 'package:tls_handshake/domain/models/simulation_step.dart';

/// Complete 7-step curriculum for the HTTPS / TLS Handshake (Classic RSA),
/// with pure Arabic and pure English text plus slower classroom durations.
const List<SimulationStep> kSimulationSteps = [
  SimulationStep(
    stepNumber: 1,
    shortLabel: LocalizedText(
      ar: 'قبل التشفير (HTTP)',
      en: 'Before Encryption (HTTP)',
    ),
    title: LocalizedText(
      ar: 'قبل التشفير: اتصال HTTP غير آمن',
      en: 'HTTP — Unsafe Plaintext Request',
    ),
    stage: SimulationStage.beforeConnection,
    cryptoMethod: CryptoMethod.none,
    whatHappens: LocalizedText(
      ar: 'يحاول المستخدم إرسال كلمة المرور عبر بروتوكول HTTP العادي دون أي تشفير، فتنتقل البيانات كنص واضح مكشوف عبر الشبكة.',
      en: 'The user attempts to send a password over standard HTTP with zero encryption. The data travels across the network as readable plaintext.',
    ),
    whyItMatters: LocalizedText(
      ar: 'أي متطفل على نفس الشبكة (مثل شبكة عامة) يستطيع قراءة كلمات المرور والبيانات البنكية بسهولة، لذلك نحتاج HTTPS ومصافحة TLS قبل إرسال أي بيانات.',
      en: 'Anyone sniffing the network (such as public Wi-Fi) can easily read passwords and banking details, which is why we need HTTPS and a TLS handshake first.',
    ),
    goldenRule: LocalizedText(
      ar: 'بدون مصافحة TLS: كل ما ترسله عبر الشبكة يظهر مكشوفاً تماماً أمام المتطفلين!',
      en: 'Without a TLS handshake, everything sent over the wire is exposed to eavesdroppers!',
    ),
    animationDuration: Duration(milliseconds: 5600),
    hackerInspection: HackerInspection(
      severity: HackerSeverity.danger,
      headline: LocalizedText(
        ar: 'تمت سرقة كلمة المرور فوراً!',
        en: 'Password stolen immediately!',
      ),
      statusBadge: LocalizedText(
        ar: 'غير مشفر',
        en: 'Unencrypted',
      ),
      interceptedPayload: LocalizedText(
        ar: 'password=1234',
        en: 'password=1234',
      ),
      detail: LocalizedText(
        ar: 'قرأ المتطفل كلمة المرور بوضوح تام لأن الاتصال يستخدم HTTP بلا تشفير.',
        en: 'The eavesdropper reads the password clearly because standard HTTP has no encryption.',
      ),
      triggerProgress: 0.45,
    ),
  ),
  SimulationStep(
    stepNumber: 2,
    shortLabel: LocalizedText(
      ar: 'طلب الاتصال الآمن',
      en: 'Client Hello',
    ),
    title: LocalizedText(
      ar: 'طلب الاتصال الآمن (بداية HTTPS)',
      en: 'Secure Connection Request (Client Hello)',
    ),
    stage: SimulationStage.connection,
    cryptoMethod: CryptoMethod.tlsInitiation,
    whatHappens: LocalizedText(
      ar: 'يرسل المتصفح رسالة البداية إلى خادم الويب ليطلب فتح جلسة اتصال مشفرة وآمنة عبر بروتوكول HTTPS.',
      en: 'The browser sends a Client Hello message to the web server asking to initiate an encrypted HTTPS / TLS session.',
    ),
    whyItMatters: LocalizedText(
      ar: 'قبل تبادل أي بيانات حساسة، يجب أن يتفق المتصفح والخادم على بدء مصافحة TLS وتجهيز قنوات الحماية.',
      en: 'Before sending any sensitive data, the browser and server must agree to start the TLS handshake and establish security parameters.',
    ),
    animationDuration: Duration(milliseconds: 5000),
    hackerInspection: HackerInspection(
      severity: HackerSeverity.neutral,
      headline: LocalizedText(
        ar: 'مجرد إشعار ببدء الاتصال',
        en: 'Just a connection greeting',
      ),
      statusBadge: LocalizedText(
        ar: 'طلب اتصال فقط',
        en: 'Handshake Start',
      ),
      interceptedPayload: LocalizedText(
        ar: 'طلب اتصال آمن عبر HTTPS',
        en: 'HTTPS Request / Client Hello',
      ),
      detail: LocalizedText(
        ar: 'يرى المتطفل أن المتصفح يطلب اتصالاً آمناً فقط، ولا توجد أي بيانات سرية أو كلمات مرور هنا.',
        en: 'The eavesdropper only sees a request to start a secure session—no secrets or passwords are exposed.',
      ),
      triggerProgress: 0.45,
    ),
  ),
  SimulationStep(
    stepNumber: 3,
    shortLabel: LocalizedText(
      ar: 'الشهادة والمفتاح العام',
      en: 'Certificate & Public Key',
    ),
    title: LocalizedText(
      ar: 'إرسال الشهادة الرقمية والمفتاح العام',
      en: 'Server Hello, Certificate & Public Key',
    ),
    stage: SimulationStage.connection,
    cryptoMethod: CryptoMethod.pkiCertificate,
    whatHappens: LocalizedText(
      ar: 'يرد خادم الويب بإرسال حزمة تحتوي على: الشهادة الرقمية ومفتاحه العام لتستقر داخل خزنة المتصفح.',
      en: 'The web server responds with a bundled packet containing its Digital Certificate and Public Key, which are stored in the browser vault.',
    ),
    whyItMatters: LocalizedText(
      ar: 'يحصل المتصفح على المفتاح العام ليتمكن لاحقاً من التشفير به، بينما يبقى المفتاح الخاص محجوزاً ومقفلاً داخل خزنة الخادم للأبد.',
      en: 'The browser receives the Public Key for encrypting later, while the Server Private Key stays strictly locked inside the server vault forever.',
    ),
    goldenRule: LocalizedText(
      ar: 'قاعدة مهمة: المفتاح الخاص لا يغادر خادم الويب أبداً ولا يُرسل عبر الشبكة!',
      en: 'Important: The Private Key never leaves the web server and is never sent over the wire!',
    ),
    animationDuration: Duration(milliseconds: 5800),
    hackerInspection: HackerInspection(
      severity: HackerSeverity.safe,
      headline: LocalizedText(
        ar: 'رؤية المفتاح العام آمنة تماماً',
        en: 'Seeing the Public Key is completely safe',
      ),
      statusBadge: LocalizedText(
        ar: 'معلومات عامة آمنة',
        en: 'Public Info (Safe)',
      ),
      interceptedPayload: LocalizedText(
        ar: 'الشهادة الرقمية + المفتاح العام',
        en: 'Digital Certificate + Public Key',
      ),
      detail: LocalizedText(
        ar: 'حتى لو التقط المتطفل المفتاح العام والشهادة، فهما مصممان للمشاركة العلنية ولا يمكن فك التشفير بهما.',
        en: 'Even if intercepted, the Public Key and Certificate are meant to be public and cannot decrypt secret messages.',
      ),
      triggerProgress: 0.42,
    ),
  ),
  SimulationStep(
    stepNumber: 4,
    shortLabel: LocalizedText(
      ar: 'التحقق من الهوية (CA)',
      en: 'CA Verification',
    ),
    title: LocalizedText(
      ar: 'التحقق من هوية الموقع عبر جهة التصديق',
      en: 'Identity Verification via Certificate Authority (CA)',
    ),
    stage: SimulationStage.connection,
    cryptoMethod: CryptoMethod.caVerification,
    whatHappens: LocalizedText(
      ar: 'يرسل المتصفح الشهادة الرقمية إلى جهة التصديق الموثوقة (CA) لفحصها، فتتأكد من صحتها وترد بشارة التحقق الخضراء؛ عندها يتحول شريط العنوان إلى اللون الأخضر مع قفل الأمان.',
      en: 'The browser sends the certificate to the trusted Certificate Authority (CA). The CA scans it and replies with ✔ Verified, turning the address bar green with a padlock icon.',
    ),
    whyItMatters: LocalizedText(
      ar: 'تمنع هذه الخطوة انتحال الشخصية والمواقع المزيفة، وتضمن للمستخدم أنه يتصل بالبنك الحقيقي وليس بموقع احتيالي.',
      en: 'This prevents website impersonation and fake lookalike servers, ensuring the user is connected to the genuine bank.',
    ),
    goldenRule: LocalizedText(
      ar: 'التشفير وحده لا يكفي؛ يجب التحقق من هوية الخادم عبر جهة التصديق (CA) لمنع المواقع المزيفة!',
      en: 'Encryption alone is not enough—CA verification prevents impersonation and fake websites!',
    ),
    animationDuration: Duration(milliseconds: 8200),
    hackerInspection: HackerInspection(
      severity: HackerSeverity.blocked,
      headline: LocalizedText(
        ar: 'فشل انتحال هوية الموقع',
        en: 'Website impersonation blocked',
      ),
      statusBadge: LocalizedText(
        ar: 'محمي بتوقيع CA',
        en: 'CA Protected',
      ),
      interceptedPayload: LocalizedText(
        ar: 'تم التحقق بواسطة جهة التصديق ✔',
        en: 'Verified by Trusted CA ✔',
      ),
      detail: LocalizedText(
        ar: 'لا يستطيع المتطفل تزوير شهادة موقع حقيقي لأنها موقعة رقمياً من جهة التصديق الموثوقة.',
        en: 'An attacker cannot forge a valid certificate because it is digitally signed by the Certificate Authority.',
      ),
      triggerProgress: 0.25,
    ),
  ),
  SimulationStep(
    stepNumber: 5,
    shortLabel: LocalizedText(
      ar: 'تشفير المفتاح المشترك',
      en: 'Encrypt Common Key',
    ),
    title: LocalizedText(
      ar: 'إنشاء المفتاح المشترك وتشفيره بالمفتاح العام',
      en: 'Create & Encrypt Common Key (Client Side)',
    ),
    stage: SimulationStage.keyExchange,
    cryptoMethod: CryptoMethod.rsaEncrypt,
    whatHappens: LocalizedText(
      ar: 'ينشئ المتصفح مفتاحاً مشتركاً جديداً باللون الأخضر، ثم يستخدم المفتاح العام للخادم لقفل هذا المفتاح داخل صندوق مشفر وإرساله عبر الشبكة.',
      en: 'The browser generates a new Common Key (Symmetric Key), locks it inside an encrypted box using the Server Public Key, and sends it to the server.',
    ),
    whyItMatters: LocalizedText(
      ar: 'نستخدم التشفير بالمفتاح العام لنقل المفتاح المشترك الصغير بأمان تام عبر شبكة غير موثوقة قد يراقبها متطفلون.',
      en: 'Public-key cryptography safely wraps and delivers the small Common Key across a network that eavesdroppers may be watching.',
    ),
    animationDuration: Duration(milliseconds: 9200),
    hackerInspection: HackerInspection(
      severity: HackerSeverity.blocked,
      headline: LocalizedText(
        ar: 'المتطفل عاجز عن فتح الصندوق!',
        en: 'Eavesdropper fails to open the box!',
      ),
      statusBadge: LocalizedText(
        ar: 'صندوق مقفل',
        en: 'Locked Box',
      ),
      interceptedPayload: LocalizedText(
        ar: '❓ مشفر — لا أملك المفتاح الخاص',
        en: '❓ Encrypted — No Private Key',
      ),
      detail: LocalizedText(
        ar: 'رغم أن المتطفل يملك المفتاح العام، لا يمكن فتح الصندوق بالمفتاح العام؛ الفتح يتطلب المفتاح الخاص!',
        en: 'Even though the attacker has the Public Key, only the Server Private Key can unlock this encrypted box.',
      ),
      triggerProgress: 0.80,
    ),
  ),
  SimulationStep(
    stepNumber: 6,
    shortLabel: LocalizedText(
      ar: 'فك القفل بالمفتاح الخاص',
      en: 'Unlock Common Key',
    ),
    title: LocalizedText(
      ar: 'فك التشفير والحصول على المفتاح المشترك',
      en: 'Decrypt & Store Common Key (Server Side)',
    ),
    stage: SimulationStage.keyExchange,
    cryptoMethod: CryptoMethod.rsaDecrypt,
    whatHappens: LocalizedText(
      ar: 'يستخدم خادم الويب مفتاحه الخاص السري لفتح الصندوق المشفر وإخراج المفتاح المشترك وحفظه في خزنته، فتتوهج الخزنتان باللون الأخضر لتأكيد تطابقهما.',
      en: 'The server uses its amber Private Key to unlock the encrypted box and save the Common Key in its vault. Both vaults pulse emerald green to show they share the exact same key.',
    ),
    whyItMatters: LocalizedText(
      ar: 'الآن يمتلك المتصفح والخادم نفس المفتاح المشترك السري دون أن يراه أو يعرفه أي طرف ثالث على الشبكة.',
      en: 'Both Browser and Server now securely hold the exact same Common Key without any third party ever seeing it.',
    ),
    goldenRule: LocalizedText(
      ar: 'القاعدة الذهبية: المفتاح العام يقفل الصندوق، والمفتاح الخاص وحده يفتحه!',
      en: 'Golden Rule: The Public Key locks the box, and only the Private Key unlocks it!',
    ),
    animationDuration: Duration(milliseconds: 8400),
    hackerInspection: HackerInspection(
      severity: HackerSeverity.blocked,
      headline: LocalizedText(
        ar: 'تطابق المفتاح المشترك بأمان تام',
        en: 'Common Key matched securely',
      ),
      statusBadge: LocalizedText(
        ar: 'لا يملك المفتاح الخاص',
        en: 'No Private Key',
      ),
      interceptedPayload: LocalizedText(
        ar: '🔒 صندوق مقفل — غير قابل للقراءة',
        en: '🔒 Enc(Common Key) — Unreadable',
      ),
      detail: LocalizedText(
        ar: 'تمت عملية فك التشفير داخل خادم الويب فقط باستخدام المفتاح الخاص السري.',
        en: 'Decryption happened strictly inside the Web Server using its secret Private Key.',
      ),
      triggerProgress: 0.25,
    ),
  ),
  SimulationStep(
    stepNumber: 7,
    shortLabel: LocalizedText(
      ar: 'تبادل البيانات بسرعة وأمان',
      en: 'Encrypted Data Flow',
    ),
    title: LocalizedText(
      ar: 'تبادل البيانات بسرعة وأمان تام',
      en: 'Fast Bi-Directional Encrypted Communication',
    ),
    stage: SimulationStage.dataCommunication,
    cryptoMethod: CryptoMethod.symmetricCommonKey,
    whatHappens: LocalizedText(
      ar: 'تتدفق البيانات بالاتجاهين بين المتصفح والخادم؛ تُشفّر عند المرسل إلى رموز غير مفهومة عبر المفتاح المشترك، وتُفك عند المستقبل فوراً.',
      en: 'Data flows quickly in both directions between Browser and Server—scrambled into ciphertext with the Common Key on the wire and decrypted on arrival.',
    ),
    whyItMatters: LocalizedText(
      ar: 'التشفير بالمفتاح المشترك أسرع بآلاف المرات من التشفير بالمفتاح العام، لذلك يُستخدم لتشفير صفحات الويب والفيديو وجميع البيانات اليومية.',
      en: 'Common-key (symmetric) cryptography is thousands of times faster than Public-key cryptography, making it ideal for real-time web traffic.',
    ),
    goldenRule: LocalizedText(
      ar: 'المفتاح العام = مشاركة المفتاح بأمان  |  المفتاح المشترك = تشفير البيانات بسرعة',
      en: 'Public-key = Share Key Safely  |  Common-key = Encrypt Data Fast',
    ),
    animationDuration: Duration(milliseconds: 4500),
    hackerInspection: HackerInspection(
      severity: HackerSeverity.blocked,
      headline: LocalizedText(
        ar: 'يرى المتطفل رموزاً عشوائية فقط!',
        en: 'Eavesdropper sees only gibberish!',
      ),
      statusBadge: LocalizedText(
        ar: 'محمي بالمفتاح المشترك',
        en: 'Symmetric Encrypted',
      ),
      interceptedPayload: LocalizedText(
        ar: '***###@@@  x8#k2!pQ  m9\$vL4@z',
        en: '***###@@@  x8#k2!pQ  m9\$vL4@z',
      ),
      detail: LocalizedText(
        ar: 'جميع الحزم الصادرة والواردة مشفرة بالكامل، ولا يمكن استعادة النص الأصلي بدون المفتاح المشترك.',
        en: 'All packets in both directions are scrambled; plaintext cannot be recovered without the shared Common Key.',
      ),
      triggerProgress: 0.0,
    ),
  ),
];
