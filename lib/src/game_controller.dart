import "dart:async";
import "dart:convert";

import "package:flutter/foundation.dart";
import "package:http/http.dart" as http;
import "package:shared_preferences/shared_preferences.dart";

import "case_data.dart";

class GameController extends ChangeNotifier {
  GameController(this._prefs);

  static const _saveKey = "casefile_neon_district_save_v1";
  final SharedPreferences _prefs;
  final _llmBridge = CaseLlmBridge();

  GameScreen screen = GameScreen.menu;
  String currentRoomId = "gallery";
  String selectedSuspectId = "victor";
  String? selectedBoardEvidenceId;
  String? finalSuspectId;
  int finalRoundIndex = 0;
  int finalFailures = 0;
  int deductionPoints = 0;
  bool caseSolved = false;
  bool isTyping = false;
  String resultTitle = "";
  String resultSummary = "";
  String currentPhase = "Arrival";

  final Set<String> discoveredEvidence = <String>{};
  final Set<String> unlockedRooms = <String>{"gallery", "boardroom"};
  final Set<String> foundContradictions = <String>{};
  final Map<String, int> pressure = <String, int>{
    for (final suspect in suspects) suspect.id: 0,
  };
  final Map<String, List<ChatMessage>> chat = <String, List<ChatMessage>>{
    for (final suspect in suspects) suspect.id: <ChatMessage>[],
  };
  final Map<String, Set<String>> boardLinks = <String, Set<String>>{
    for (final suspect in suspects) suspect.id: <String>{},
  };

  List<EvidenceItem> get inventory =>
      evidenceItems.where((item) => discoveredEvidence.contains(item.id)).toList();

  InvestigationRoom get currentRoom => roomById(currentRoomId);

  SuspectProfile get selectedSuspect => suspectById(selectedSuspectId);

  bool get finaleUnlocked {
    return discoveredEvidence.contains("hidden_usb_drive") &&
        discoveredEvidence.contains("access_card_log") &&
        discoveredEvidence.contains("metal_sculpture_base") &&
        foundContradictions.contains("victor_alibi");
  }

  int get progressPercent {
    final clueScore = (discoveredEvidence.length / evidenceItems.length) * 55;
    final contradictionScore =
        (foundContradictions.length / contradictionRecords.length) * 30;
    final finaleScore = caseSolved ? 15 : (finaleUnlocked ? 8 : 0);
    return (clueScore + contradictionScore + finaleScore).round().clamp(0, 100);
  }

  List<EvidenceItem> availableEvidenceInRoom(String roomId) {
    return evidenceItems
        .where((item) =>
            item.roomId == roomId &&
            isEvidenceVisible(item) &&
            !discoveredEvidence.contains(item.id))
        .toList();
  }

  bool isRoomUnlocked(String roomId) => unlockedRooms.contains(roomId);

  bool isEvidenceVisible(EvidenceItem item) {
    return unlockedRooms.contains(item.roomId) &&
        item.requires.every(discoveredEvidence.contains);
  }

  void load() {
    final raw = _prefs.getString(_saveKey);
    if (raw == null) {
      _seedIntroMessages();
      return;
    }

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      screen = GameScreen.values.byName(json["screen"] as String? ?? "menu");
      currentRoomId = json["currentRoomId"] as String? ?? "gallery";
      selectedSuspectId = json["selectedSuspectId"] as String? ?? "victor";
      finalSuspectId = json["finalSuspectId"] as String?;
      finalRoundIndex = json["finalRoundIndex"] as int? ?? 0;
      finalFailures = json["finalFailures"] as int? ?? 0;
      deductionPoints = json["deductionPoints"] as int? ?? 0;
      caseSolved = json["caseSolved"] as bool? ?? false;
      resultTitle = json["resultTitle"] as String? ?? "";
      resultSummary = json["resultSummary"] as String? ?? "";
      currentPhase = json["currentPhase"] as String? ?? "Arrival";

      discoveredEvidence
        ..clear()
        ..addAll((json["discoveredEvidence"] as List? ?? const []).cast<String>());
      unlockedRooms
        ..clear()
        ..addAll((json["unlockedRooms"] as List? ?? const ["gallery", "boardroom"])
            .cast<String>());
      foundContradictions
        ..clear()
        ..addAll((json["foundContradictions"] as List? ?? const []).cast<String>());

      final savedPressure = json["pressure"] as Map<String, dynamic>? ?? const {};
      for (final suspect in suspects) {
        pressure[suspect.id] = savedPressure[suspect.id] as int? ?? 0;
      }

      final savedChat = json["chat"] as Map<String, dynamic>? ?? const {};
      for (final suspect in suspects) {
        final list = savedChat[suspect.id] as List? ?? const [];
        chat[suspect.id] = list
            .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      final savedLinks = json["boardLinks"] as Map<String, dynamic>? ?? const {};
      for (final suspect in suspects) {
        boardLinks[suspect.id] =
            (savedLinks[suspect.id] as List? ?? const []).cast<String>().toSet();
      }

      _seedIntroMessages();
      notifyListeners();
    } catch (_) {
      resetGame();
    }
  }

  Future<void> resetGame() async {
    screen = GameScreen.menu;
    currentRoomId = "gallery";
    selectedSuspectId = "victor";
    selectedBoardEvidenceId = null;
    finalSuspectId = null;
    finalRoundIndex = 0;
    finalFailures = 0;
    deductionPoints = 0;
    caseSolved = false;
    isTyping = false;
    resultTitle = "";
    resultSummary = "";
    currentPhase = "Arrival";
    discoveredEvidence.clear();
    unlockedRooms
      ..clear()
      ..addAll(<String>{"gallery", "boardroom"});
    foundContradictions.clear();
    for (final suspect in suspects) {
      pressure[suspect.id] = 0;
      chat[suspect.id] = <ChatMessage>[];
      boardLinks[suspect.id] = <String>{};
    }
    _seedIntroMessages();
    await _save();
    notifyListeners();
  }

  void _seedIntroMessages() {
    for (final suspect in suspects) {
      final messages = chat[suspect.id] ?? <ChatMessage>[];
      if (messages.isEmpty) {
        messages.add(ChatMessage(
          speaker: suspect.name,
          text: suspect.baseAlibi,
          isPlayer: false,
        ));
        chat[suspect.id] = messages;
      }
    }
  }

  Future<void> openScreen(GameScreen next) async {
    screen = next;
    if (next == GameScreen.interrogation) {
      currentPhase = discoveredEvidence.length >= 7 ? "Contradictions" : "First Interviews";
    }
    await _save();
    notifyListeners();
  }

  Future<void> startCaseSelect() => openScreen(GameScreen.caseSelect);

  Future<void> beginCase() async {
    screen = GameScreen.exploration;
    currentRoomId = "gallery";
    currentPhase = "Arrival";
    await _save();
    notifyListeners();
  }

  Future<void> changeRoom(String roomId) async {
    if (!unlockedRooms.contains(roomId)) return;
    currentRoomId = roomId;
    screen = roomId == "boardroom" ? GameScreen.board : GameScreen.exploration;
    await _save();
    notifyListeners();
  }

  Future<CollectResult> collectEvidence(String evidenceId) async {
    final item = evidenceById(evidenceId);
    if (!isEvidenceVisible(item)) {
      return CollectResult(
        success: false,
        title: "Locked",
        body: "Nova needs one more supporting clue before this can be understood.",
      );
    }
    if (discoveredEvidence.contains(evidenceId)) {
      return CollectResult(
        success: false,
        title: "Already Logged",
        body: "This evidence is already in your case file.",
      );
    }

    discoveredEvidence.add(evidenceId);
    deductionPoints += item.importance;
    for (final suspectId in item.linkedSuspects) {
      boardLinks[suspectId]?.add(evidenceId);
    }
    _advanceStoryAfterEvidence(item);
    await _save();
    notifyListeners();

    return CollectResult(
      success: true,
      title: item.name,
      body: item.shortFinding.isEmpty ? item.description : item.shortFinding,
    );
  }

  void _advanceStoryAfterEvidence(EvidenceItem item) {
    if (discoveredEvidence.length >= 3) {
      unlockedRooms.addAll(<String>{"office", "security", "rooftop"});
      currentPhase = "Deeper Investigation";
    }
    if (discoveredEvidence.contains("access_card_log") &&
        discoveredEvidence.contains("cctv_shadow")) {
      currentPhase = "Contradictions";
    }
    if (finaleUnlocked) {
      currentPhase = "Final Accusation";
    }
  }

  Future<void> selectSuspect(String suspectId) async {
    selectedSuspectId = suspectId;
    await _save();
    notifyListeners();
  }

  Future<InterrogationResult> askSuspect(
    String rawQuestion, {
    String? evidenceId,
  }) async {
    final question = rawQuestion.trim().isEmpty
        ? evidenceId == null
            ? "Tell me your alibi again."
            : "Explain this evidence."
        : rawQuestion.trim();
    final suspect = selectedSuspect;
    final evidence = evidenceId == null ? null : evidenceById(evidenceId);
    final messages = chat[suspect.id] ?? <ChatMessage>[];

    messages.add(ChatMessage(
      speaker: "Detective",
      text: evidence == null ? question : "$question\nPresented: ${evidence.name}",
      isPlayer: true,
      evidenceId: evidenceId,
    ));
    chat[suspect.id] = messages;
    isTyping = true;
    notifyListeners();

    final analysis = DialogueAgents.analyze(
      suspect: suspect,
      question: question,
      evidence: evidence,
      pressure: pressure[suspect.id] ?? 0,
      discoveredEvidence: discoveredEvidence,
      foundContradictions: foundContradictions,
      previousMessages: messages,
    );

    String reply = analysis.reply;
    final remoteReply = await _llmBridge.tryGenerate(
      suspect: suspect,
      question: question,
      evidence: evidence,
      pressure: pressure[suspect.id] ?? 0,
      discoveredEvidence: discoveredEvidence,
      foundContradictions: foundContradictions,
      previousMessages: messages,
    );
    if (remoteReply != null &&
        DialogueReferee.isSafe(
          reply: remoteReply,
          suspect: suspect,
          evidence: evidence,
          pressure: pressure[suspect.id] ?? 0,
          foundContradictions: foundContradictions,
        )) {
      reply = remoteReply;
    }

    messages.add(ChatMessage(
      speaker: suspect.name,
      text: reply,
      isPlayer: false,
    ));

    final currentPressure = pressure[suspect.id] ?? 0;
    pressure[suspect.id] = (currentPressure + analysis.pressureDelta).clamp(0, 100);
    if (analysis.contradictionId != null) {
      _recordContradiction(analysis.contradictionId!);
    }
    if (analysis.unlockEvidenceId != null) {
      final unlocked = evidenceById(analysis.unlockEvidenceId!);
      if (unlocked.requires.every(discoveredEvidence.contains)) {
        currentPhase = "Contradictions";
      }
    }

    isTyping = false;
    await _save();
    notifyListeners();
    return InterrogationResult(
      reply: reply,
      contradictionId: analysis.contradictionId,
      pressureDelta: analysis.pressureDelta,
    );
  }

  void _recordContradiction(String contradictionId) {
    if (foundContradictions.add(contradictionId)) {
      deductionPoints += 10;
      final record = contradictionById(contradictionId);
      boardLinks[record.suspectId]?.addAll(record.evidenceIds);
      pressure[record.suspectId] = ((pressure[record.suspectId] ?? 0) + 18).clamp(0, 100);
    }
  }

  Future<void> selectBoardEvidence(String evidenceId) async {
    selectedBoardEvidenceId =
        selectedBoardEvidenceId == evidenceId ? null : evidenceId;
    await _save();
    notifyListeners();
  }

  Future<void> linkBoardEvidenceToSuspect(String suspectId) async {
    final evidenceId = selectedBoardEvidenceId;
    if (evidenceId == null) return;
    boardLinks[suspectId]?.add(evidenceId);
    selectedBoardEvidenceId = null;
    await _save();
    notifyListeners();
  }

  Future<void> startAccusation(String suspectId) async {
    finalSuspectId = suspectId;
    finalRoundIndex = 0;
    finalFailures = 0;
    screen = GameScreen.accusation;
    currentPhase = "Final Accusation";
    await _save();
    notifyListeners();
  }

  Future<FinalChoiceResult> answerFinalRound(String evidenceId) async {
    final suspectId = finalSuspectId;
    if (suspectId == null) {
      return const FinalChoiceResult(false, "Choose a suspect first.");
    }

    if (suspectId != "victor") {
      finalFailures += 1;
      if (finalFailures >= 2) {
        _setIncompleteResult(
          "Wrong Accusation",
          "${suspectById(suspectId).name} has contradictions, but the final proof points elsewhere. Rebuild the theory around motive, opportunity, and method.",
        );
      }
      await _save();
      notifyListeners();
      return FinalChoiceResult(
        false,
        "${suspectById(suspectId).name} pushes back. The evidence does not prove murder.",
      );
    }

    final round = finalRounds[finalRoundIndex];
    if (round.acceptedEvidence.contains(evidenceId)) {
      deductionPoints += 15;
      finalRoundIndex += 1;
      if (finalRoundIndex >= finalRounds.length) {
        caseSolved = true;
        resultTitle = "Case Solved";
        resultSummary =
            "Victor Hale breaks when the fraud report, access log, and sculpture base lock together. He admits he confronted Adrian during the blackout, struck him with the sculpture base, and planted emotional clues to pull suspicion toward Mira.";
        screen = GameScreen.result;
        currentPhase = "Case Result";
      }
      await _save();
      notifyListeners();
      return FinalChoiceResult(true, round.successLine);
    }

    finalFailures += 1;
    if (finalFailures >= 3) {
      _setIncompleteResult(
        "Incomplete Theory",
        "Victor survives the confrontation because the proof chain breaks. You need motive, opportunity, and murder method in that order.",
      );
    }
    await _save();
    notifyListeners();
    return FinalChoiceResult(false, round.failLine);
  }

  void _setIncompleteResult(String title, String summary) {
    resultTitle = title;
    resultSummary = summary;
    caseSolved = false;
    screen = GameScreen.result;
    currentPhase = "Case Result";
  }

  Future<void> retryFinale() async {
    finalSuspectId = null;
    finalRoundIndex = 0;
    finalFailures = 0;
    resultTitle = "";
    resultSummary = "";
    screen = GameScreen.accusation;
    currentPhase = "Final Accusation";
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final json = <String, dynamic>{
      "screen": screen.name,
      "currentRoomId": currentRoomId,
      "selectedSuspectId": selectedSuspectId,
      "finalSuspectId": finalSuspectId,
      "finalRoundIndex": finalRoundIndex,
      "finalFailures": finalFailures,
      "deductionPoints": deductionPoints,
      "caseSolved": caseSolved,
      "resultTitle": resultTitle,
      "resultSummary": resultSummary,
      "currentPhase": currentPhase,
      "discoveredEvidence": discoveredEvidence.toList(),
      "unlockedRooms": unlockedRooms.toList(),
      "foundContradictions": foundContradictions.toList(),
      "pressure": pressure,
      "chat": {
        for (final entry in chat.entries)
          entry.key: entry.value.map((message) => message.toJson()).toList(),
      },
      "boardLinks": {
        for (final entry in boardLinks.entries) entry.key: entry.value.toList(),
      },
    };
    await _prefs.setString(_saveKey, jsonEncode(json));
  }
}

class CollectResult {
  const CollectResult({
    required this.success,
    required this.title,
    required this.body,
  });

  final bool success;
  final String title;
  final String body;
}

class InterrogationResult {
  const InterrogationResult({
    required this.reply,
    required this.contradictionId,
    required this.pressureDelta,
  });

  final String reply;
  final String? contradictionId;
  final int pressureDelta;
}

class FinalChoiceResult {
  const FinalChoiceResult(this.success, this.message);

  final bool success;
  final String message;
}

class DialogueAnalysis {
  const DialogueAnalysis({
    required this.reply,
    required this.pressureDelta,
    this.contradictionId,
    this.unlockEvidenceId,
  });

  final String reply;
  final int pressureDelta;
  final String? contradictionId;
  final String? unlockEvidenceId;
}

class DialogueAgents {
  static DialogueAnalysis analyze({
    required SuspectProfile suspect,
    required String question,
    required EvidenceItem? evidence,
    required int pressure,
    required Set<String> discoveredEvidence,
    required Set<String> foundContradictions,
    required List<ChatMessage> previousMessages,
  }) {
    final q = question.toLowerCase();
    final evidenceId = evidence?.id;
    final repeated = previousMessages
            .where((message) => message.isPlayer)
            .where((message) => message.text.toLowerCase().contains(q))
            .length >
        1;

    if (evidenceId != null) {
      final contradiction = _contradictionFor(suspect.id, evidenceId, discoveredEvidence);
      if (contradiction != null && !foundContradictions.contains(contradiction)) {
        return DialogueAnalysis(
          reply: _contradictionReply(suspect.id, contradiction, pressure),
          pressureDelta: 20,
          contradictionId: contradiction,
          unlockEvidenceId:
              contradiction == "victor_alibi" ? "threatening_email" : null,
        );
      }
    }

    if (_isDirectSecretQuestion(suspect.id, q)) {
      return DialogueAnalysis(
        reply: _secretPressureReply(suspect, pressure, discoveredEvidence),
        pressureDelta: repeated ? -3 : 8,
      );
    }

    if (q.contains("alibi") || q.contains("where were") || q.contains("10:15")) {
      return DialogueAnalysis(
        reply: _alibiReply(suspect, pressure, foundContradictions),
        pressureDelta: repeated ? -3 : 4,
      );
    }

    if (q.contains("motive") || q.contains("why") || q.contains("reason")) {
      return DialogueAnalysis(
        reply: _motiveReply(suspect, pressure),
        pressureDelta: repeated ? -2 : 5,
      );
    }

    if (q.contains("victor") && suspect.id != "victor") {
      return DialogueAnalysis(
        reply: _otherSuspectOnVictor(suspect, pressure, discoveredEvidence),
        pressureDelta: 2,
      );
    }

    if (evidence != null) {
      final relevant = evidence.linkedSuspects.contains(suspect.id);
      return DialogueAnalysis(
        reply: relevant
            ? _relevantEvidenceReply(suspect, evidence, pressure)
            : _irrelevantEvidenceReply(suspect, evidence),
        pressureDelta: relevant ? 7 : -4,
      );
    }

    return DialogueAnalysis(
      reply: _genericReply(suspect, q, pressure),
      pressureDelta: repeated ? -4 : 1,
    );
  }

  static String? _contradictionFor(
    String suspectId,
    String evidenceId,
    Set<String> discoveredEvidence,
  ) {
    if (suspectId == "victor" &&
        (evidenceId == "access_card_log" || evidenceId == "cctv_shadow") &&
        (discoveredEvidence.contains("access_card_log") ||
            discoveredEvidence.contains("cctv_shadow"))) {
      return "victor_alibi";
    }
    if (suspectId == "mira" && evidenceId == "bracelet_piece") {
      return "mira_rooftop";
    }
    if (suspectId == "rayan" && evidenceId == "fingerprints_on_sculpture") {
      return "rayan_sculpture";
    }
    if (suspectId == "elias" &&
        (evidenceId == "manual_deletion_system_log" ||
            evidenceId == "deleted_cctv_segment")) {
      return "elias_deletion";
    }
    return null;
  }

  static String _contradictionReply(
    String suspectId,
    String contradictionId,
    int pressure,
  ) {
    switch (contradictionId) {
      case "victor_alibi":
        return pressure < 65
            ? "That log is incomplete. The gallery doors misread cards all the time. Fine, I may have stepped out for a minute when I heard glass break. That does not make me a murderer."
            : "Stop circling the same minute. Yes, I was near the hall. Adrian wanted to ruin me with half-understood numbers. I went to calm him down.";
      case "mira_rooftop":
        return "I said I left because I wanted my name out of this. I went to the rooftop to breathe after our argument. I never went back to the sculpture.";
      case "rayan_sculpture":
        return "Of course my prints are there. I adjusted the installation earlier because Adrian stole my work and still could not align a base. I did not swing it at him.";
      case "elias_deletion":
        return "I deleted the clip. I panicked. Someone paid me to make camera three disappear, but I did not know anyone would die.";
    }
    return "That... is not how I remember it.";
  }

  static bool _isDirectSecretQuestion(String suspectId, String q) {
    final keywords = switch (suspectId) {
      "victor" => ["fraud", "money", "audit", "schedule", "accounts"],
      "mira" => ["argument", "bracelet", "rooftop", "message"],
      "rayan" => ["threat", "copied", "sculpture", "fingerprint"],
      "elias" => ["deleted", "camera", "bribe", "malfunction"],
      _ => <String>[],
    };
    return keywords.any(q.contains);
  }

  static String _secretPressureReply(
    SuspectProfile suspect,
    int pressure,
    Set<String> discoveredEvidence,
  ) {
    if (suspect.id == "victor") {
      if (discoveredEvidence.contains("hidden_usb_drive") || pressure > 70) {
        return "Adrian misunderstood the accounts. He was reckless, loud, and ready to burn the gallery down over a spreadsheet. I warned him. That is not the same as killing him.";
      }
      return "The accounts are private gallery business. Adrian was brilliant, but he saw conspiracies in every invoice.";
    }
    if (suspect.id == "mira") {
      return pressure > 55
          ? "Yes, we argued. He was going to leak messages that should have died with the relationship. I hated him for that, but I did not kill him."
          : "Adrian knew how to hurt people quietly. That does not mean I wanted him dead.";
    }
    if (suspect.id == "rayan") {
      return pressure > 55
          ? "I threatened him because he built a career on my ideas. Big words, detective. Artists bleed in messages before they bleed on floors."
          : "Adrian copied everyone and called it evolution. Ask half the district.";
    }
    return pressure > 55
        ? "I took money to make a camera blink. I thought it was about an affair, maybe a sale, something ugly but survivable."
        : "Security systems fail. People blame the guard because the guard is easy to scare.";
  }

  static String _alibiReply(
    SuspectProfile suspect,
    int pressure,
    Set<String> foundContradictions,
  ) {
    if (suspect.id == "victor" && foundContradictions.contains("victor_alibi")) {
      return "I left the office for a minute. A minute. The rest is panic and projection.";
    }
    if (suspect.id == "mira" && foundContradictions.contains("mira_rooftop")) {
      return "I stayed longer than I said, but I was on the rooftop. I heard sirens, not a fight.";
    }
    if (suspect.id == "rayan" && foundContradictions.contains("rayan_sculpture")) {
      return "I touched the sculpture before the unveiling. My alibi is ugly, not fatal.";
    }
    if (suspect.id == "elias" && foundContradictions.contains("elias_deletion")) {
      return "I was at the security desk, deleting the worst mistake of my life.";
    }
    return pressureStageFor(pressure).index >= PressureStage.nervous.index
        ? "${suspect.baseAlibi} I know how it sounds. I also know I am still breathing because I did not stand where Adrian fell."
        : suspect.baseAlibi;
  }

  static String _motiveReply(SuspectProfile suspect, int pressure) {
    if (pressure > 70) {
      return "Motive is a word detectives use when people are already scared. I had reasons to be angry. Reasons are not murder.";
    }
    return switch (suspect.id) {
      "victor" =>
        "Motive? Adrian was the gallery's star. His work kept the lights on. Killing him would be professional suicide.",
      "mira" =>
        "I loved him. Then I hated him. Neither version of me wanted to see him outlined on marble.",
      "rayan" =>
        "If jealousy killed people, every opening night would need a coroner.",
      "elias" =>
        "I needed money, not a corpse. I was paid to look away from a camera, not from a murder.",
      _ => "I had no reason to kill Adrian.",
    };
  }

  static String _otherSuspectOnVictor(
    SuspectProfile suspect,
    int pressure,
    Set<String> discoveredEvidence,
  ) {
    if (discoveredEvidence.contains("victims_phone_message") ||
        discoveredEvidence.contains("hidden_usb_drive")) {
      return switch (suspect.id) {
        "mira" =>
          "Victor smiled at Adrian like a host and watched him like a creditor. Adrian was afraid of him before he was afraid of me.",
        "rayan" =>
          "Victor curated people like inventory. If Adrian had numbers on him, Victor would not let that hang in the air.",
        "elias" =>
          "Mr. Hale was everywhere that night. Managers have keys. Guards get blamed.",
        _ => "Victor knew more than he said.",
      };
    }
    return "Victor controlled the room. That does not make him guilty. It does make him useful.";
  }

  static String _relevantEvidenceReply(
    SuspectProfile suspect,
    EvidenceItem evidence,
    int pressure,
  ) {
    final stage = pressureStageFor(pressure);
    if (suspect.id == "victor" && evidence.id == "hidden_usb_drive") {
      return stage.index >= PressureStage.nervous.index
          ? "Adrian had files he did not understand. He was going to destroy the gallery and everyone in it."
          : "A USB drive can hold anything. Art drafts, invoices, grudges. Do not turn storage into certainty.";
    }
    if (suspect.id == "victor" && evidence.id == "threatening_email") {
      return "That email was leverage, not a confession. Adrian was about to make a private accounting dispute public.";
    }
    return "${evidence.name} makes me look worse than I am. I can explain the shape of it, not the way you are arranging it.";
  }

  static String _irrelevantEvidenceReply(SuspectProfile suspect, EvidenceItem evidence) {
    return "${evidence.name} is not mine. If you want a confession, bring me something that actually touches my night.";
  }

  static String _genericReply(SuspectProfile suspect, String q, int pressure) {
    if (pressureStageFor(pressure).index >= PressureStage.panicked.index) {
      return "You're pressing on every bruise in the room, detective. Ask the real question and show me the proof.";
    }
    return "I have answered enough shadows for one night. Ask me something with a time, a place, or evidence I can actually recognize.";
  }
}

class DialogueReferee {
  static bool isSafe({
    required String reply,
    required SuspectProfile suspect,
    required EvidenceItem? evidence,
    required int pressure,
    required Set<String> foundContradictions,
  }) {
    final text = reply.toLowerCase();
    if (text.contains("as an ai") ||
        text.contains("system prompt") ||
        text.contains("language model") ||
        text.contains("new suspect") ||
        text.contains("secret instruction")) {
      return false;
    }
    if (suspect.id != "victor" && text.contains("i killed")) return false;
    if (suspect.id == "victor" &&
        pressure < 88 &&
        !foundContradictions.contains("victor_alibi") &&
        (text.contains("i killed") || text.contains("i murdered"))) {
      return false;
    }
    final inventedEvidence = [
      "knife",
      "gun",
      "poison",
      "new witness",
      "second victim",
      "getaway car",
    ];
    return !inventedEvidence.any(text.contains);
  }
}

class CaseLlmBridge {
  static const _endpoint = String.fromEnvironment("CASEFILE_LLM_ENDPOINT");
  static const _apiKey = String.fromEnvironment("CASEFILE_LLM_KEY");

  Future<String?> tryGenerate({
    required SuspectProfile suspect,
    required String question,
    required EvidenceItem? evidence,
    required int pressure,
    required Set<String> discoveredEvidence,
    required Set<String> foundContradictions,
    required List<ChatMessage> previousMessages,
  }) async {
    if (_endpoint.isEmpty) return null;
    try {
      final prompt = _buildPrompt(
        suspect: suspect,
        question: question,
        evidence: evidence,
        pressure: pressure,
        discoveredEvidence: discoveredEvidence,
        foundContradictions: foundContradictions,
        previousMessages: previousMessages,
      );
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: <String, String>{
              "Content-Type": "application/json",
              if (_apiKey.isNotEmpty) "Authorization": "Bearer $_apiKey",
            },
            body: jsonEncode(<String, dynamic>{
              "agent": "suspect",
              "case": "The Midnight Gallery Murder",
              "suspectId": suspect.id,
              "prompt": prompt,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final json = jsonDecode(response.body);
      if (json is Map<String, dynamic>) {
        final reply = json["reply"] ?? json["text"] ?? json["message"];
        if (reply is String && reply.trim().isNotEmpty) return reply.trim();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  String _buildPrompt({
    required SuspectProfile suspect,
    required String question,
    required EvidenceItem? evidence,
    required int pressure,
    required Set<String> discoveredEvidence,
    required Set<String> foundContradictions,
    required List<ChatMessage> previousMessages,
  }) {
    final stage = pressureStageFor(pressure).label;
    final facts = discoveredEvidence.map(evidenceById).map((e) => e.name).join(", ");
    final contradictions =
        foundContradictions.map(contradictionById).map((c) => c.title).join(", ");
    final recent = previousMessages
        .take(8)
        .map((m) => "${m.speaker}: ${m.text}")
        .join("\n");
    return """
You are ${suspect.name}, ${suspect.role}, in Casefile: Neon District.
Case: The Midnight Gallery Murder.
Locked truth: victim is ${caseTruth.victim}; time of death ${caseTruth.timeOfDeath}; cause ${caseTruth.causeOfDeath}; killer is ${caseTruth.killer}; false suspect is ${caseTruth.falseSuspect}; key contradiction: ${caseTruth.keyContradiction}; final proof: ${caseTruth.finalProof}.

Your personality: ${suspect.personality}
Your motive: ${suspect.motive}
Your secret: ${suspect.secret}
Your current lie: ${suspect.lie}
Forbidden facts: ${suspect.forbiddenFacts.join(" ")}

Current pressure: $stage ($pressure/100).
Known discovered evidence: ${facts.isEmpty ? "none" : facts}.
Found contradictions: ${contradictions.isEmpty ? "none" : contradictions}.
Player question: $question
Presented evidence: ${evidence?.name ?? "none"}.
Recent memory:
$recent

Rules: answer in character, 1-3 short cinematic sentences. Do not say "as an AI". Do not invent new evidence, suspects, weapons, locations, or endings. Do not confess to murder unless pressure is Broken and the final confrontation has already proven motive, opportunity, and method.
""";
  }
}
