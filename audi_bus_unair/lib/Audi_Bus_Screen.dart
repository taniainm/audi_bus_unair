import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

// Model
enum BusState { idle, enroute }

class BusInfo {
  final String id;
  final String plate;
  final Color color;
  int passengers;

  final String routeKey;
  final String originStop;

  final Set<String> allowedStops;

  LatLng position = const LatLng(0, 0);
  List<LatLng> route = [];

  List<DateTime> scheduledDepartures = [];

  // Jadwal detail per halte untuk setiap trip
  List<Map<String, DateTime>> detailedSchedule = [];

  List<double> segmentTimings = [];

  double tripElapsedSeconds = 0;
  BusState state = BusState.idle;
  int segmentIndex = 0;

  // Trip aktif saat ini
  int currentTripIndex = -1;

  BusInfo(
    this.id,
    this.plate,
    this.color,
    this.passengers, {
    required this.routeKey,
    required this.originStop,
    required this.allowedStops,
  });
}

// Main screen
class AudiBusScreen extends StatefulWidget {
  const AudiBusScreen({super.key});

  @override
  State<AudiBusScreen> createState() => _AudiBusScreenState();
}

class _AudiBusScreenState extends State<AudiBusScreen> {
  final MapController mapController = MapController();
  Timer? tickTimer;
  Timer? passengerTimer;

  BusInfo? selectedBus;

  final halteCoords = {
    "Kampus A": LatLng(-7.2648061, 112.7585836),
    "Kampus B": LatLng(-7.2684700, 112.7586250),
    "Kampus C": LatLng(-7.2687160, 112.7842400),
  };

  List<String> get halteList => halteCoords.keys.toList();

  String from = "Kampus A";
  String to = "Kampus B";

  Map<String, List<LatLng>> routeMap = {};
  List<LatLng> routePolyline = [];

  List<BusInfo> buses = [];

  @override
  void initState() {
    super.initState();
    initBuses();
    assignJadwal();
    fetchRoutes();
    startTick();
    startRandomPassengerUpdates();
  }

  @override
  void dispose() {
    tickTimer?.cancel();
    passengerTimer?.cancel();
    super.dispose();
  }

  void initBuses() {
    buses = [
      BusInfo("BUS 0", "L 1000 U0", Colors.orange, 10,
          routeKey: "A-B-A",
          originStop: "Kampus A",
          allowedStops: {"Kampus A", "Kampus B"}),
      BusInfo("BUS 1", "L 1101 U1", Colors.green, 12,
          routeKey: "B-A-C-B",
          originStop: "Kampus B",
          allowedStops: {"Kampus A", "Kampus B", "Kampus C"}),
      BusInfo("BUS 2", "L 1102 U2", Colors.yellow, 14,
          routeKey: "B-A-C-B",
          originStop: "Kampus B",
          allowedStops: {"Kampus A", "Kampus B", "Kampus C"}),
      BusInfo("BUS 3", "L 1103 U3", Colors.purple, 9,
          routeKey: "B-A-C-B",
          originStop: "Kampus B",
          allowedStops: {"Kampus A", "Kampus B", "Kampus C"}),
      BusInfo("BUS A", "L 1201 UA", Colors.blue, 11,
          routeKey: "C-B-A-C",
          originStop: "Kampus C",
          allowedStops: {"Kampus A", "Kampus B", "Kampus C"}),
      BusInfo("BUS B", "L 1202 UB", Colors.red, 13,
          routeKey: "C-B-A-C",
          originStop: "Kampus C",
          allowedStops: {"Kampus A", "Kampus B", "Kampus C"}),
      BusInfo("BUS C", "L 1203 UC", Colors.indigo, 8,
          routeKey: "C-B-A-C",
          originStop: "Kampus C",
          allowedStops: {"Kampus A", "Kampus B", "Kampus C"}),
    ];
  }

  void assignJadwal() {
    final now = DateTime.now();
    DateTime conv(String hm) {
      final x = hm.split(":");
      return DateTime(
          now.year, now.month, now.day, int.parse(x[0]), int.parse(x[1]));
    }

    // Rute A–B–A (Bus 0)
    final tripsABA = [
      {"A": "05:30", "B_arr": "05:40", "B": "06:00", "A_arr": "06:10"},
      {"A": "06:30", "B_arr": "06:40", "B": "07:00", "A_arr": "07:10"},
      {"A": "07:30", "B_arr": "07:40", "B": "08:00", "A_arr": "08:10"},
      {"A": "08:30", "B_arr": "08:40", "B": "09:00", "A_arr": "09:10"},
      {"A": "09:30", "B_arr": "09:40", "B": "10:00", "A_arr": "10:10"},
      {"A": "10:30", "B_arr": "10:40", "B": "11:00", "A_arr": "11:10"},
      {"A": "11:30", "B_arr": "11:40", "B": "12:00", "A_arr": "12:10"},
      {"A": "12:30", "B_arr": "12:40", "B": "13:00", "A_arr": "13:10"},
      {"A": "13:30", "B_arr": "13:40", "B": "14:00", "A_arr": "14:10"},
    ];

    buses[0].detailedSchedule = tripsABA.map((t) {
      return {
        "A_depart": conv(t["A"]!),
        "B_arrive": conv(t["B_arr"]!),
        "B_depart": conv(t["B"]!),
        "A_arrive": conv(t["A_arr"]!),
      };
    }).toList();

    buses[0].scheduledDepartures = tripsABA.map((t) => conv(t["A"]!)).toList();

    // Rute B–A–C–B (Bus 1, 2, 3)
    final tripsBACB_bus1 = [
      {
        "B": "05:30",
        "A_arr": "05:40",
        "A": "05:50",
        "C_arr": "06:10",
        "C": "06:20",
        "B_arr": "06:50"
      },
      {
        "B": "07:30",
        "A_arr": "07:40",
        "A": "07:50",
        "C_arr": "08:10",
        "C": "08:20",
        "B_arr": "08:50"
      },
      {
        "B": "09:30",
        "A_arr": "09:40",
        "A": "09:50",
        "C_arr": "10:10",
        "C": "10:20",
        "B_arr": "10:50"
      },
      {
        "B": "11:30",
        "A_arr": "11:40",
        "A": "11:50",
        "C_arr": "12:10",
        "C": "12:20",
        "B_arr": "12:50"
      },
      {
        "B": "13:30",
        "A_arr": "13:40",
        "A": "13:50",
        "C_arr": "14:10",
        "C": "14:20",
        "B_arr": "14:50"
      },
    ];

    final tripsBACB_bus2 = [
      {
        "B": "06:30",
        "A_arr": "06:40",
        "A": "06:50",
        "C_arr": "07:10",
        "C": "07:20",
        "B_arr": "07:50"
      },
      {
        "B": "08:30",
        "A_arr": "08:40",
        "A": "08:50",
        "C_arr": "09:10",
        "C": "09:20",
        "B_arr": "09:50"
      },
      {
        "B": "10:30",
        "A_arr": "10:40",
        "A": "10:50",
        "C_arr": "11:10",
        "C": "11:20",
        "B_arr": "11:50"
      },
      {
        "B": "12:30",
        "A_arr": "12:40",
        "A": "12:50",
        "C_arr": "13:10",
        "C": "13:20",
        "B_arr": "13:50"
      },
    ];

    final tripsBACB_bus3 = [
      {
        "B": "10:30",
        "A_arr": "10:40",
        "A": "10:45",
        "C_arr": "11:05",
        "C": "11:10",
        "B_arr": "11:40"
      },
      {
        "B": "12:30",
        "A_arr": "12:40",
        "A": "12:45",
        "C_arr": "13:05",
        "C": "13:10",
        "B_arr": "13:40"
      },
      {
        "B": "14:30",
        "A_arr": "14:40",
        "A": "14:45",
        "C_arr": "15:05",
        "C": "15:10",
        "B_arr": "15:40"
      },
      {
        "B": "16:30",
        "A_arr": "16:40",
        "A": "16:45",
        "C_arr": "17:15",
        "C": "17:20",
        "B_arr": "17:40"
      },
      {
        "B": "18:00",
        "A_arr": "18:10",
        "A": "18:15",
        "C_arr": "18:30",
        "C": "18:35",
        "B_arr": "19:05"
      },
    ];

    List<List<Map<String, String>>> listBACB = [
      tripsBACB_bus1,
      tripsBACB_bus2,
      tripsBACB_bus3,
    ];

    for (int bi = 0; bi < 3; bi++) {
      buses[1 + bi].detailedSchedule = listBACB[bi].map((t) {
        return {
          "B_depart": conv(t["B"]!),
          "A_arrive": conv(t["A_arr"]!),
          "A_depart": conv(t["A"]!),
          "C_arrive": conv(t["C_arr"]!),
          "C_depart": conv(t["C"]!),
          "B_arrive": conv(t["B_arr"]!),
        };
      }).toList();

      buses[1 + bi].scheduledDepartures =
          listBACB[bi].map((t) => conv(t["B"]!)).toList();
    }

    // Rute C–B–A–C (Bus A, B, C)
    final tripsCBAC_A = [
      {
        "C": "05:30",
        "B_arr": "06:00",
        "B": "06:10",
        "A_arr": "06:20",
        "A": "06:30",
        "C_arr": "06:50"
      },
      {
        "C": "07:30",
        "B_arr": "08:00",
        "B": "08:10",
        "A_arr": "08:20",
        "A": "08:30",
        "C_arr": "08:50"
      },
      {
        "C": "09:30",
        "B_arr": "10:00",
        "B": "10:10",
        "A_arr": "10:20",
        "A": "10:30",
        "C_arr": "10:50"
      },
      {
        "C": "11:30",
        "B_arr": "12:00",
        "B": "12:10",
        "A_arr": "12:20",
        "A": "12:30",
        "C_arr": "12:50"
      },
    ];

    final tripsCBAC_B = [
      {
        "C": "06:30",
        "B_arr": "07:00",
        "B": "07:10",
        "A_arr": "07:20",
        "A": "07:30",
        "C_arr": "07:50"
      },
      {
        "C": "08:30",
        "B_arr": "09:00",
        "B": "09:10",
        "A_arr": "09:20",
        "A": "09:30",
        "C_arr": "09:50"
      },
      {
        "C": "10:30",
        "B_arr": "11:00",
        "B": "11:10",
        "A_arr": "11:20",
        "A": "11:30",
        "C_arr": "11:50"
      },
      {
        "C": "12:30",
        "B_arr": "13:00",
        "B": "13:10",
        "A_arr": "13:20",
        "A": "13:30",
        "C_arr": "13:50"
      },
    ];

    final tripsCBAC_C = [
      {
        "C": "10:30",
        "B_arr": "11:00",
        "B": "11:10",
        "A_arr": "11:20",
        "A": "11:30",
        "C_arr": "11:50"
      },
      {
        "C": "12:30",
        "B_arr": "13:00",
        "B": "13:10",
        "A_arr": "13:20",
        "A": "13:30",
        "C_arr": "13:50"
      },
      {
        "C": "14:30",
        "B_arr": "15:00",
        "B": "15:05",
        "A_arr": "15:15",
        "A": "15:20",
        "C_arr": "15:40"
      },
      {
        "C": "16:30",
        "B_arr": "17:00",
        "B": "17:05",
        "A_arr": "17:15",
        "A": "17:20",
        "C_arr": "17:40"
      },
      {
        "C": "18:00",
        "B_arr": "18:30",
        "B": "18:35",
        "A_arr": "18:45",
        "A": "18:50",
        "C_arr": "19:10"
      },
    ];

    List<List<Map<String, String>>> listCBAC = [
      tripsCBAC_A,
      tripsCBAC_B,
      tripsCBAC_C,
    ];

    for (int bi = 0; bi < 3; bi++) {
      buses[4 + bi].detailedSchedule = listCBAC[bi].map((t) {
        return {
          "C_depart": conv(t["C"]!),
          "B_arrive": conv(t["B_arr"]!),
          "B_depart": conv(t["B"]!),
          "A_arrive": conv(t["A_arr"]!),
          "A_depart": conv(t["A"]!),
          "C_arrive": conv(t["C_arr"]!),
        };
      }).toList();

      buses[4 + bi].scheduledDepartures =
          listCBAC[bi].map((t) => conv(t["C"]!)).toList();
    }
  }

  Future<List<LatLng>> fetchSegment(LatLng s, LatLng e) async {
    final url =
        "https://router.project-osrm.org/route/v1/driving/${s.longitude},${s.latitude};${e.longitude},${e.latitude}?overview=full&geometries=geojson";

    try {
      final r = await http.get(Uri.parse(url));
      if (r.statusCode != 200) return [];
      final coords = jsonDecode(r.body)["routes"][0]["geometry"]["coordinates"];
      return coords.map<LatLng>((c) => LatLng(c[1], c[0])).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> fetchRoutes() async {
    final A = halteCoords["Kampus A"]!;
    final B = halteCoords["Kampus B"]!;
    final C = halteCoords["Kampus C"]!;

    routeMap["A-B-A"] = [
      ...await fetchSegment(A, B),
      ...await fetchSegment(B, A)
    ];

    routeMap["B-A-C-B"] = [
      ...await fetchSegment(B, A),
      ...await fetchSegment(A, C),
      ...await fetchSegment(C, B)
    ];

    routeMap["C-B-A-C"] = [
      ...await fetchSegment(C, B),
      ...await fetchSegment(B, A),
      ...await fetchSegment(A, C)
    ];

    for (var b in buses) {
      b.route = routeMap[b.routeKey] ?? [];
      if (b.route.isNotEmpty) {
        final origin = halteCoords[b.originStop]!;
        b.position = _closest(b.route, origin);
      }
    }

    setState(() {});
  }

  LatLng _closest(List<LatLng> route, LatLng target) {
    final dist = Distance();
    double best = double.infinity;
    LatLng chosen = route.first;

    for (var p in route) {
      final d = dist.as(LengthUnit.Meter, p, target);
      if (d < best) {
        best = d;
        chosen = p;
      }
    }
    return chosen;
  }

  double calcETAseconds(LatLng pos, LatLng target) {
    const double speed = 7.0;
    final d = Distance().as(LengthUnit.Meter, pos, target);
    return d / speed;
  }

  void startRandomPassengerUpdates() {
    final rnd = Random();
    passengerTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      setState(() {
        for (var b in buses) {
          b.passengers = 5 + rnd.nextInt(45);
        }
      });
    });
  }

  void startTick() {
    tickTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      updateBusesTick(0.5);
    });
  }

  void updateBusesTick(double dt) {
    final now = DateTime.now();

    for (var bus in buses) {
      if (bus.route.isEmpty) continue;

      // Bus detailed schedule
      if (bus.detailedSchedule.isNotEmpty) {
        _updateBusWithDetailedSchedule(bus, now, dt);
      }
    }

    setState(() {});
  }

  void _updateBusWithDetailedSchedule(BusInfo bus, DateTime now, double dt) {
    if (bus.state == BusState.idle) {
      // Cari trip yang aktif sekarang
      for (int i = 0; i < bus.detailedSchedule.length; i++) {
        final schedule = bus.detailedSchedule[i];

        // Ambil waktu mulai dan akhir trip
        final tripStart = schedule.values.first;
        final tripEnd = schedule.values.last;

        // Cek apakah sekarang dalam range trip ini
        if (!now.isBefore(tripStart) && now.isBefore(tripEnd)) {
          // Trip ini aktif!
          bus.currentTripIndex = i;
          bus.state = BusState.enroute;

          final totalTripSec = tripEnd.difference(tripStart).inSeconds;
          bus.segmentTimings = _buildSegmentTimings(bus.route, totalTripSec);
          bus.tripElapsedSeconds =
              now.difference(tripStart).inSeconds.toDouble();

          print(
              "${bus.id} aktif di trip $i: ${_formatTime(tripStart)} - ${_formatTime(tripEnd)}, elapsed: ${bus.tripElapsedSeconds}s");
          break;
        }
      }
    } else if (bus.state == BusState.enroute) {
      bus.tripElapsedSeconds += dt;

      if (bus.segmentTimings.isEmpty) return;

      final schedule = bus.detailedSchedule[bus.currentTripIndex];
      final tripStart = schedule.values.first;
      final tripEnd = schedule.values.last;

      // Cek apakah trip sudah selesai
      if (!now.isBefore(tripEnd)) {
        bus.position = bus.route.last;
        bus.state = BusState.idle;
        bus.tripElapsedSeconds = 0;
        bus.currentTripIndex = -1;
        print("${bus.id} selesai trip, kembali idle");
        return;
      }

      // Update posisi bus
      final total = bus.segmentTimings.last;

      int seg = 0;
      while (seg < bus.segmentTimings.length - 1 &&
          bus.tripElapsedSeconds >= bus.segmentTimings[seg + 1]) {
        seg++;
      }

      bus.segmentIndex = seg;

      final segStart = bus.segmentTimings[seg];
      final segEnd = bus.segmentTimings[seg + 1];
      final segDur = segEnd - segStart;
      final localT =
          segDur == 0 ? 0.0 : (bus.tripElapsedSeconds - segStart) / segDur;

      final rc = bus.route.length;
      final ptsPerSeg = (rc - 1) / (bus.segmentTimings.length - 1);

      final i1 = (seg * ptsPerSeg).floor().clamp(0, rc - 1);
      final i2 = ((seg + 1) * ptsPerSeg).floor().clamp(0, rc - 1);

      final p1 = bus.route[i1];
      final p2 = bus.route[i2];

      bus.position = LatLng(
        p1.latitude + (p2.latitude - p1.latitude) * localT,
        p1.longitude + (p2.longitude - p1.longitude) * localT,
      );
    }
  }

  List<double> _buildSegmentTimings(List<LatLng> route, int loopSeconds) {
    if (route.length < 2) return [0.0, loopSeconds.toDouble()];

    final dist = Distance();
    double total = 0;
    final seg = <double>[];

    for (int i = 0; i < route.length - 1; i++) {
      final d = dist.as(LengthUnit.Meter, route[i], route[i + 1]);
      seg.add(d);
      total += d;
    }

    if (total <= 0) {
      final per = loopSeconds / (route.length - 1);
      return [for (int i = 0; i <= route.length - 1; i++) per * i];
    }

    final times = <double>[0.0];
    double accum = 0;

    for (var d in seg) {
      accum += d;
      times.add(accum / total * loopSeconds);
    }

    times[times.length - 1] = loopSeconds.toDouble();
    return times;
  }

  Future<void> fetchRouteSingle() async {
    final s = halteCoords[from]!;
    final e = halteCoords[to]!;

    routePolyline = await fetchSegment(s, e);
    setState(() {});

    if (routePolyline.isNotEmpty) {
      final mid = routePolyline[routePolyline.length ~/ 2];
      mapController.move(mid, 15.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          buildMap(),
          if (selectedBus != null) buildBusCard(selectedBus!),
          Positioned(bottom: 0, left: 0, right: 0, child: bottomUI()),
        ],
      ),
    );
  }

  Widget buildMap() {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: halteCoords["Kampus A"]!,
        initialZoom: 15.0,
      ),
      children: [
        TileLayer(
          urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
          subdomains: const ["a", "b", "c"],
        ),
        PolylineLayer(
          polylines: [
            if (routePolyline.isNotEmpty)
              Polyline(
                  points: routePolyline, strokeWidth: 6, color: Colors.blue),
            for (var r in routeMap.values)
              Polyline(
                  points: r,
                  strokeWidth: 2,
                  color: Colors.blue.withOpacity(.18)),
            for (var b in buses)
              Polyline(
                  points: b.route,
                  strokeWidth: 2,
                  color: b.color.withOpacity(.12)),
          ],
        ),
        MarkerLayer(
          markers: [
            for (var e in halteCoords.entries)
              Marker(
                point: e.value,
                width: 80,
                height: 80,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(e.key,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                    const Icon(Icons.location_pin, color: Colors.red, size: 28),
                  ],
                ),
              ),
            for (var b in buses)
              Marker(
                point: b.position,
                width: 90,
                height: 90,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedBus = b;
                      mapController.move(b.position, 15.0);
                    });
                  },
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: b.color,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(.12),
                                blurRadius: 3)
                          ],
                        ),
                        child: Text(b.id,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ),
                      const SizedBox(height: 4),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: b.color,
                        child: const Icon(Icons.directions_bus,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget buildBusCard(BusInfo bus) {
    final dist = Distance();
    final now = DateTime.now();
    final userFrom = from;
    final userTarget = to;

    final bool canGo = bus.allowedStops.contains(userTarget) &&
        bus.allowedStops.contains(userFrom);
    // === PATCH: Jika bus tidak beroperasi atau tidak ada jadwal untuk halte ini → penumpang = 0 ===
    bool busHasNextSchedule =
        bus.scheduledDepartures.any((d) => d.isAfter(now));

// Jika bus tidak bisa ke halte user ATAU tidak ada jadwal berikutnya
    if (!canGo || !busHasNextSchedule) {
      bus.passengers = 0;
    }

    String nearest = halteCoords.keys.first;
    LatLng nearestPos = halteCoords.values.first;
    double nd = double.infinity;

    for (var e in halteCoords.entries) {
      final d = dist.as(LengthUnit.Meter, bus.position, e.value);
      if (d < nd) {
        nd = d;
        nearest = e.key;
        nearestPos = e.value;
      }
    }

    final progress =
        (bus.segmentTimings.isNotEmpty && bus.segmentTimings.last > 0)
            ? (bus.tripElapsedSeconds / bus.segmentTimings.last).clamp(0.0, 1.0)
            : 0.0;

    String statusText = "";
    String departureText = "";
    String arrivalText = "";
    String helpText = "";
    Color statusColor = Colors.grey;

    // ETA untuk halte dalam rute user
    List<Map<String, dynamic>> userRouteETAs = [];

    if (!canGo) {
      if (!bus.allowedStops.contains(userFrom)) {
        statusText = "Bus tidak melayani rute dari $userFrom";
        helpText =
            "Bus ini tidak melewati halte keberangkatan Anda. Silakan pilih bus lain.";
      } else if (!bus.allowedStops.contains(userTarget)) {
        statusText = "Bus tidak melayani rute ke $userTarget";
        helpText =
            "Bus ini tidak melewati halte tujuan Anda. Silakan pilih bus lain.";
      } else {
        statusText = "Bus tidak memiliki jadwal di rute ini";
        helpText = "Pilih bus lain atau ubah rute perjalanan Anda.";
      }
      statusColor = Colors.red;
    } else {
      if (bus.state == BusState.idle) {
        final nextIdx =
            bus.scheduledDepartures.indexWhere((d) => d.isAfter(now));

// Jika semua jadwal berangkat sudah lewat (bus tidak beroperasi)
        if (bus.scheduledDepartures.every((d) => d.isBefore(now))) {
          bus.passengers = 0;
        }

        if (nextIdx == -1) {
          statusText = "Bus sudah selesai operasional hari ini";
          helpText =
              "Jadwal terakhir sudah lewat. Bus tidak beroperasi lagi hari ini.";
          statusColor = Colors.orange;
        } else {
          final nextDeparture = bus.scheduledDepartures[nextIdx];
          final minutesUntil = nextDeparture.difference(now).inMinutes;

          if (nd < 100) {
            statusText = "Bus sedang di halte $nearest";
            helpText =
                "Bus sedang berhenti. Segera naik sebelum bus berangkat!";
            statusColor = Colors.green;
          } else {
            statusText = "Bus belum berangkat";
            helpText = "Tunggu bus tiba di halte keberangkatan Anda.";
            statusColor = Colors.grey;
          }

          // Hitung kapan bus tiba di halte keberangkatan user
          final arrivalInfo = _calculateArrivalTimesForUser(
              bus, nextDeparture, userFrom, userTarget, now);
          departureText = arrivalInfo['departure']!;
          arrivalText = arrivalInfo['arrival']!;
        }
      } else if (bus.state == BusState.enroute) {
        statusText = "Bus sedang dalam perjalanan";
        helpText =
            "Bus sedang menuju halte Anda. Lihat estimasi waktu tiba di bawah.";
        statusColor = Colors.blue;

        final pastDepartures =
            bus.scheduledDepartures.where((d) => !d.isAfter(now)).toList();

        if (pastDepartures.isNotEmpty) {
          final actualDeparture = pastDepartures.last;
          departureText =
              "Bus berangkat dari ${bus.originStop} pukul ${_formatTime(actualDeparture)}";

          // Hitung ETA hanya untuk rute user (from → to)
          if (bus.segmentTimings.isNotEmpty) {
            userRouteETAs =
                _calculateUserRouteETAs(bus, now, userFrom, userTarget);

            // Cari waktu tiba di tujuan dari userRouteETAs
            final destinationETA = userRouteETAs.firstWhere(
              (eta) => eta['isDestination'] == true,
              orElse: () => {},
            );

            if (destinationETA.isNotEmpty &&
                !(destinationETA['passed'] as bool)) {
              arrivalText = "Tiba di $userTarget ${destinationETA['eta']}";
            }
          }
        }
      }
    }

    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Container(
        constraints: const BoxConstraints(
          maxHeight: 400,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(.15), blurRadius: 12)
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: bus.color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(bus.id,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text("Penumpang: ${bus.passengers}/55",
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => setState(() => selectedBus = null),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(bus.plate,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold)),
              Text("Rute: ${bus.routeKey}",
                  style: const TextStyle(color: Colors.grey, fontSize: 11)),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress,
                color: bus.color,
                backgroundColor: Colors.grey.shade300,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: statusColor, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (helpText.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.help_outline,
                                color: Colors.blue.shade700, size: 14),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                helpText,
                                style: TextStyle(
                                  color: Colors.blue.shade900,
                                  fontSize: 11,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (departureText.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.schedule,
                              color: Colors.grey, size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              departureText,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (arrivalText.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.orange.shade300),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.flag,
                                color: Colors.orange.shade700, size: 14),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                arrivalText,
                                style: TextStyle(
                                  color: Colors.orange.shade900,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (userRouteETAs.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.route, color: Colors.blue, size: 14),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              "$userFrom → $userTarget",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        "Urutan kedatangan bus:",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...userRouteETAs.asMap().entries.map((entry) {
                        final index = entry.key;
                        final data = entry.value;
                        final halteName = data['name'] as String;
                        final etaText = data['eta'] as String;
                        final isPassed = data['passed'] as bool;
                        final isOrigin = data['isOrigin'] as bool;
                        final isDestination = data['isDestination'] as bool;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 20,
                                child: Column(
                                  children: [
                                    Icon(
                                      isOrigin
                                          ? Icons.trip_origin
                                          : isDestination
                                              ? Icons.flag
                                              : Icons.circle,
                                      color: isPassed
                                          ? Colors.grey
                                          : isDestination
                                              ? Colors.orange
                                              : Colors.blue,
                                      size: isOrigin || isDestination ? 14 : 8,
                                    ),
                                    if (index < userRouteETAs.length - 1)
                                      Container(
                                        width: 2,
                                        height: 12,
                                        color: Colors.grey.shade300,
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          halteName,
                                          style: TextStyle(
                                            color: isPassed
                                                ? Colors.grey
                                                : Colors.black87,
                                            fontSize: 11,
                                            fontWeight:
                                                isDestination || isOrigin
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                          ),
                                        ),
                                        if (isOrigin)
                                          Container(
                                            margin:
                                                const EdgeInsets.only(left: 4),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            child: Text(
                                              "Naik",
                                              style: TextStyle(
                                                fontSize: 8,
                                                color: Colors.blue.shade800,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        if (isDestination)
                                          Container(
                                            margin:
                                                const EdgeInsets.only(left: 4),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: Colors.orange.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            child: Text(
                                              "Turun",
                                              style: TextStyle(
                                                fontSize: 8,
                                                color: Colors.orange.shade800,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    Text(
                                      etaText,
                                      style: TextStyle(
                                        color: isPassed
                                            ? Colors.grey
                                            : Colors.grey.shade700,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text("Terdekat: $nearest",
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 10)),
                  ),
                  Text(
                      "${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.grey, fontSize: 10)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  // Mengambil jadwal berikutnya untuk halte tertentu (A/B/C)
  DateTime? _getNextScheduleForStop(
      BusInfo bus, String stopName, DateTime now) {
    if (bus.detailedSchedule.isEmpty) return null;

    DateTime? best;

    // tentukan prefix huruf: Kampus A → "A_"
    String prefix = "";
    if (stopName.contains("A")) prefix = "A_";
    if (stopName.contains("B")) prefix = "B_";
    if (stopName.contains("C")) prefix = "C_";

    for (final trip in bus.detailedSchedule) {
      for (final entry in trip.entries) {
        final key = entry.key;

        // Cocokkan A_arrive, A_depart, dll
        if (key.startsWith(prefix)) {
          final dt = entry.value;

          if (dt.isAfter(now)) {
            if (best == null || dt.isBefore(best)) {
              best = dt;
            }
          }
        }
      }
    }

    return best;
  }

// Hitung waktu tiba di halte keberangkatan DAN tujuan user
  Map<String, String> _calculateArrivalTimesForUser(BusInfo bus,
      DateTime nextDeparture, String userFrom, String userTo, DateTime now) {
    final routeStops = _getRouteStops(bus.routeKey);
    final userFromIndex = routeStops.indexOf(userFrom);
    final userToIndex = routeStops.indexOf(userTo);

    String departureText = "";
    String arrivalText = "";

    if (userFromIndex == -1 || userToIndex == -1) {
      return {'departure': "Menghitung estimasi...", 'arrival': ""};
    }

    // Waktu perjalanan realistis antar halte
    final travelTimes = _getTravelTimesBetweenStops(bus.routeKey);

    // Hitung total waktu dari origin bus ke halte keberangkatan user
    int minutesToFromHalte = 0;
    for (int i = 0; i < userFromIndex; i++) {
      minutesToFromHalte += travelTimes[i];
    }

    // Hitung total waktu dari origin bus ke halte tujuan user
    int minutesToToHalte = 0;
    for (int i = 0; i < userToIndex; i++) {
      minutesToToHalte += travelTimes[i];
    }

    final arrivalAtFrom =
        nextDeparture.add(Duration(minutes: minutesToFromHalte));
    final arrivalAtTo = nextDeparture.add(Duration(minutes: minutesToToHalte));

    final totalMinutesUntilFrom = arrivalAtFrom.difference(now).inMinutes;
    final totalMinutesUntilTo = arrivalAtTo.difference(now).inMinutes;

    // Text keberangkatan
    if (userFrom == bus.originStop) {
      departureText =
          "Bus akan berangkat dari $userFrom pukul ${_formatTime(nextDeparture)} ($totalMinutesUntilFrom menit lagi)";
    } else {
      departureText =
          "Bus berangkat dari ${bus.originStop} pukul ${_formatTime(nextDeparture)}, tiba di $userFrom pukul ${_formatTime(arrivalAtFrom)} (~$totalMinutesUntilFrom menit lagi)";
    }

    // Text tujuan
    arrivalText =
        "Tiba di $userTo pukul ${_formatTime(arrivalAtTo)} (~$totalMinutesUntilTo menit lagi)";

    return {'departure': departureText, 'arrival': arrivalText};
  }

  // Helper untuk mendapatkan waktu perjalanan antar halte (dalam menit)
  List<int> _getTravelTimesBetweenStops(String routeKey) {
    switch (routeKey) {
      case "A-B-A":
        // A -> B: 5 menit, B -> A: 5 menit
        return [5, 5];
      case "B-A-C-B":
        // B -> A: 5 menit, A -> C: 20 menit, C -> B: 20 menit
        return [5, 20, 20];
      case "C-B-A-C":
        // C -> B: 20 menit, B -> A: 5 menit, A -> C: 20 menit
        return [20, 5, 20];
      default:
        return [10]; // fallback
    }
  }

  // Hitung ETA hanya untuk rute yang dipilih user (from → to)
  List<Map<String, dynamic>> _calculateUserRouteETAs(
      BusInfo bus, DateTime now, String userFrom, String userTo) {
    final result = <Map<String, dynamic>>[];

    // Dapatkan urutan halte lengkap dalam rute bus
    final fullRouteStops = _getRouteStops(bus.routeKey);

    if (fullRouteStops.isEmpty || bus.route.isEmpty) return result;

    // Cari index dari dan ke dalam rute bus
    final fromIndex = fullRouteStops.indexOf(userFrom);
    final toIndex = fullRouteStops.indexOf(userTo);

    if (fromIndex == -1 || toIndex == -1) return result;

    // Ambil hanya halte yang relevan (dari → ke)
    List<String> relevantStops;
    if (fromIndex < toIndex) {
      // Perjalanan maju (misalnya B→A→C, ambil dari B sampai C)
      relevantStops = fullRouteStops.sublist(fromIndex, toIndex + 1);
    } else {
      // Perjalanan melingkar (misalnya C→B, lewat A dulu)
      // Ambil dari fromIndex sampai akhir, lalu dari awal sampai toIndex
      relevantStops = [
        ...fullRouteStops.sublist(fromIndex),
        ...fullRouteStops.sublist(0, toIndex + 1)
      ];
    }

    // PATCH: For A-B-A avoid duplicate final A stop in relevantStops (prevents 'Sudah lewat' wrong label)
    if (bus.routeKey == "A-B-A") {
      if (relevantStops.length > 2) {
        relevantStops = relevantStops.sublist(0, 2);
      }
    }

    final totalTripSec = bus.segmentTimings.last;

    for (int i = 0; i < relevantStops.length; i++) {
      final halteName = relevantStops[i];
      final haltePos = halteCoords[halteName];
      if (haltePos == null) continue;

      // Cari point terdekat di rute dengan halte ini
      final closestPoint = _closest(bus.route, haltePos);
      final closestIdx = bus.route.indexOf(closestPoint);

      // Estimasi waktu ke halte ini
      final progressToHalte = closestIdx / (bus.route.length - 1);
      final secondsToHalte =
          (progressToHalte * totalTripSec) - bus.tripElapsedSeconds;

      String etaText;
      bool isPassed = false;

      if (secondsToHalte > 0) {
        final etaMinutes = (secondsToHalte / 60).ceil();
        final arrivalTime = now.add(Duration(seconds: secondsToHalte.toInt()));
        etaText = "Pukul ${_formatTime(arrivalTime)} (~$etaMinutes menit lagi)";
      } else {
        // Halte sudah dilewati — tampilkan jadwal berikutnya (jika ada)
        final next = _getNextScheduleForStop(bus, halteName, now);
        if (next == null) {
          etaText = "Tidak ada jadwal berikutnya";
        } else {
          final minutesUntilNext = next.difference(now).inMinutes;
          etaText =
              "Bus berikutnya: ${_formatTime(next)} (~${minutesUntilNext} menit lagi)";
        }
        isPassed = true;
      }

      result.add({
        'name': halteName,
        'eta': etaText,
        'passed': isPassed,
        'isOrigin': i == 0,
        'isDestination': i == relevantStops.length - 1,
      });
    }

    return result;
  }

  // Helper untuk mendapatkan urutan halte dari routeKey
  List<String> _getRouteStops(String routeKey) {
    switch (routeKey) {
      case "A-B-A":
        return ["Kampus A", "Kampus B", "Kampus A"];
      case "B-A-C-B":
        return ["Kampus B", "Kampus A", "Kampus C", "Kampus B"];
      case "C-B-A-C":
        return ["Kampus C", "Kampus B", "Kampus A", "Kampus C"];
      default:
        return [];
    }
  }

  Widget bottomUI() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
      decoration: const BoxDecoration(
          color: Color(0xFF0D6EFD),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Bus Universitas Airlangga",
              style: TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 4),
          const Text("Operasional 07.00 - 19.10",
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton(
                          value: from,
                          items: halteList
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => from = v!),
                          isExpanded: true,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          final t = from;
                          from = to;
                          to = t;
                        });
                      },
                      icon: const Icon(Icons.swap_vert, color: Colors.blue),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.flag, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton(
                          value: to,
                          items: halteList
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => to = v!),
                          isExpanded: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: buses.map((bus) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                    ),
                    child: Text(bus.id),
                    onPressed: () {
                      setState(() {
                        selectedBus = bus;
                        mapController.move(bus.position, 15.0);
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: fetchRouteSingle,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text("Lihat Rute"),
            ),
          ),
        ],
      ),
    );
  }
}
