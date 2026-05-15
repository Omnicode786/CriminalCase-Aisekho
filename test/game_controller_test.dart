import "package:casefile_neon_district/src/case_data.dart";
import "package:casefile_neon_district/src/game_controller.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("Victor contradiction is detected from access log pressure", () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final controller = GameController(prefs)..load();

    await controller.collectEvidence("broken_wine_glass");
    await controller.collectEvidence("blood_mark");
    await controller.collectEvidence("metal_sculpture_base");
    await controller.collectEvidence("access_card_log");
    await controller.selectSuspect("victor");

    final result = await controller.askSuspect(
      "Why did your access card open the hall at 10:12?",
      evidenceId: "access_card_log",
    );

    expect(result.contradictionId, "victor_alibi");
    expect(controller.foundContradictions, contains("victor_alibi"));
    expect(controller.pressure["victor"], greaterThan(20));
  });

  test("final argument battle solves only with correct proof chain", () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final controller = GameController(prefs)..load();

    for (final id in <String>[
      "broken_wine_glass",
      "blood_mark",
      "metal_sculpture_base",
      "torn_contract",
      "hidden_usb_drive",
      "cctv_shadow",
      "access_card_log",
      "gallery_blackout_report",
    ]) {
      await controller.collectEvidence(id);
    }
    await controller.selectSuspect("victor");
    await controller.askSuspect(
      "Your alibi conflicts with the access card log.",
      evidenceId: "access_card_log",
    );

    expect(controller.finaleUnlocked, isTrue);
    await controller.startAccusation("victor");
    expect(finalRounds[controller.finalRoundIndex].title, startsWith("Round 1"));

    var result = await controller.answerFinalRound("hidden_usb_drive");
    expect(result.success, isTrue);
    result = await controller.answerFinalRound("access_card_log");
    expect(result.success, isTrue);
    result = await controller.answerFinalRound("metal_sculpture_base");
    expect(result.success, isTrue);

    expect(controller.caseSolved, isTrue);
    expect(controller.screen, GameScreen.result);
  });
}
