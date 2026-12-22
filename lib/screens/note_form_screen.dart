// 화면 3 — 메모 작성 및 수정 화면
// Form 입력 검증 후 POST 또는 PATCH를 통해 서버에 저장한다.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../viewmodels/note_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/dark_pattern_demo.dart';

/// StatefulWidget: 입력 내용, 카테고리, 저장 상태 등을 관리한다.
class NoteFormScreen extends StatefulWidget {
  const NoteFormScreen({super.key, this.initial});

  // null이면 새로운 메모 작성, 기존 데이터가 있으면 수정
  final Note? initial;

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _title = TextEditingController(text: widget.initial?.title);

  late final _content = TextEditingController(text: widget.initial?.content);

  late String? _category = noteCategories.contains(widget.initial?.category)
      ? widget.initial?.category
      : null;

  late bool _isFavorite = widget.initial?.isFavorite ?? false;

  bool _saving = false;
  bool _triedSubmit = false;

  bool get _isNew => widget.initial == null;

  static const yellow = Color(0xFFFFD54F);
  static const paper = Color(0xFFFFFEF7);

  static const _errorStyle = TextStyle(
    color: Color(0xFF9B1C1C),
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.45,
  );

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  // ── 입력 검증 ──

  /// 제목은 공백을 제외하고 1~100자로 제한한다.
  static String? validateTitle(String? value) {
    final title = value?.trim() ?? '';

    if (title.isEmpty) {
      return '메모 제목을 입력하세요.';
    }

    if (title.length > 100) {
      return '제목은 100자 이하로 작성해 주세요.';
    }

    return null;
  }

  /// 메모 내용은 공백만 입력할 수 없도록 한다.
  static String? validateContent(String? value) {
    final content = value?.trim() ?? '';

    if (content.isEmpty) {
      return '메모 내용을 입력하세요.';
    }

    if (content.length > 10000) {
      return '메모 내용은 10,000자 이하로 작성해 주세요.';
    }

    return null;
  }

  /// 카테고리 선택 여부를 확인한다.
  static String? validateCategory(String? value) {
    if (value == null || value.isEmpty) {
      return '카테고리를 선택하세요.';
    }

    return null;
  }

  // ── 메모 저장 ──

  Future<void> _submit() async {
    // 중복 저장 방지
    if (_saving) return;

    setState(() {
      _triedSubmit = true;
    });

    // 입력 검증에 실패하면 서버에 전송하지 않는다.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // 키보드 닫기
    FocusScope.of(context).unfocus();

    final now = DateTime.now();

    final draft = Note(
      id: widget.initial?.id ?? '',
      title: _title.text.trim(),
      content: _content.text.trim(),
      category: _category!,
      isFavorite: _isFavorite,

      // 수정 시 기존 작성일을 유지한다.
      createdAt: widget.initial?.createdAt ?? now,

      // 저장할 때마다 수정일을 갱신한다.
      updatedAt: now,
    );

    setState(() {
      _saving = true;
    });

    try {
      // 새로운 메모는 POST, 기존 메모는 PATCH로 저장한다.
      final saved = await context.read<NoteViewModel>().save(
        draft,
        isNew: _isNew,
      );

      if (!mounted) return;

      // 수정 완료 메시지는 상세 화면에서 표시한다.
      if (_isNew) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('메모가 저장되었습니다.')));
      }

      // 저장된 메모를 이전 화면으로 전달한다.
      Navigator.of(context).pop(saved);
    } catch (_) {
      if (!mounted) return;

      // 저장 실패 시 입력한 내용을 유지하여 다시 시도할 수 있도록 한다.
      setState(() {
        _saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF861B1B),
          duration: Duration(seconds: 6),
          content: Text(
            '메모를 저장하지 못했습니다. 서버 연결을 확인해 주세요.',
            style: TextStyle(color: Colors.white, fontSize: 16, height: 1.45),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final showDark = context.watch<SettingsViewModel>().showDarkPattern;

    return Scaffold(
      backgroundColor: paper,

      appBar: AppBar(
        backgroundColor: paper,
        elevation: 0,
        title: Text(
          _isNew ? '메모 작성' : '메모 수정',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),

        actions: [
          // 중요 메모 설정
          IconButton(
            tooltip: _isFavorite ? '중요 메모 해제' : '중요 메모 설정',
            icon: Icon(_isFavorite ? Icons.star : Icons.star_border),
            color: _isFavorite ? Colors.amber.shade800 : Colors.black87,
            onPressed: _saving
                ? null
                : () {
                    setState(() {
                      _isFavorite = !_isFavorite;
                    });
                  },
          ),

          // 상단 저장 버튼
          IconButton(
            tooltip: '저장',
            icon: const Icon(Icons.check),
            onPressed: _saving ? null : _submit,
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Form(
            key: _formKey,

            // 최초 저장 시도 이후부터 실시간 입력 검증을 실행한다.
            autovalidateMode: _triedSubmit
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,

            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
              children: [
                // 제목 입력
                TextFormField(
                  key: const Key('field-title'),
                  controller: _title,
                  enabled: !_saving,
                  autofocus: _isNew,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    errorStyle: _errorStyle,
                    errorMaxLines: 4,
                    hintText: '제목',
                    hintStyle: TextStyle(
                      color: Color(0xFF616161),
                      fontSize: 26,
                      fontWeight: FontWeight.normal,
                    ),
                    border: InputBorder.none,
                  ),
                  validator: validateTitle,
                ),

                const SizedBox(height: 8),

                const Divider(),

                const SizedBox(height: 20),

                // 카테고리 선택
                DropdownButtonFormField<String>(
                  key: const Key('field-category'),
                  initialValue: _category,
                  decoration: InputDecoration(
                    errorStyle: _errorStyle,
                    errorMaxLines: 4,
                    labelText: '카테고리',
                    prefixIcon: const Icon(Icons.label_outline),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  items: [
                    for (final category in noteCategories)
                      DropdownMenuItem(value: category, child: Text(category)),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) {
                          setState(() {
                            _category = value;
                          });
                        },
                  validator: validateCategory,
                ),

                const SizedBox(height: 24),

                // 중요 메모로 설정한 경우 상태 표시
                if (_isFavorite) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      avatar: Icon(
                        Icons.star,
                        color: Color(0xFFF9A825),
                        size: 18,
                      ),
                      label: Text('중요 메모'),
                      backgroundColor: Color(0xFFFFF3C4),
                      side: BorderSide.none,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // 메모 본문 입력
                TextFormField(
                  key: const Key('field-content'),
                  controller: _content,
                  enabled: !_saving,
                  minLines: 8,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  style: const TextStyle(fontSize: 17, height: 1.7),
                  decoration: const InputDecoration(
                    errorStyle: _errorStyle,
                    errorMaxLines: 4,
                    hintText: '메모 작성…',
                    hintStyle: TextStyle(color: Color(0xFF616161)),
                    border: InputBorder.none,
                    alignLabelWithHint: true,
                  ),
                  validator: validateContent,
                ),

                // 실시간 글자 수 표시
                Align(
                  alignment: Alignment.centerRight,
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _content,
                    builder: (context, value, child) {
                      return Text(
                        '${value.text.length} / 10,000자',
                        style: TextStyle(
                          fontSize: 14,
                          color: value.text.length > 10000
                              ? _errorStyle.color
                              : Colors.grey.shade700,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                const Divider(),

                // 설정에서 활성화한 경우에만 다크패턴 비교 예시를 표시한다.
                if (_isNew && showDark) ...[
                  const SizedBox(height: 24),
                  const DarkPatternDemo(),
                ],

                const SizedBox(height: 24),

                // 저장 중에는 버튼을 비활성화하여 중복 요청을 방지한다.
                FilledButton.icon(
                  key: const Key('btn-save'),
                  onPressed: _saving ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: yellow,
                    foregroundColor: Colors.black87,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _saving
                        ? '저장 중…'
                        : _isNew
                        ? '메모 저장'
                        : '수정 완료',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
