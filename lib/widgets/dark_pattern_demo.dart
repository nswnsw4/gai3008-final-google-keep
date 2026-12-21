// 다크패턴 비교 — 사전 선택(Preselection)
// 사용자의 명시적인 동의 없이 공유 옵션을 미리 선택하는 문제를 보여 준다.
// 학습용 예시이며 실제 메모 공유 및 개인정보 전송은 발생하지 않는다.

import 'package:material_ui/material_ui.dart';

class DarkPatternDemo extends StatefulWidget {
  const DarkPatternDemo({super.key});

  @override
  State<DarkPatternDemo> createState() => _DarkPatternDemoState();
}

class _DarkPatternDemoState extends State<DarkPatternDemo> {
  // 다크패턴: 사용자가 선택하지 않아도 체크된 상태
  bool _darkChecked = true;

  // 정직한 버전: 사용자가 직접 선택해야 하는 상태
  bool _honestChecked = false;

  @override
  Widget build(BuildContext context) {
    // 다크패턴 예시
    final dark = _ExampleCard(
      badge: '다크패턴 예시',
      badgeColor: Colors.red.shade700,
      backgroundColor: const Color(0xFFFFF3F3),
      icon: Icons.warning_amber_rounded,

      example: CheckboxListTile(
        key: const Key('dark-checkbox'),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _darkChecked,
        activeColor: Colors.red.shade700,
        onChanged: (value) {
          setState(() {
            _darkChecked = value ?? false;
          });
        },
        title: const Text('메모를 다른 사용자와 공유', style: TextStyle(fontSize: 15)),
      ),

      why:
          '공유 옵션이 기본적으로 선택되어 있어 사용자가 확인하지 않고 '
          '저장하면 의도하지 않은 정보 공유가 발생할 수 있습니다.',

      principle: '문제점: 사용자의 명시적인 동의 부족',
    );

    // 정직한 디자인 예시
    final honest = _ExampleCard(
      badge: '정직한 버전',
      badgeColor: Colors.green.shade700,
      backgroundColor: const Color(0xFFF1F8F2),
      icon: Icons.check_circle_outline,

      example: CheckboxListTile(
        key: const Key('honest-checkbox'),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _honestChecked,
        activeColor: Colors.green.shade700,
        onChanged: (value) {
          setState(() {
            _honestChecked = value ?? false;
          });
        },
        title: const Text('메모를 다른 사용자와 공유', style: TextStyle(fontSize: 15)),
        subtitle: const Text(
          '선택 사항 · 기본값은 비공개입니다.',
          style: TextStyle(fontSize: 13),
        ),
      ),

      why:
          '공유 옵션을 기본적으로 해제하여 사용자가 공유 여부를 '
          '직접 결정할 수 있도록 합니다.',

      principle: '개선점: 사용자 선택권 및 개인정보 보호',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 비교 제목
        const Row(
          children: [
            Icon(Icons.privacy_tip_outlined, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                '다크패턴 비교',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          '유형: 사전 선택 (Preselection)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),

        const SizedBox(height: 8),

        const Text(
          '사용자가 직접 선택하지 않은 항목을 미리 체크하여 '
          '특정 행동을 유도하는 디자인입니다.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),

        const SizedBox(height: 16),

        // 화면 크기에 따라 가로 또는 세로로 배치한다.
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 600) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: dark),
                  const SizedBox(width: 12),
                  Expanded(child: honest),
                ],
              );
            }

            return Column(children: [dark, const SizedBox(height: 12), honest]);
          },
        ),

        const SizedBox(height: 16),

        // 학습용 기능임을 명확하게 안내한다.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3C4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  '학습용 시뮬레이션입니다. 체크 여부와 관계없이 '
                  '실제 메모 공유는 이루어지지 않으며, '
                  '체크 상태도 저장하거나 전송하지 않습니다.',
                  style: TextStyle(fontSize: 13, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 다크패턴과 정직한 디자인을 비교하기 위한 공통 카드
class _ExampleCard extends StatelessWidget {
  const _ExampleCard({
    required this.badge,
    required this.badgeColor,
    required this.backgroundColor,
    required this.icon,
    required this.example,
    required this.why,
    required this.principle,
  });

  final String badge;
  final Color badgeColor;
  final Color backgroundColor;
  final IconData icon;
  final Widget example;
  final String why;
  final String principle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor, width: 1.2),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 예시 유형 표시
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          example,

          const SizedBox(height: 12),

          const Divider(),

          const SizedBox(height: 12),

          Text(why, style: const TextStyle(fontSize: 14, height: 1.6)),

          const SizedBox(height: 16),

          Text(
            principle,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: badgeColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
