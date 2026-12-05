import pubspecRaw from '../../flutter_export/pubspec.yaml?raw';
import readmeRaw from '../../flutter_export/README.md?raw';
import mainDartRaw from '../../flutter_export/lib/main.dart?raw';
import themeDartRaw from '../../flutter_export/lib/theme/app_theme.dart?raw';
import modelsDartRaw from '../../flutter_export/lib/models/models.dart?raw';
import dictionaryDartRaw from '../../flutter_export/lib/data/dictionary_data.dart?raw';
import appStateDartRaw from '../../flutter_export/lib/state/app_state.dart?raw';
import bottomNavDartRaw from '../../flutter_export/lib/widgets/app_bottom_nav.dart?raw';
import imageFallbackDartRaw from '../../flutter_export/lib/widgets/network_image_fallback.dart?raw';
import topBarDartRaw from '../../flutter_export/lib/widgets/screen_top_bar.dart?raw';
import onboardingDartRaw from '../../flutter_export/lib/screens/onboarding_screen.dart?raw';
import accueilDartRaw from '../../flutter_export/lib/screens/accueil_screen.dart?raw';
import signesTexteDartRaw from '../../flutter_export/lib/screens/signes_texte_screen.dart?raw';
import voixTexteDartRaw from '../../flutter_export/lib/screens/voix_texte_screen.dart?raw';
import conversationDartRaw from '../../flutter_export/lib/screens/conversation_screen.dart?raw';
import appelDartRaw from '../../flutter_export/lib/screens/appel_screen.dart?raw';
import dictionnaireDartRaw from '../../flutter_export/lib/screens/dictionnaire_screen.dart?raw';
import urgenceDartRaw from '../../flutter_export/lib/screens/urgence_screen.dart?raw';
import reunionDartRaw from '../../flutter_export/lib/screens/reunion_screen.dart?raw';
import entretienDartRaw from '../../flutter_export/lib/screens/entretien_screen.dart?raw';
import contribuerDartRaw from '../../flutter_export/lib/screens/contribuer_screen.dart?raw';
import parametresDartRaw from '../../flutter_export/lib/screens/parametres_screen.dart?raw';

export const FLUTTER_FILES: { path: string; content: string }[] = [
  { path: 'rising_star_flutter/pubspec.yaml', content: pubspecRaw },
  { path: 'rising_star_flutter/README.md', content: readmeRaw },
  { path: 'rising_star_flutter/lib/main.dart', content: mainDartRaw },
  { path: 'rising_star_flutter/lib/theme/app_theme.dart', content: themeDartRaw },
  { path: 'rising_star_flutter/lib/models/models.dart', content: modelsDartRaw },
  { path: 'rising_star_flutter/lib/data/dictionary_data.dart', content: dictionaryDartRaw },
  { path: 'rising_star_flutter/lib/state/app_state.dart', content: appStateDartRaw },
  { path: 'rising_star_flutter/lib/widgets/app_bottom_nav.dart', content: bottomNavDartRaw },
  {
    path: 'rising_star_flutter/lib/widgets/network_image_fallback.dart',
    content: imageFallbackDartRaw,
  },
  { path: 'rising_star_flutter/lib/widgets/screen_top_bar.dart', content: topBarDartRaw },
  { path: 'rising_star_flutter/lib/screens/onboarding_screen.dart', content: onboardingDartRaw },
  { path: 'rising_star_flutter/lib/screens/accueil_screen.dart', content: accueilDartRaw },
  {
    path: 'rising_star_flutter/lib/screens/signes_texte_screen.dart',
    content: signesTexteDartRaw,
  },
  { path: 'rising_star_flutter/lib/screens/voix_texte_screen.dart', content: voixTexteDartRaw },
  {
    path: 'rising_star_flutter/lib/screens/conversation_screen.dart',
    content: conversationDartRaw,
  },
  { path: 'rising_star_flutter/lib/screens/appel_screen.dart', content: appelDartRaw },
  {
    path: 'rising_star_flutter/lib/screens/dictionnaire_screen.dart',
    content: dictionnaireDartRaw,
  },
  { path: 'rising_star_flutter/lib/screens/urgence_screen.dart', content: urgenceDartRaw },
  { path: 'rising_star_flutter/lib/screens/reunion_screen.dart', content: reunionDartRaw },
  { path: 'rising_star_flutter/lib/screens/entretien_screen.dart', content: entretienDartRaw },
  { path: 'rising_star_flutter/lib/screens/contribuer_screen.dart', content: contribuerDartRaw },
  { path: 'rising_star_flutter/lib/screens/parametres_screen.dart', content: parametresDartRaw },
];

const CRC_TABLE = (() => {
  const table = new Uint32Array(256);
  for (let i = 0; i < 256; i++) {
    let c = i;
    for (let k = 0; k < 8; k++) {
      c = (c & 1) !== 0 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    }
    table[i] = c >>> 0;
  }
  return table;
})();

function crc32(bytes: Uint8Array): number {
  let crc = 0xffffffff;
  for (let i = 0; i < bytes.length; i++) {
    crc = CRC_TABLE[(crc ^ bytes[i]) & 0xff] ^ (crc >>> 8);
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function buildZipBlob(files: { path: string; content: string }[]): Blob {
  const encoder = new TextEncoder();
  const localParts: Uint8Array[] = [];
  const centralParts: Uint8Array[] = [];
  let offset = 0;

  for (const file of files) {
    const nameBytes = encoder.encode(file.path);
    const dataBytes = encoder.encode(file.content);
    const crc = crc32(dataBytes);

    // Local file header (30 bytes + nameBytes)
    const localHeader = new Uint8Array(30 + nameBytes.length);
    const lv = new DataView(localHeader.buffer);
    lv.setUint32(0, 0x04034b50, true);
    lv.setUint16(4, 20, true); // version needed
    lv.setUint16(6, 0x0800, true); // UTF-8
    lv.setUint16(8, 0, true); // store (uncompressed)
    lv.setUint16(10, 0, true);
    lv.setUint16(12, 0, true);
    lv.setUint32(14, crc, true);
    lv.setUint32(18, dataBytes.length, true);
    lv.setUint32(22, dataBytes.length, true);
    lv.setUint16(26, nameBytes.length, true);
    lv.setUint16(28, 0, true);
    localHeader.set(nameBytes, 30);

    localParts.push(localHeader, dataBytes);

    // Central directory header (46 bytes + nameBytes)
    const centralHeader = new Uint8Array(46 + nameBytes.length);
    const cv = new DataView(centralHeader.buffer);
    cv.setUint32(0, 0x02014b50, true);
    cv.setUint16(4, 20, true);
    cv.setUint16(6, 20, true);
    cv.setUint16(8, 0x0800, true);
    cv.setUint16(10, 0, true);
    cv.setUint16(12, 0, true);
    cv.setUint16(14, 0, true);
    cv.setUint32(16, crc, true);
    cv.setUint32(20, dataBytes.length, true);
    cv.setUint32(24, dataBytes.length, true);
    cv.setUint16(28, nameBytes.length, true);
    cv.setUint16(30, 0, true);
    cv.setUint16(32, 0, true);
    cv.setUint16(34, 0, true);
    cv.setUint16(36, 0, true);
    cv.setUint32(38, 0, true);
    cv.setUint32(42, offset, true);
    centralHeader.set(nameBytes, 46);

    centralParts.push(centralHeader);
    offset += localHeader.length + dataBytes.length;
  }

  let centralSize = 0;
  for (const part of centralParts) centralSize += part.length;

  const endRecord = new Uint8Array(22);
  const ev = new DataView(endRecord.buffer);
  ev.setUint32(0, 0x06054b50, true);
  ev.setUint16(4, 0, true);
  ev.setUint16(6, 0, true);
  ev.setUint16(8, files.length, true);
  ev.setUint16(10, files.length, true);
  ev.setUint32(12, centralSize, true);
  ev.setUint32(16, offset, true);
  ev.setUint16(20, 0, true);

  return new Blob(
    [
      ...localParts.map((p) => p.buffer as ArrayBuffer),
      ...centralParts.map((p) => p.buffer as ArrayBuffer),
      endRecord.buffer as ArrayBuffer,
    ],
    { type: 'application/zip' }
  );
}

export function downloadFlutterProjectZip(): void {
  const blob = buildZipBlob(FLUTTER_FILES);
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = 'rising_star_flutter_dart.zip';
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  window.setTimeout(() => URL.revokeObjectURL(url), 1000);
}
