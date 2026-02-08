import 'dart:async';
import 'dart:convert';
// REMOVED: import 'dart:html' as html; (This crashes mobile apps)
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart'; // NEW: Mobile way to open links

void main() => runApp(const EatenApp());

/* ================= THEME & CONSTANTS ================= */

class AppColors {
  static const primary = Color(0xFFFF6B6B);
  static const dark = Color(0xFF2D3436);
  static const background = Color(0xFFF7F9FC);
  static const card = Colors.white;
}

class EatenApp extends StatefulWidget {
  const EatenApp({super.key});

  @override
  State<EatenApp> createState() => _EatenAppState();
}

class _EatenAppState extends State<EatenApp> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Eaten',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: AppColors.dark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
          iconTheme: IconThemeData(color: AppColors.dark),
        ),
       cardTheme: CardThemeData(
  color: const Color(0xFF2C2C2C),
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  ),
),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
cardTheme: CardThemeData(
  color: const Color(0xFF2C2C2C),
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  ),
),

      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: HomePage(toggleTheme: () => setState(() => dark = !dark)),
    );
  }
}

/* ================= ANIMATIONS ================= */

class FadeIn extends StatefulWidget {
  final Widget child;
  final int delay;
  const FadeIn({super.key, required this.child, this.delay = 0});

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeOutQuint);

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
        opacity: _anim,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
              .animate(_anim),
          child: widget.child,
        ));
  }
}

/* ================= COMPONENTS ================= */

class RestaurantCard extends StatelessWidget {
  final Map data;
  final VoidCallback onTap;

  const RestaurantCard({super.key, required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    bool isOpen = data['open'];

    // Determine Icon based on type
    IconData typeIcon = Icons.restaurant;
    if (data['type'] == 'cafe') typeIcon = Icons.coffee;
    if (data['type'] == 'bar') typeIcon = Icons.local_bar;
    if (data['type'] == 'fast_food') typeIcon = Icons.fastfood;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    typeIcon,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['name'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            "${(data['dist'] / 1000).toStringAsFixed(1)} km away",
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Direction Symbol
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.directions,
                          color: Colors.blue, size: 18),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isOpen
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isOpen ? "Open" : "Closed",
                        style: TextStyle(
                          color: isOpen ? Colors.green[700] : Colors.red[700],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================= COMPONENTS: FILTER BAR ================= */

class FilterBar extends StatelessWidget {
  final String currentSort;
  final String currentType;
  final Function(String) onSortChanged;
  final Function(String) onTypeChanged;

  const FilterBar(
      {super.key,
      required this.currentSort,
      required this.currentType,
      required this.onSortChanged,
      required this.onTypeChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          // Sort Options
          _buildChip("Nearest", currentSort, onSortChanged),
          const SizedBox(width: 8),
          _buildChip("Farthest", currentSort, onSortChanged),
          const SizedBox(width: 8),
          _buildChip("Best", currentSort, onSortChanged),
          const SizedBox(width: 8),
          Container(width: 1, height: 20, color: Colors.grey[300]), // Divider
          const SizedBox(width: 8),
          // Type Options
          _buildChip("All", currentType, onTypeChanged),
          const SizedBox(width: 8),
          _buildChip("Cafe", currentType, onTypeChanged),
          const SizedBox(width: 8),
          _buildChip("Bar", currentType, onTypeChanged),
          const SizedBox(width: 8),
          _buildChip("Restaurant", currentType, onTypeChanged),
        ],
      ),
    );
  }

  Widget _buildChip(
      String label, String currentGroupValue, Function(String) onTap) {
    bool isSelected = label.toLowerCase() == currentGroupValue.toLowerCase();
    return InkWell(
      onTap: () => onTap(label),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey.shade300),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2))
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

/* ================= HOME ================= */

class HomePage extends StatelessWidget {
  final VoidCallback toggleTheme;
  const HomePage({super.key, required this.toggleTheme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Hungry?",
                          style: TextStyle(
                              fontSize: 32, fontWeight: FontWeight.bold)),
                      Text("Let us help you with it!",
                          style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ],
                  ),
                  IconButton(
                      icon: const Icon(Icons.brightness_6),
                      onPressed: toggleTheme),
                ],
              ),
              const SizedBox(height: 40),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _HomeCard(
                      title: "Near Me",
                      subtitle: "Find all the Eats near you",
                      icon: Icons.my_location,
                      color: Colors.blue.shade400,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const NearMeScreen())),
                    ),
                    const SizedBox(height: 20),
                    _HomeCard(
                      title: "Explore Eats By City",
                      subtitle: "Search for Eats around the world",
                      icon: Icons.map,
                      color: AppColors.primary,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CityPickerScreen())),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HomeCard(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8)),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              bottom: -20,
              child:
                  Icon(icon, size: 120, color: Colors.white.withOpacity(0.2)),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Colors.white, size: 32),
                  const Spacer(),
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  Text(subtitle,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.8), fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================= UTIL ================= */

double dist(LatLng a, LatLng b) => const Distance().as(LengthUnit.Meter, a, b);

bool isOpen(String? hours) {
  if (hours == null || !hours.contains("-")) return false;
  try {
    final now = TimeOfDay.now();
    // Very basic parsing
    final p = hours.split("-");
    final o = p[0].split(":");
    final c = p[1].split(":");
    final open = int.parse(o[0]) * 60 + int.parse(o[1]);
    final close = int.parse(c[0]) * 60 + int.parse(c[1]);
    final cur = now.hour * 60 + now.minute;
    return cur >= open && cur <= close;
  } catch (_) {
    return true; // Default to true if parse fails for better UX
  }
}

// === NEW: Mobile Compatible Map Launcher ===
Future<void> openGoogleMaps(LatLng p) async {
  final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=${p.latitude},${p.longitude}");
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
     debugPrint("Could not launch map");
  }
}

/* ================= MAP COMPONENT ================= */

Widget buildElegantMap(
  LatLng center,
  List<Marker> markers,
  LatLng? user, {
  List<Polygon>? borders,
  MapController? controller,
}) {
  return FlutterMap(
    mapController: controller,
    options: MapOptions(
      initialCenter: center,
      initialZoom: 14,
      interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
    ),
    children: [
      TileLayer(
        urlTemplate:
            "https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png",
        subdomains: const ['a', 'b', 'c', 'd'],
      ),
      if (borders != null) PolygonLayer(polygons: borders),
      MarkerLayer(markers: [
        if (user != null)
          Marker(
            point: user,
            width: 60,
            height: 60,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue, width: 2),
              ),
              child: const Icon(Icons.circle, color: Colors.blue, size: 14),
            ),
          ),
        ...markers,
      ]),
    ],
  );
}

/* ================= LOGIC & FILTER ================= */

class PlaceManager {
  static List<Map> applyFilters(
      List<Map> items, bool openOnly, String sortMethod, String typeFilter) {
    // 1. Filter by Open Status
    List<Map> list = items.where((p) {
      if (openOnly && p["open"] == false) return false;
      return true;
    }).toList();

    // 2. Filter by Type (Category)
    if (typeFilter.toLowerCase() != "all") {
      list = list.where((p) => p["type"] == typeFilter.toLowerCase()).toList();
    }

    // 3. Sorting
    if (sortMethod == "Nearest") {
      list.sort((a, b) => a["dist"].compareTo(b["dist"]));
    }
    if (sortMethod == "Farthest") {
      list.sort((a, b) => b["dist"].compareTo(a["dist"]));
    }

    if (sortMethod == "Best") {
      list.sort((a, b) => a["name"].length.compareTo(b["name"].length));
    }
    if (sortMethod == "Recommended") {
      list.shuffle();
    }

    return list;
  }
}

/* ================= SCREENS ================= */

class NearMeScreen extends StatefulWidget {
  const NearMeScreen({super.key});
  @override
  State<NearMeScreen> createState() => _NearMeScreenState();
}

class _NearMeScreenState extends State<NearMeScreen> {
  LatLng? me;
  List<Map> places = [];
  List<Marker> markers = [];
  bool loading = false;
  bool openOnly = false;
  String? errorMessage; // To show if something goes wrong

  // Filter States
  String sortMethod = "Nearest";
  String typeFilter = "All";

  Future<void> loadNearby() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      // 1. Check Permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw "Location permission denied";
        }
      }

      // 2. Get Position
      final pos = await Geolocator.getCurrentPosition();
      me = LatLng(pos.latitude, pos.longitude);

      // 3. API Query - 20km
      final q = '''
        [out:json];
        (
          node["amenity"="restaurant"](around:20000,${me!.latitude},${me!.longitude});
          node["amenity"="cafe"](around:20000,${me!.latitude},${me!.longitude});
          node["amenity"="bar"](around:20000,${me!.latitude},${me!.longitude});
          node["amenity"="fast_food"](around:20000,${me!.latitude},${me!.longitude});
        );
        out;
      ''';

      final res = await http.post(
        Uri.parse("https://overpass-api.de/api/interpreter"),
        body: {"data": q},
      );

      if (res.statusCode != 200) {
        throw "Failed to connect to map server";
      }

      final data = json.decode(res.body);

      places.clear();
      markers.clear();

      if (data["elements"] == null || data["elements"].isEmpty) {
        setState(() => errorMessage = "No places found within 20km.");
      }

      for (var p in data["elements"]) {
        final point = LatLng(p["lat"], p["lon"]);
        final name = p["tags"]?["name"];

        if (name != null) {
          places.add({
            "name": name,
            "point": point,
            "dist": dist(me!, point),
            "open": isOpen(p["tags"]?["opening_hours"]),
            "type": p["tags"]?["amenity"] ?? "restaurant",
          });

          markers.add(Marker(
            point: point,
            width: 40,
            height: 40,
            child: const Icon(Icons.location_on,
                color: AppColors.primary, size: 40),
          ));
        }
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => errorMessage = e.toString());
    }

    setState(() => loading = false);
  }

  @override
  void initState() {
    super.initState();
    loadNearby();
  }

  @override
  Widget build(BuildContext context) {
    final visible =
        PlaceManager.applyFilters(places, openOnly, sortMethod, typeFilter);
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor:
            isWide ? Colors.transparent : Colors.white.withOpacity(0.95),
        leading: const BackButton(color: Colors.black),
        title: const Text("Nearby Eats"),
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: AppColors.primary),
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          )
        ],
      ),
      body: _buildBody(visible, isWide),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => openOnly = !openOnly),
        backgroundColor: openOnly ? Colors.green : Colors.white,
        child: Icon(Icons.access_time_filled,
            color: openOnly ? Colors.white : Colors.grey),
      ),
    );
  }

  Widget _buildBody(List<Map> visible, bool isWide) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.grey),
            const SizedBox(height: 20),
            Text(errorMessage!, style: const TextStyle(color: Colors.grey)),
            TextButton(onPressed: loadNearby, child: const Text("Try Again"))
          ],
        ),
      );
    }
    if (me == null) {
      return const Center(child: Text("Getting location..."));
    }
    return isWide ? _buildWebLayout(visible) : _buildMobileLayout(visible);
  }

  Widget _buildWebLayout(List<Map> visible) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 80),
                FilterBar(
                  currentSort: sortMethod,
                  currentType: typeFilter,
                  onSortChanged: (v) => setState(() => sortMethod = v),
                  onTypeChanged: (v) => setState(() => typeFilter = v),
                ),
                Expanded(
                  child: visible.isEmpty
                      ? const Center(
                          child: Text("No places match your filter."))
                      : ListView(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text("${visible.length} Places Found",
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold)),
                            ),
                            ...visible.asMap().entries.map((e) => FadeIn(
                                delay: e.key * 30,
                                child: RestaurantCard(
                                    data: e.value,
                                    onTap: () =>
                                        openGoogleMaps(e.value['point'])))),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
        Expanded(flex: 6, child: buildElegantMap(me!, markers, me!)),
      ],
    );
  }

  Widget _buildMobileLayout(List<Map> visible) {
    return Stack(
      children: [
        Positioned.fill(child: buildElegantMap(me!, markers, me!)),
        DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.2,
          maxChildSize: 0.9,
          builder: (ctx, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  FilterBar(
                    currentSort: sortMethod,
                    currentType: typeFilter,
                    onSortChanged: (v) => setState(() => sortMethod = v),
                    onTypeChanged: (v) => setState(() => typeFilter = v),
                  ),
                  Expanded(
                    child: visible.isEmpty
                        ? const Center(
                            child: Text("No places match your filter."))
                        : ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.all(20),
                            itemCount: visible.length,
                            itemBuilder: (context, i) {
                              return FadeIn(
                                  delay: i * 30,
                                  child: RestaurantCard(
                                    data: visible[i],
                                    onTap: () =>
                                        openGoogleMaps(visible[i]["point"]),
                                  ));
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
/* ================= CITY PICKER ================= */

class CityPickerScreen extends StatefulWidget {
  const CityPickerScreen({super.key});
  @override
  State<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends State<CityPickerScreen> {
  final cityCtrl = TextEditingController();
  List<String> suggestions = [];
  Timer? _debounce;

  Future<void> suggestCity(String q) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (q.length < 3) return;
      final url =
          "https://nominatim.openstreetmap.org/search?q=$q&format=json&addressdetails=1&limit=5";
      try {
        final res =
            await http.get(Uri.parse(url), headers: {"User-Agent": "EatenApp"});
        final data = json.decode(res.body);
        setState(() {
          suggestions =
              data.map<String>((e) => e["display_name"].toString()).toList();
        });
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Explore Eats By Places"),
        actions: [
          // HOME BUTTON
          IconButton(
            icon: const Icon(Icons.home, color: AppColors.primary),
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: cityCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: "Enter a city name (e.g. Paris, France)",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: suggestCity,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: suggestions.length,
                itemBuilder: (ctx, i) {
                  return FadeIn(
                    delay: i * 50,
                    child: ListTile(
                      leading:
                          const Icon(Icons.location_city, color: Colors.grey),
                      title: Text(suggestions[i]),
                      onTap: () {
                        String simpleName = suggestions[i].split(",")[0];
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => CityMapScreen(
                                    cityName: simpleName,
                                    fullQuery: suggestions[i])));
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================= CITY MAP RESULT ================= */

class CityMapScreen extends StatefulWidget {
  final String cityName;
  final String fullQuery;
  const CityMapScreen(
      {super.key, required this.cityName, required this.fullQuery});
  @override
  State<CityMapScreen> createState() => _CityMapScreenState();
}

class _CityMapScreenState extends State<CityMapScreen> {
  LatLng? city;
  List<Map> places = [];
  List<Marker> markers = [];
  bool loading = true;

  // Filters
  String sortMethod = "Nearest";
  String typeFilter = "All";

  @override
  void initState() {
    super.initState();
    loadCityAndPlaces();
  }

  Future<void> loadCityAndPlaces() async {
    // 1. Get City Center
    final locUrl =
        "https://nominatim.openstreetmap.org/search?q=${widget.fullQuery}&format=json&limit=1";
    final locRes =
        await http.get(Uri.parse(locUrl), headers: {"User-Agent": "EatenApp"});
    final locData = json.decode(locRes.body);

    if (locData.isNotEmpty) {
      city = LatLng(
          double.parse(locData[0]["lat"]), double.parse(locData[0]["lon"]));
    } else {
      return;
    }

    // 2. Get Restaurants, Cafes, Bars
    final q = '''
      [out:json];
      (
        node["amenity"="restaurant"](around:5000,${city!.latitude},${city!.longitude});
        node["amenity"="cafe"](around:5000,${city!.latitude},${city!.longitude});
        node["amenity"="bar"](around:5000,${city!.latitude},${city!.longitude});
      );
      out;
    ''';

    final res = await http.post(
        Uri.parse("https://overpass-api.de/api/interpreter"),
        body: {"data": q});
    final data = json.decode(res.body);

    for (var p in data["elements"]) {
      final point = LatLng(p["lat"], p["lon"]);
      final name = p["tags"]?["name"];
      if (name != null) {
        places.add({
          "name": name,
          "point": point,
          "dist": dist(city!, point),
          "open": isOpen(p["tags"]?["opening_hours"]),
          "type": p["tags"]?["amenity"] ?? "restaurant",
        });
        markers.add(Marker(
          point: point,
          width: 30,
          height: 30,
          child: const Icon(Icons.location_on, color: AppColors.primary),
        ));
      }
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Apply Filters
    final visible =
        PlaceManager.applyFilters(places, false, sortMethod, typeFilter);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.9),
        title: Text(widget.cityName),
        leading: const BackButton(color: Colors.black),
        actions: [
          // HOME BUTTON
          IconButton(
            icon: const Icon(Icons.home, color: AppColors.primary),
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          )
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: buildElegantMap(city!, markers, null)),
          DraggableScrollableSheet(
            initialChildSize: 0.5,
            minChildSize: 0.2,
            maxChildSize: 0.9,
            builder: (ctx, scroll) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10))),

                    // Filter Bar
                    FilterBar(
                      currentSort: sortMethod,
                      currentType: typeFilter,
                      onSortChanged: (v) => setState(() => sortMethod = v),
                      onTypeChanged: (v) => setState(() => typeFilter = v),
                    ),

                    Expanded(
                      child: ListView.separated(
                        controller: scroll,
                        padding: const EdgeInsets.all(20),
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) => RestaurantCard(
                          data: visible[i],
                          onTap: () => openGoogleMaps(visible[i]['point']),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          )
        ],
      ),
    );
  }
}
