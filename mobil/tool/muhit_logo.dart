import 'dart:io';

void main() {
  const root = 'android/app/src/main';

  final manifest = File('$root/AndroidManifest.xml');

  if (!manifest.existsSync() ||
      !manifest.readAsStringSync().contains('@mipmap/ic_launcher')) {
    throw StateError(
      'mobil klasörünü ve AndroidManifest.xml dosyasını kontrol et.',
    );
  }

  const ns = 'http://schemas.android.com/apk/res/android';

  // Web sitesindeki orijinal marka renkleri
  const navy = '#051625';
  const mint = '#80F3D7';

  // web/public/isaret.svg orijinal çizimleri
  const pin =
      'M21 43C17.3 39.5 4 27.7 4 18.4a17 17 0 0 1 34 0c0 9.6-13.4 21.2-17 24.6Z';

  const city = 'M11 24v-7l6-3v15m0-1V11l7-3v25m0-17 7 3v6';

  String stroke(String d) =>
      '''
    <path
        android:fillColor="#00000000"
        android:strokeColor="$mint"
        android:strokeWidth="2.5"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="$d"/>
''';

  String vector(int size, double scale, {bool solid = false}) =>
      '''
<vector xmlns:android="$ns"
    android:width="${size}dp"
    android:height="${size}dp"
    android:viewportWidth="108"
    android:viewportHeight="108">

    ${solid ? '<path android:fillColor="$navy" android:pathData="M0,0H108V108H0Z"/>' : ''}

    <group
        android:pivotX="21"
        android:pivotY="22.2"
        android:translateX="33"
        android:translateY="31.8"
        android:scaleX="$scale"
        android:scaleY="$scale">

        ${stroke(pin)}

        ${stroke(city)}

    </group>
</vector>
''';

  // Android 12 ve üzeri açılış ekranı
  const theme = '''
<resources>

    <style
        name="LaunchTheme"
        parent="@android:style/Theme.Black.NoTitleBar">

        <item name="android:windowSplashScreenBackground">@color/muhit_navy</item>

        <item name="android:windowSplashScreenAnimatedIcon">@drawable/muhit_splash</item>

        <item name="android:windowBackground">@color/muhit_navy</item>

    </style>

</resources>
''';

  final files = <String, String>{
    // Orijinal uygulama logosu
    'drawable/muhit_mark.xml': vector(108, 1.22),

    // Splash ekranı logosu
    'drawable/muhit_splash.xml': vector(288, 0.92),

    // Web marka rengi
    'values/muhit_colors.xml':
        '<resources><color name="muhit_navy">$navy</color></resources>\n',

    // Eski Android sürümleri
    'mipmap-anydpi-v21/ic_launcher.xml': vector(48, 1.62, solid: true),

    // Modern Android uygulama ikonu
    'mipmap-anydpi-v26/ic_launcher.xml':
        '''
<adaptive-icon xmlns:android="$ns">

    <background android:drawable="@color/muhit_navy"/>

    <foreground android:drawable="@drawable/muhit_mark"/>

</adaptive-icon>
''',

    // Android 12 öncesi açılış ekranı
    'drawable-v23/launch_background.xml':
        '''
<layer-list xmlns:android="$ns">

    <item android:drawable="@color/muhit_navy"/>

    <item
        android:gravity="center"
        android:width="288dp"
        android:height="288dp"
        android:drawable="@drawable/muhit_splash"/>

</layer-list>
''',

    'values-v31/muhit_splash.xml': theme,

    'values-night-v31/muhit_splash.xml': theme,
  };

  // Mevcut özel kaynakları koru
  for (final entry in files.entries) {
    final file = File('$root/res/${entry.key}');

    if (!file.existsSync()) continue;

    final old = file.readAsStringSync().replaceAll('\r\n', '\n');

    if (old == entry.value) continue;

    if (!old.contains('#80EED6') &&
        !old.contains('#04121E') &&
        !old.contains('@drawable/muhit_mark') &&
        !old.contains('@drawable/muhit_splash')) {
      throw StateError('Mevcut dosya korundu. ${entry.key}');
    }
  }

  // Android kaynaklarını oluştur
  for (final entry in files.entries) {
    final file = File('$root/res/${entry.key}');

    file.parent.createSync(recursive: true);

    file.writeAsStringSync(entry.value);
  }

  print('MUHİT web logosu ve açılış ekranı hazır.');
}
