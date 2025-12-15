import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_app/providers/locale_provider.dart';
import 'package:my_app/l10n/app_localizations.dart';

class LanguageSettingPage extends StatelessWidget {
  const LanguageSettingPage({super.key});

  final Color _primaryColor = const Color(0xFF1F3D5B);
  final Color _accentColor = const Color(0xFF4DB6AC);
  final Color _lightColor = const Color(0xFFF7F9FC);

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final l10n = AppLocalizations.of(context)!;

    // 確保這裡取出的 string 與下面 Radio 的 value 格式一致 (例如都是 'en' 而不是 'en_US')
    final String selectedLanguage = localeProvider.localeCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.languageSettingsTitle,
          style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: _primaryColor),
      ),
      backgroundColor: _lightColor,
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            l10n.selectYourLanguage,
            style: TextStyle(
              color: _primaryColor.withOpacity(0.7),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 4,
            shadowColor: Colors.black.withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                // 修正 1: 改為 'en'
                _buildLanguageTile(
                  context,
                  'English', // 通常顯示 English 即可，除非你有分 UK/US
                  'en', // 對應 app_localizations_en.dart
                  selectedLanguage,
                ),
                const Divider(height: 1, indent: 20, endIndent: 20),

                // 修正 2: 根據截圖只有 app_localizations_zh.dart
                // 如果你的 arb 檔是 app_zh.arb，這裡只能用 'zh'。
                // 如果你想區分繁體，需要將 arb 檔改名為 app_zh_TW.arb 並重新生成，那邊才會出現 _zh_TW.dart
                _buildLanguageTile(
                  context,
                  '中文 (繁體)',
                  'zh', // 對應 app_localizations_zh.dart
                  selectedLanguage,
                ),
                const Divider(height: 1, indent: 20, endIndent: 20),

                // 修正 3: 改為 'id'
                _buildLanguageTile(
                  context,
                  'Bahasa Indonesia',
                  'id', // 對應 app_localizations_id.dart
                  selectedLanguage,
                ),

                // 刪除了重複的 '中文' 選項，因為截圖顯示只有一個 zh 檔案。
                // 如果你需要同時支援簡體和繁體，你需要建立 app_zh_CN.arb 和 app_zh_TW.arb
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    String title,
    String languageCode,
    String selectedLanguage,
  ) {
    // 這裡增加一個防呆，處理有時 Locale 帶有國家碼的情況 (例如 'en_US' 應該視為 'en')
    // 但最好的方式還是由 Provider 統一管理
    final isSelected =
        selectedLanguage == languageCode ||
        selectedLanguage.startsWith(languageCode + '_');

    return RadioListTile<String>(
      title: Text(
        title,
        style: TextStyle(color: _primaryColor, fontWeight: FontWeight.w600),
      ),
      value: languageCode,
      // 這裡直接比較
      groupValue: selectedLanguage,
      onChanged: (String? value) {
        if (value != null) {
          // 這裡呼叫 Provider 設定新的語言
          context.read<LocaleProvider>().setLocale(value);
        }
      },
      activeColor: _accentColor,
      controlAffinity: ListTileControlAffinity.trailing,
      selected: isSelected, // 顯式設定選中狀態顏色
    );
  }
}
