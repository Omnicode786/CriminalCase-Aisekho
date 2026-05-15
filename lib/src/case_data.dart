enum GameScreen {
  menu,
  caseSelect,
  exploration,
  inventory,
  interrogation,
  board,
  accusation,
  result,
}

enum EvidenceType {
  physical("Physical"),
  digital("Digital"),
  testimony("Testimony"),
  contradiction("Contradiction"),
  timeline("Timeline");

  const EvidenceType(this.label);
  final String label;
}

enum PressureStage {
  calm("Calm"),
  defensive("Defensive"),
  nervous("Nervous"),
  panicked("Panicked"),
  broken("Broken");

  const PressureStage(this.label);
  final String label;
}

class CaseTruth {
  const CaseTruth({
    required this.victim,
    required this.timeOfDeath,
    required this.causeOfDeath,
    required this.killer,
    required this.motive,
    required this.killerMistake,
    required this.falseSuspect,
    required this.keyContradiction,
    required this.finalProof,
  });

  final String victim;
  final String timeOfDeath;
  final String causeOfDeath;
  final String killer;
  final String motive;
  final String killerMistake;
  final String falseSuspect;
  final String keyContradiction;
  final String finalProof;
}

class EvidenceItem {
  const EvidenceItem({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.importance,
    required this.assetPath,
    required this.roomId,
    required this.x,
    required this.y,
    this.requires = const [],
    this.linkedSuspects = const [],
    this.shortFinding = "",
  });

  final String id;
  final String name;
  final EvidenceType type;
  final String description;
  final int importance;
  final String assetPath;
  final String roomId;
  final double x;
  final double y;
  final List<String> requires;
  final List<String> linkedSuspects;
  final String shortFinding;
}

class InvestigationRoom {
  const InvestigationRoom({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.subtitle,
    required this.novaHint,
  });

  final String id;
  final String name;
  final String assetPath;
  final String subtitle;
  final String novaHint;
}

class RoomExit {
  const RoomExit({
    required this.fromRoomId,
    required this.toRoomId,
    required this.label,
    required this.x,
    required this.y,
    required this.requiresUnlockedRoom,
  });

  final String fromRoomId;
  final String toRoomId;
  final String label;
  final double x;
  final double y;
  final bool requiresUnlockedRoom;
}

class SuspectProfile {
  const SuspectProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.personality,
    required this.motive,
    required this.secret,
    required this.lie,
    required this.baseAlibi,
    required this.portraitPrefix,
    required this.accentHex,
    required this.forbiddenFacts,
  });

  final String id;
  final String name;
  final String role;
  final String personality;
  final String motive;
  final String secret;
  final String lie;
  final String baseAlibi;
  final String portraitPrefix;
  final String accentHex;
  final List<String> forbiddenFacts;
}

class ChatMessage {
  const ChatMessage({
    required this.speaker,
    required this.text,
    required this.isPlayer,
    this.evidenceId,
  });

  final String speaker;
  final String text;
  final bool isPlayer;
  final String? evidenceId;

  Map<String, dynamic> toJson() => {
        "speaker": speaker,
        "text": text,
        "isPlayer": isPlayer,
        "evidenceId": evidenceId,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        speaker: json["speaker"] as String,
        text: json["text"] as String,
        isPlayer: json["isPlayer"] as bool,
        evidenceId: json["evidenceId"] as String?,
      );
}

class ContradictionRecord {
  const ContradictionRecord({
    required this.id,
    required this.suspectId,
    required this.title,
    required this.evidenceIds,
    required this.summary,
  });

  final String id;
  final String suspectId;
  final String title;
  final List<String> evidenceIds;
  final String summary;
}

class FinalRound {
  const FinalRound({
    required this.title,
    required this.prompt,
    required this.acceptedEvidence,
    required this.successLine,
    required this.failLine,
  });

  final String title;
  final String prompt;
  final List<String> acceptedEvidence;
  final String successLine;
  final String failLine;
}

const caseTruth = CaseTruth(
  victim: "Adrian Sol, famous digital artist",
  timeOfDeath: "10:15 PM",
  causeOfDeath: "Blunt force trauma with the metal sculpture base",
  killer: "Victor Hale",
  motive: "Victor was stealing gallery funds and Adrian found the fraud report",
  killerMistake: "Victor's access card opened the main hall at 10:12 PM",
  falseSuspect: "Mira Vale",
  keyContradiction:
      "Victor says he was in the office, but access logs and CCTV shadow place him near the main hall.",
  finalProof:
      "The hidden USB contains Adrian's financial fraud report and Victor's threatening email.",
);

const rooms = <InvestigationRoom>[
  InvestigationRoom(
    id: "gallery",
    name: "Main Gallery Hall",
    assetPath: "assets/Environments/main_gallery_hall.svg",
    subtitle: "Neon sculpture, broken glass, blood on polished marble.",
    novaHint:
        "Start with the body outline and the sculpture. Whoever struck Adrian was close enough to panic.",
  ),
  InvestigationRoom(
    id: "office",
    name: "Back Office",
    assetPath: "assets/Environments/back_office.svg",
    subtitle: "Contracts, laptop, locked storage, and money trails.",
    novaHint:
        "Paperwork is rarely dramatic until it starts explaining motive.",
  ),
  InvestigationRoom(
    id: "security",
    name: "Security Room",
    assetPath: "assets/Environments/security_room.svg",
    subtitle: "CCTV monitors, access terminal, deleted footage.",
    novaHint:
        "If somebody moved during the blackout, the machines may remember what people refuse to.",
  ),
  InvestigationRoom(
    id: "rooftop",
    name: "Rooftop Exit",
    assetPath: "assets/Environments/rooftop_exit.svg",
    subtitle: "Rain, footprints, an emergency door, and planted emotion.",
    novaHint:
        "This exit smells like misdirection. Pretty rain, ugly timeline.",
  ),
  InvestigationRoom(
    id: "boardroom",
    name: "Detective Board Room",
    assetPath: "assets/Environments/detective_board_room.svg",
    subtitle: "Suspects, timelines, red strings, final theory.",
    novaHint:
        "Pin the evidence to the person. A good theory survives contact with the timeline.",
  ),
];

const roomExits = <RoomExit>[
  RoomExit(
    fromRoomId: "gallery",
    toRoomId: "office",
    label: "Back Office",
    x: 0.16,
    y: 0.40,
    requiresUnlockedRoom: true,
  ),
  RoomExit(
    fromRoomId: "gallery",
    toRoomId: "security",
    label: "Security",
    x: 0.84,
    y: 0.40,
    requiresUnlockedRoom: true,
  ),
  RoomExit(
    fromRoomId: "gallery",
    toRoomId: "rooftop",
    label: "Rooftop Exit",
    x: 0.77,
    y: 0.78,
    requiresUnlockedRoom: true,
  ),
  RoomExit(
    fromRoomId: "gallery",
    toRoomId: "boardroom",
    label: "Case Board",
    x: 0.48,
    y: 0.86,
    requiresUnlockedRoom: false,
  ),
  RoomExit(
    fromRoomId: "office",
    toRoomId: "gallery",
    label: "Gallery Hall",
    x: 0.12,
    y: 0.78,
    requiresUnlockedRoom: false,
  ),
  RoomExit(
    fromRoomId: "office",
    toRoomId: "security",
    label: "Security Wing",
    x: 0.86,
    y: 0.72,
    requiresUnlockedRoom: true,
  ),
  RoomExit(
    fromRoomId: "security",
    toRoomId: "gallery",
    label: "Gallery Hall",
    x: 0.12,
    y: 0.78,
    requiresUnlockedRoom: false,
  ),
  RoomExit(
    fromRoomId: "security",
    toRoomId: "rooftop",
    label: "Roof Stairs",
    x: 0.84,
    y: 0.74,
    requiresUnlockedRoom: true,
  ),
  RoomExit(
    fromRoomId: "rooftop",
    toRoomId: "gallery",
    label: "Gallery Hall",
    x: 0.78,
    y: 0.48,
    requiresUnlockedRoom: false,
  ),
  RoomExit(
    fromRoomId: "boardroom",
    toRoomId: "gallery",
    label: "Return To Scene",
    x: 0.50,
    y: 0.84,
    requiresUnlockedRoom: false,
  ),
];

const suspects = <SuspectProfile>[
  SuspectProfile(
    id: "victor",
    name: "Victor Hale",
    role: "Gallery Manager",
    personality: "Smooth, professional, nervous under pressure.",
    motive: "Adrian discovered Victor was stealing gallery funds.",
    secret: "He changed the event schedule to create confusion.",
    lie:
        "He says he was in the office during the murder, but CCTV places him near the main hall.",
    baseAlibi:
        "I was in the back office from ten until after the blackout. I did not see Adrian again.",
    portraitPrefix: "assets/Characters/victor_hale",
    accentHex: "28D7FF",
    forbiddenFacts: [
      "Do not confess before the final confrontation.",
      "Do not reveal the hidden USB unless pressure and evidence justify it.",
      "Do not name yourself as killer outside the solved ending.",
    ],
  ),
  SuspectProfile(
    id: "mira",
    name: "Mira Vale",
    role: "Ex-Lover",
    personality: "Emotional, defensive, heartbroken.",
    motive: "Adrian planned to expose private messages after leaving her.",
    secret: "She argued with Adrian 30 minutes before death.",
    lie:
        "She says she left early, but her bracelet piece is found at the rooftop exit.",
    baseAlibi:
        "I left before the unveiling. Adrian and I were finished. I had no reason to stay.",
    portraitPrefix: "assets/Characters/mira_vale",
    accentHex: "FF4D9A",
    forbiddenFacts: [
      "Do not claim to be the killer.",
      "Do not know Victor's financial fraud.",
      "Do not invent a new lover, suspect, or weapon.",
    ],
  ),
  SuspectProfile(
    id: "rayan",
    name: "Rayan Knox",
    role: "Rival Artist",
    personality: "Jealous, arrogant, sarcastic.",
    motive: "Adrian copied his artwork and ruined his reputation.",
    secret: "He threatened Adrian in a message.",
    lie:
        "He says he never touched the sculpture, but his fingerprints are found on it.",
    baseAlibi:
        "I was near the installation earlier. I left the hall before the blackout. Adrian was alive.",
    portraitPrefix: "assets/Characters/rayan_knox",
    accentHex: "9A6BFF",
    forbiddenFacts: [
      "Do not claim Victor killed Adrian.",
      "Do not admit murder.",
      "Do not invent a second weapon.",
    ],
  ),
  SuspectProfile(
    id: "elias",
    name: "Elias Reed",
    role: "Security Guard",
    personality: "Tired, guilty, scared, low confidence.",
    motive: "He was bribed to disable a camera.",
    secret: "He deleted part of the CCTV footage.",
    lie:
        "He says the camera malfunctioned, but system logs show manual deletion.",
    baseAlibi:
        "Camera three glitched during the blackout. I logged it as a malfunction. That's all.",
    portraitPrefix: "assets/Characters/elias_reed",
    accentHex: "21E7B2",
    forbiddenFacts: [
      "Do not reveal who bribed you unless evidence pressure is high.",
      "Do not claim to be the killer.",
      "Do not invent outside conspirators.",
    ],
  ),
];

const evidenceItems = <EvidenceItem>[
  EvidenceItem(
    id: "broken_wine_glass",
    name: "Broken Wine Glass",
    type: EvidenceType.physical,
    description:
        "A shattered glass near the body outline. The stem is snapped inward, as if dropped during a sudden struggle.",
    importance: 2,
    assetPath: "assets/Clues/broken_wine_glass.svg",
    roomId: "gallery",
    x: 0.21,
    y: 0.66,
    linkedSuspects: ["mira", "victor"],
    shortFinding: "The struggle began near the hospitality table.",
  ),
  EvidenceItem(
    id: "blood_mark",
    name: "Blood Mark Near Sculpture",
    type: EvidenceType.physical,
    description:
        "A dark blood smear arcs beside the neon sculpture. The direction points away from the rooftop exit.",
    importance: 4,
    assetPath: "assets/Clues/blood_mark.svg",
    roomId: "gallery",
    x: 0.67,
    y: 0.67,
    linkedSuspects: ["victor", "rayan"],
    shortFinding: "The fatal strike happened beside the sculpture.",
  ),
  EvidenceItem(
    id: "metal_sculpture_base",
    name: "Metal Sculpture Base",
    type: EvidenceType.physical,
    description:
        "The base is loose, heavy, and dented. Blood residue sits under the lower rim where casual eyes would miss it.",
    importance: 5,
    assetPath: "assets/Clues/metal_sculpture_base.svg",
    roomId: "gallery",
    x: 0.56,
    y: 0.54,
    linkedSuspects: ["victor", "rayan"],
    shortFinding: "The sculpture base matches the wound pattern.",
  ),
  EvidenceItem(
    id: "fingerprints_on_sculpture",
    name: "Fingerprints on Sculpture",
    type: EvidenceType.physical,
    description:
        "Partial prints on the sculpture belong to Rayan, but the grip angle suggests it was touched before the murder.",
    importance: 3,
    assetPath: "assets/Clues/fingerprints_on_sculpture.svg",
    roomId: "gallery",
    x: 0.60,
    y: 0.48,
    requires: ["metal_sculpture_base"],
    linkedSuspects: ["rayan"],
    shortFinding: "Rayan lied about never touching the sculpture.",
  ),
  EvidenceItem(
    id: "victims_phone_message",
    name: "Victim's Phone Message",
    type: EvidenceType.digital,
    description:
        "Adrian wrote, 'If Victor won't explain the accounts tonight, I'll make the audit public.' The message was unsent.",
    importance: 5,
    assetPath: "assets/Clues/victims_phone_message.svg",
    roomId: "gallery",
    x: 0.33,
    y: 0.62,
    linkedSuspects: ["victor"],
    shortFinding: "Adrian planned to confront Victor about money.",
  ),
  EvidenceItem(
    id: "torn_contract",
    name: "Torn Contract",
    type: EvidenceType.digital,
    description:
        "A gallery contract is ripped through a clause on artist payouts. The initials VH are written beside a transfer note.",
    importance: 4,
    assetPath: "assets/Clues/torn_contract.svg",
    roomId: "office",
    x: 0.39,
    y: 0.72,
    linkedSuspects: ["victor"],
    shortFinding: "The financial fraud has paper roots.",
  ),
  EvidenceItem(
    id: "hidden_usb_drive",
    name: "Hidden USB Drive",
    type: EvidenceType.digital,
    description:
        "A USB drive taped under the drawer contains Adrian's fraud report, payout exports, and an encrypted email thread.",
    importance: 5,
    assetPath: "assets/Clues/hidden_usb_drive.svg",
    roomId: "office",
    x: 0.64,
    y: 0.69,
    requires: ["torn_contract"],
    linkedSuspects: ["victor"],
    shortFinding: "Adrian had proof Victor was stealing gallery funds.",
  ),
  EvidenceItem(
    id: "threatening_email",
    name: "Threatening Email From Victor",
    type: EvidenceType.digital,
    description:
        "Victor emailed Adrian at 9:48 PM: 'Drop the audit tonight, or I will end the only thing you care about.'",
    importance: 5,
    assetPath: "assets/Clues/threatening_email.svg",
    roomId: "office",
    x: 0.36,
    y: 0.42,
    requires: ["hidden_usb_drive"],
    linkedSuspects: ["victor"],
    shortFinding: "Victor threatened Adrian before the murder.",
  ),
  EvidenceItem(
    id: "cctv_shadow",
    name: "CCTV Shadow at 10:12 PM",
    type: EvidenceType.timeline,
    description:
        "A partial silhouette crosses the main hall at 10:12 PM. The gait and blazer outline match Victor.",
    importance: 5,
    assetPath: "assets/Clues/cctv_shadow.svg",
    roomId: "security",
    x: 0.30,
    y: 0.33,
    linkedSuspects: ["victor"],
    shortFinding: "Victor was near the hall minutes before death.",
  ),
  EvidenceItem(
    id: "access_card_log",
    name: "Access Card Log",
    type: EvidenceType.timeline,
    description:
        "Victor Hale's manager card opened the main gallery hall door at 10:12 PM, three minutes before death.",
    importance: 5,
    assetPath: "assets/Clues/access_card_log.svg",
    roomId: "security",
    x: 0.67,
    y: 0.69,
    linkedSuspects: ["victor"],
    shortFinding: "Victor's alibi conflicts with the access log.",
  ),
  EvidenceItem(
    id: "deleted_cctv_segment",
    name: "Deleted CCTV Segment",
    type: EvidenceType.digital,
    description:
        "Camera three is missing 90 seconds around the blackout. The deletion happened after the gallery reopened.",
    importance: 4,
    assetPath: "assets/Clues/deleted_cctv_segment.svg",
    roomId: "security",
    x: 0.49,
    y: 0.22,
    linkedSuspects: ["elias", "victor"],
    shortFinding: "The camera did not simply fail.",
  ),
  EvidenceItem(
    id: "manual_deletion_system_log",
    name: "Manual Deletion System Log",
    type: EvidenceType.digital,
    description:
        "The system recorded a manual delete from Elias Reed's station. His login was active at 10:41 PM.",
    importance: 4,
    assetPath: "assets/Clues/manual_deletion_system_log.svg",
    roomId: "security",
    x: 0.35,
    y: 0.70,
    requires: ["deleted_cctv_segment"],
    linkedSuspects: ["elias"],
    shortFinding: "Elias lied about a camera malfunction.",
  ),
  EvidenceItem(
    id: "gallery_blackout_report",
    name: "Gallery Blackout Report",
    type: EvidenceType.timeline,
    description:
        "Power dropped for 41 seconds at 10:14 PM. The emergency lights kept the hall camera partially alive.",
    importance: 4,
    assetPath: "assets/Clues/gallery_blackout_report.svg",
    roomId: "security",
    x: 0.71,
    y: 0.34,
    linkedSuspects: ["victor", "elias"],
    shortFinding: "The blackout created the murder window.",
  ),
  EvidenceItem(
    id: "bracelet_piece",
    name: "Bracelet Piece From Mira",
    type: EvidenceType.physical,
    description:
        "A pink-gold bracelet shard near the rooftop door. It is Mira's, but the rain pattern suggests it was dropped earlier.",
    importance: 3,
    assetPath: "assets/Clues/bracelet_piece.svg",
    roomId: "rooftop",
    x: 0.30,
    y: 0.78,
    linkedSuspects: ["mira"],
    shortFinding: "Mira lied about leaving, but the timing does not prove murder.",
  ),
  EvidenceItem(
    id: "cigarette_butt",
    name: "Cigarette Butt on Rooftop",
    type: EvidenceType.physical,
    description:
        "A half-smoked cigarette with security-issue filter paper. Elias was nervous here after the murder.",
    importance: 2,
    assetPath: "assets/Clues/cigarette_butt.svg",
    roomId: "rooftop",
    x: 0.65,
    y: 0.75,
    linkedSuspects: ["elias"],
    shortFinding: "Elias came to the rooftop after deleting footage.",
  ),
];

const contradictionRecords = <ContradictionRecord>[
  ContradictionRecord(
    id: "victor_alibi",
    suspectId: "victor",
    title: "Victor's Alibi Changed",
    evidenceIds: ["access_card_log", "cctv_shadow"],
    summary:
        "Victor claimed he stayed in the office, but access data and a CCTV shadow put him in the hall at 10:12 PM.",
  ),
  ContradictionRecord(
    id: "mira_rooftop",
    suspectId: "mira",
    title: "Mira Did Not Leave Early",
    evidenceIds: ["bracelet_piece"],
    summary:
        "Mira's bracelet was found at the rooftop exit, proving she stayed longer than she admitted.",
  ),
  ContradictionRecord(
    id: "rayan_sculpture",
    suspectId: "rayan",
    title: "Rayan Touched The Sculpture",
    evidenceIds: ["fingerprints_on_sculpture"],
    summary:
        "Rayan denied touching the sculpture, but his fingerprints are on the installation.",
  ),
  ContradictionRecord(
    id: "elias_deletion",
    suspectId: "elias",
    title: "Elias Deleted Footage",
    evidenceIds: ["manual_deletion_system_log", "deleted_cctv_segment"],
    summary:
        "Elias called it a malfunction, but the system log shows a manual deletion from his station.",
  ),
];

const finalRounds = <FinalRound>[
  FinalRound(
    title: "Round 1: Motive",
    prompt: "Prove Victor had a reason to silence Adrian.",
    acceptedEvidence: ["hidden_usb_drive", "threatening_email", "victims_phone_message"],
    successLine:
        "The fraud report gives Victor motive. Adrian had the accounts and Victor knew it.",
    failLine:
        "That evidence creates noise, not motive. Victor will slip away if the money trail is not shown.",
  ),
  FinalRound(
    title: "Round 2: Opportunity",
    prompt: "Prove Victor was near the murder scene when he said he was in the office.",
    acceptedEvidence: ["access_card_log", "cctv_shadow", "gallery_blackout_report"],
    successLine:
        "The access log pins Victor to the hall at 10:12 PM. His office alibi collapses.",
    failLine:
        "That does not place Victor in the hall. The timeline still has a hole.",
  ),
  FinalRound(
    title: "Round 3: Murder Method",
    prompt: "Prove how Adrian was killed.",
    acceptedEvidence: ["metal_sculpture_base", "blood_mark", "fingerprints_on_sculpture"],
    successLine:
        "The metal base, blood arc, and wound pattern line up. The weapon was in the gallery.",
    failLine:
        "That is not the murder method. The physical strike still needs proof.",
  ),
];

EvidenceItem evidenceById(String id) =>
    evidenceItems.firstWhere((item) => item.id == id);

InvestigationRoom roomById(String id) =>
    rooms.firstWhere((room) => room.id == id);

List<RoomExit> exitsForRoom(String roomId) =>
    roomExits.where((exit) => exit.fromRoomId == roomId).toList();

SuspectProfile suspectById(String id) =>
    suspects.firstWhere((suspect) => suspect.id == id);

ContradictionRecord contradictionById(String id) =>
    contradictionRecords.firstWhere((record) => record.id == id);

PressureStage pressureStageFor(int pressure) {
  if (pressure >= 88) return PressureStage.broken;
  if (pressure >= 68) return PressureStage.panicked;
  if (pressure >= 45) return PressureStage.nervous;
  if (pressure >= 22) return PressureStage.defensive;
  return PressureStage.calm;
}

String emotionForPressure(int pressure) {
  final stage = pressureStageFor(pressure);
  switch (stage) {
    case PressureStage.calm:
      return "neutral";
    case PressureStage.defensive:
      return "angry";
    case PressureStage.nervous:
      return "nervous";
    case PressureStage.panicked:
    case PressureStage.broken:
      return "broken";
  }
}
