// 4상태 중 로딩 · 오류 · 빈 화면 조각 (중간고사 예제와 같은 이름)
import 'package:material_ui/material_ui.dart';

/// 로딩 상태 (닐슨 #1 시스템 상태의 가시성)
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label = '불러오는 중…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(label),
        ],
      ),
    );
  }
}

/// 오류 상태: 무엇이 잘못됐는지 + 다시 시도 (닐슨 #9)
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.message = '', required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Color(0xFF9B1C1C),
              ),
              const SizedBox(height: 16),
              const Text(
                '정보를 불러오지 못했습니다.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9B1C1C),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message.trim().isEmpty ? '연결 상태를 확인한 뒤 다시 시도해 주세요.' : message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('다시 시도', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 빈 상태: 비었다는 사실 + 다음 행동 안내
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.message = '저장된 메모가 없습니다.'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            const Text('아래 버튼을 눌러 메모를 작성하세요.'),
          ],
        ),
      ),
    );
  }
}
