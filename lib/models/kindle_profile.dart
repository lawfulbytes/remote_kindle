import 'package:uuid/uuid.dart';

class KindleProfile {
  String id;
  String name;
  String ipAddress;
  String macAddress;
  int sshPort;
  String nextPageHexdump;
  String prevPageHexdump;
  String eventTarget;

  KindleProfile({
    String? id,
    this.name = 'Kindle Paperwhite 5',
    this.ipAddress = '192.168.1.2',
    this.macAddress = '',
    this.sshPort = 2222,
    this.nextPageHexdump = 'printf "\\x22\\xb1\\xe7\\x69\\x64\\x92\\x09\\x00\\x03\\x00\\x39\\x00\\x00\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x64\\x92\\x09\\x00\\x03\\x00\\x35\\x00\\xc5\\x04\\x00\\x00\\x22\\xb1\\xe7\\x69\\x64\\x92\\x09\\x00\\x03\\x00\\x36\\x00\\x6c\\x03\\x00\\x00\\x22\\xb1\\xe7\\x69\\x64\\x92\\x09\\x00\\x03\\x00\\x3a\\x00\\x49\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x64\\x92\\x09\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x93\\x24\\x0a\\x00\\x03\\x00\\x35\\x00\\xc4\\x04\\x00\\x00\\x22\\xb1\\xe7\\x69\\x93\\x24\\x0a\\x00\\x03\\x00\\x3a\\x00\\x4f\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x93\\x24\\x0a\\x00\\x03\\x00\\x30\\x00\\x67\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x93\\x24\\x0a\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x2c\\x56\\x0a\\x00\\x03\\x00\\x35\\x00\\xc3\\x04\\x00\\x00\\x22\\xb1\\xe7\\x69\\x2c\\x56\\x0a\\x00\\x03\\x00\\x3a\\x00\\x4c\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x2c\\x56\\x0a\\x00\\x03\\x00\\x30\\x00\\x5c\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x2c\\x56\\x0a\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x22\\xb1\\xe7\\x69\\x78\\xb7\\x0a\\x00\\x03\\x00\\x39\\x00\\xff\\xff\\xff\\xff\\x22\\xb1\\xe7\\x69\\x78\\xb7\\x0a\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00" > /dev/input/event0',
    this.prevPageHexdump = 'printf "\\xe9\\xb0\\xe7\\x69\\xd7\\x4c\\x09\\x00\\x03\\x00\\x2f\\x00\\x00\\x00\\x00\\x00\\xe9\\xb0\\xe7\\x69\\xd7\\x4c\\x09\\x00\\x03\\x00\\x39\\x00\\x00\\x00\\x00\\x00\\xe9\\xb0\\xe7\\x69\\xd7\\x4c\\x09\\x00\\x03\\x00\\x35\\x00\\x0b\\x00\\x00\\x00\\xe9\\xb0\\xe7\\x69\\xd7\\x4c\\x09\\x00\\x03\\x00\\x36\\x00\\x19\\x03\\x00\\x00\\xe9\\xb0\\xe7\\x69\\xd7\\x4c\\x09\\x00\\x03\\x00\\x3a\\x00\\x46\\x00\\x00\\x00\\xe9\\xb0\\xe7\\x69\\xd7\\x4c\\x09\\x00\\x03\\x00\\x30\\x00\\x5c\\x00\\x00\\x00\\xe9\\xb0\\xe7\\x69\\xd7\\x4c\\x09\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\xe9\\xb0\\xe7\\x69\\x76\\x40\\x0a\\x00\\x03\\x00\\x39\\x00\\xff\\xff\\xff\\xff\\xe9\\xb0\\xe7\\x69\\x76\\x40\\x0a\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00\\x00" > /dev/input/event0',
    this.eventTarget = 'event0',
  }) : id = id ?? const Uuid().v4();

  factory KindleProfile.fromJson(Map<String, dynamic> json) {
    return KindleProfile(
      id: json['id'] as String?,
      name: json['name'] as String? ?? 'Kindle Paperwhite 5',
      ipAddress: json['ipAddress'] as String? ?? '192.168.1.2',
      macAddress: json['macAddress'] as String? ?? '',
      sshPort: json['sshPort'] as int? ?? 2222,
      nextPageHexdump: json['nextPageHexdump'] as String? ?? '',
      prevPageHexdump: json['prevPageHexdump'] as String? ?? '',
      eventTarget: json['eventTarget'] as String? ?? 'event0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ipAddress': ipAddress,
      'macAddress': macAddress,
      'sshPort': sshPort,
      'nextPageHexdump': nextPageHexdump,
      'prevPageHexdump': prevPageHexdump,
      'eventTarget': eventTarget,
    };
  }

  KindleProfile copyWith({
    String? name,
    String? ipAddress,
    String? macAddress,
    int? sshPort,
    String? nextPageHexdump,
    String? prevPageHexdump,
    String? eventTarget,
  }) {
    return KindleProfile(
      id: id,
      name: name ?? this.name,
      ipAddress: ipAddress ?? this.ipAddress,
      macAddress: macAddress ?? this.macAddress,
      sshPort: sshPort ?? this.sshPort,
      nextPageHexdump: nextPageHexdump ?? this.nextPageHexdump,
      prevPageHexdump: prevPageHexdump ?? this.prevPageHexdump,
      eventTarget: eventTarget ?? this.eventTarget,
    );
  }
}
