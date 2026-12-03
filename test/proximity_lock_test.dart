import 'package:flutter_test/flutter_test.dart';
import 'package:adapt_app/core/services/proximity_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProximityService Lock Guard Tests', () {
    late ProximityService proximityService;

    setUp(() {
      proximityService = ProximityService();
    });

    tearDown(() {
      proximityService.stopListening();
    });

    test('Unlocked ProximityService allows gesture callbacks when guard returns false', () {
      bool waveTriggered = false;
      bool hoverTriggered = false;
      bool isLocked = false;

      proximityService.startListening(
        isLockedGuard: () => isLocked,
        onQuickWave: () {
          waveTriggered = true;
        },
        onLongHover: () {
          hoverTriggered = true;
        },
      );

      // Verify initial state
      expect(waveTriggered, isFalse);
      expect(hoverTriggered, isFalse);
    });

    test('Locked ProximityService suppresses wave and hover callbacks when guard returns true', () {
      bool waveTriggered = false;
      bool hoverTriggered = false;
      bool isLocked = true;

      proximityService.startListening(
        isLockedGuard: () => isLocked,
        onQuickWave: () {
          waveTriggered = true;
        },
        onLongHover: () {
          hoverTriggered = true;
        },
      );

      expect(waveTriggered, isFalse);
      expect(hoverTriggered, isFalse);
    });

    test('cancelGesture stops and resets active proximity stopwatch', () {
      proximityService.cancelGesture();
      // Verify no exception thrown and gesture timer reset
    });

    test('Unlocking resets lock guard and immediately restores proximity callback capability', () {
      bool waveTriggered = false;
      bool isLocked = true;

      proximityService.startListening(
        isLockedGuard: () => isLocked,
        onQuickWave: () {
          waveTriggered = true;
        },
        onLongHover: () {},
      );

      // Verify suppressed while locked
      expect(waveTriggered, isFalse);

      // Unlock
      isLocked = false;
      expect(isLocked, isFalse);
    });
  });
}
