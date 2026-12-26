import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voicelift/core/theme/app_theme.dart';
import 'package:voicelift/core/constants/app_constants.dart';
import 'package:voicelift/core/utils/entities.dart';
import 'package:voicelift/features/scan/domain/usecases/scan_usecases.dart';
import 'package:voicelift/features/scan/presentation/bloc/scan_bloc.dart';

class LanguageSelector extends StatelessWidget {
  final String selectedCode;
  final List<SupportedLanguage> languages;
  final ValueChanged<String> onSelected;
  const LanguageSelector({super.key, required this.selectedCode, required this.languages, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: selectedCode,
        icon: Icon(Icons.language_rounded, color: AppColors.primary, size: 20),
        items: languages.map((lang) => DropdownMenuItem(value: lang.code, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(lang.nativeName, style: AppTextStyles.labelLarge)))).toList(),
        onChanged: (code) {
          if (code != null) onSelected(code);
        },
      ),
    );
  }
}
