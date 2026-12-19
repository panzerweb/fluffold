import 'package:fluffold/src/models/file_entity.dart';
import 'package:fluffold/src/template/core/app_colors_template.dart';
import 'package:fluffold/src/template/core/app_text_styles_template.dart';
import 'package:fluffold/src/template/core/app_theme_template.dart';
import 'package:fluffold/src/template/core/utils/debouncer_template.dart';
import 'package:fluffold/src/template/core/utils/formatters_template.dart';
import 'package:fluffold/src/template/core/utils/validators_template.dart';

final List<FileEntity> utilityFiles = [
  FileEntity(
    fileNameWithExtension: 'validators.dart',
    content: ValidatorsTemplate.content,
  ),
  FileEntity(
    fileNameWithExtension: 'formatters.dart',
    content: FormattersTemplate.content,
  ),
  FileEntity(
    fileNameWithExtension: 'debouncer.dart',
    content: DebouncerTemplate.content,
  ),
];

final List<FileEntity> styleFiles = [
  FileEntity(
    fileNameWithExtension: 'app_colors.dart',
    content: AppColorsTemplate.content,
  ),
  FileEntity(
    fileNameWithExtension: 'app_text_styles.dart',
    content: AppTextStylesTemplate.content,
  ),
  FileEntity(
    fileNameWithExtension: 'app_theme.dart',
    content: AppThemeTemplate.content,
  ),
];
