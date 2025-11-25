import 'dart:async';
import 'dart:ui' show ImageFilter, FontFeature;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:world_clock/models/weather.dart';
import 'package:world_clock/services/weather_service.dart';

class CityInfo {
  final String name;
  final String tzLocation;
  final String emoji;
  final String imagePath;
  final double latitude;
  final double longitude;

  const CityInfo({
    required this.name,
    required this.tzLocation,
    required this.emoji,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
  });
}

// Weather model and service extracted to `lib/models/weather.dart` and
// `lib/services/weather_service.dart` to keep `main.dart` focused on UI.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones(); // real timezone database
  runApp(const WorldClockApp());
}

class WorldClockApp extends StatelessWidget {
  const WorldClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'World Clock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'SF Pro Text',
        primaryColor: Colors.amber,
        useMaterial3: true,
      ),
      home: const WorldClockHome(),
    );
  }
}

class WorldClockHome extends StatefulWidget {
  const WorldClockHome({super.key});

  @override
  State<WorldClockHome> createState() => _WorldClockHomeState();
}

class _WorldClockHomeState extends State<WorldClockHome> {
  // bottom navigation: 0 = swipe cards, 1 = list view
  int _bottomIndex = 0;

  // page controller for swipeable cards
  late PageController _pageController;
  int _currentPage = 0;

  // timer + time strings for each city
  late Timer _timer;
  late Timer _weatherTimer;
  final Map<String, String> _cityTimes = {};
  final Map<String, Weather?> _cityWeather = {};

  final List<CityInfo> _cities = const [
    CityInfo(name: 'London', tzLocation: 'Europe/London', emoji: '🇬🇧', imagePath: 'assets/cities/london.jpg', latitude: 51.5074, longitude: -0.1278),
    CityInfo(name: 'New York', tzLocation: 'America/New_York', emoji: '🇺🇸', imagePath: 'assets/cities/new-york.jpg', latitude: 40.7128, longitude: -74.0060),
    CityInfo(name: 'Tokyo', tzLocation: 'Asia/Tokyo', emoji: '🇯🇵', imagePath: 'assets/cities/Tokyo.jpg', latitude: 35.6762, longitude: 139.6503),
    CityInfo(name: 'Lagos', tzLocation: 'Africa/Lagos', emoji: '🇳🇬', imagePath: 'assets/cities/Lagos.jpg', latitude: 6.5244, longitude: 3.3792),
    CityInfo(name: 'Dubai', tzLocation: 'Asia/Dubai', emoji: '🇦🇪', imagePath: 'assets/cities/Dubai.jpg', latitude: 25.2048, longitude: 55.2708),
    CityInfo(name: 'Paris', tzLocation: 'Europe/Paris', emoji: '🇫🇷', imagePath: 'assets/cities/Paris.jpg', latitude: 48.8566, longitude: 2.3522),
    CityInfo(name: 'Sydney', tzLocation: 'Australia/Sydney', emoji: '🇦🇺', imagePath: 'assets/cities/Sydney.jpg', latitude: -33.8688, longitude: 151.2093),
    CityInfo(name: 'Berlin', tzLocation: 'Europe/Berlin', emoji: '🇩🇪', imagePath: 'assets/cities/Berlin.jpg', latitude: 52.5200, longitude: 13.4050),
    CityInfo(name: 'Singapore', tzLocation: 'Asia/Singapore', emoji: '🇸🇬', imagePath: 'assets/cities/Singapore.jpg', latitude: 1.3521, longitude: 103.8198),
    CityInfo(name: 'Mumbai', tzLocation: 'Asia/Kolkata', emoji: '🇮🇳', imagePath: 'assets/cities/Mumbai.jpg', latitude: 19.0760, longitude: 72.8777),
    CityInfo(name: 'São Paulo', tzLocation: 'America/Sao_Paulo', emoji: '🇧🇷', imagePath: 'assets/cities/Sau_Paulo.jpg', latitude: -23.5505, longitude: -46.6333),
    CityInfo(name: 'Moscow', tzLocation: 'Europe/Moscow', emoji: '🇷🇺', imagePath: 'assets/cities/Moscow.jpg', latitude: 55.7558, longitude: 37.6173),
    CityInfo(name: 'Hong Kong', tzLocation: 'Asia/Hong_Kong', emoji: '🇭🇰', imagePath: 'assets/cities/Hong_Kong.jpg', latitude: 22.3193, longitude: 114.1694),
    CityInfo(name: 'Toronto', tzLocation: 'America/Toronto', emoji: '🇨🇦', imagePath: 'assets/cities/Toronto.jpg', latitude: 43.6532, longitude: -79.3832),
    CityInfo(name: 'Bangkok', tzLocation: 'Asia/Bangkok', emoji: '🇹🇭', imagePath: 'assets/cities/Bangkok.jpg', latitude: 13.7563, longitude: 100.5018),
    CityInfo(name: 'Abuja', tzLocation: 'Africa/Lagos', emoji: '🇳🇬', imagePath: 'assets/cities/Abuja.jpg', latitude: 9.0765, longitude: 7.3986),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _updateAllTimes();
    _fetchAllWeather();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateAllTimes());
    _weatherTimer = Timer.periodic(const Duration(minutes: 10), (_) => _fetchAllWeather());
  }

  Future<void> _fetchAllWeather() async {
    final Map<String, Weather?> nextWeather = {};
    for (final city in _cities) {
      final weather = await WeatherService.fetchWeather(city.latitude, city.longitude);
      nextWeather[city.name] = weather;
    }
    setState(() {
      _cityWeather.clear();
      _cityWeather.addAll(nextWeather);
    });
  }

  void _updateAllTimes() {
    final Map<String, String> nextTimes = {};
    for (final city in _cities) {
      final location = tz.getLocation(city.tzLocation);
      final now = tz.TZDateTime.now(location);
      nextTimes[city.name] = DateFormat('hh:mm:ss a').format(now);
    }
    setState(() {
      _cityTimes.clear();
      _cityTimes.addAll(nextTimes);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _weatherTimer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  CityInfo get _currentCity => _cities[_currentPage.clamp(0, _cities.length - 1)];

  IconData _weatherIcon(String condition) {
    final c = condition.toLowerCase();
    if (c.contains('clear')) return Icons.wb_sunny;
    if (c.contains('cloud')) return Icons.cloud;
    if (c.contains('rain') || c.contains('drizzle')) return Icons.grain;
    if (c.contains('snow')) return Icons.ac_unit;
    if (c.contains('storm') || c.contains('thunder')) return Icons.flash_on;
    if (c.contains('fog') || c.contains('mist')) return Icons.blur_on;
    return Icons.wb_sunny;
  }

  @override
  Widget build(BuildContext context) {
    final currentCity = _currentCity;

    return Scaffold(
      body: Stack(
        children: [
          // Animated background image based on current city
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            child: Container(
              // Use the page index as the key so AnimatedSwitcher never
              // creates two children with the same key during transitions.
              key: ValueKey<int>(_currentPage),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(currentCity.imagePath),
                  fit: BoxFit.cover,
                  // Lessen the darkening so background is more visible
                  colorFilter: ColorFilter.mode(
                    Colors.black.withAlpha((0.16 * 255).round()),
                    BlendMode.darken,
                  ),
                ),
              ),
            ),
          ),
          // Dark gradient overlay
          // Subtle top->bottom vignette instead of heavy overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x88000000), Color(0x22000000)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Content
          SafeArea(
            child: _bottomIndex == 0 ? _buildSwipeView() : _buildListView(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomIndex,
        onTap: (index) => setState(() => _bottomIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time),
            label: 'Clock',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'All Cities',
          ),
        ],
      ),
    );
  }

  /// ----------------------------------------------------------
  ///  Tab 1: Swipeable full-screen city cards
  /// ----------------------------------------------------------
  Widget _buildSwipeView() {
    return Column(
      children: [
        const SizedBox(height: 16),
        const Text(
          'World Clock',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _cities.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final city = _cities[index];
              final time = _cityTimes[city.name] ?? '--:--:--';
              return _buildCityCard(city, time, isFocused: index == _currentPage);
            },
          ),
        ),
      ],
    );
  }

  /// ----------------------------------------------------------
  ///  Tab 2: List of all clocks
  /// ----------------------------------------------------------
  Widget _buildListView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'All Cities',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _cities.length,
            separatorBuilder: (context, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final city = _cities[index];
              final time = _cityTimes[city.name] ?? '--:--:--';
              return InkWell(
                onTap: () {
                  // Switch to the Clock tab and move the PageView to the
                  // tapped city's page so the user can view the full card.
                  setState(() {
                    _bottomIndex = 0;
                    _currentPage = index;
                  });

                  // The PageController may not yet be attached to the PageView
                  // (the Clock tab could be building). If it has clients, we
                  // animate immediately; otherwise schedule the animation for
                  // the next frame when the PageView will be available.
                  if (_pageController.hasClients) {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_pageController.hasClients) {
                        _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      }
                    });
                  }
                },
                child: _buildCityRow(city, time),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Fullscreen card for swipe view
  Widget _buildCityCard(CityInfo city, String time, {required bool isFocused}) {
    final weather = _cityWeather[city.name];
    final dateStr = DateFormat('EEEE, MMM d').format(tz.TZDateTime.now(tz.getLocation(city.tzLocation)));
    return AnimatedScale(
      scale: isFocused ? 1.0 : 0.96,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            // Reduce blur so background remains more visible behind the card
            filter: ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                // More translucent card so background shows through
                color: Colors.white.withAlpha((0.04 * 255).round()),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withAlpha((0.08 * 255).round())),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.18 * 255).round()),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(city.emoji, style: const TextStyle(fontSize: 38)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(city.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(dateStr, style: TextStyle(color: Colors.white.withAlpha((0.82 * 255).round()), fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w700,
                      color: Colors.amber.shade200,
                      shadows: [Shadow(color: Colors.amber.shade400.withAlpha((0.6 * 255).round()), blurRadius: 18)],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (weather != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_weatherIcon(weather.condition), color: Colors.white.withAlpha((0.9 * 255).round())),
                        const SizedBox(width: 8),
                        Text(weather.condition, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 12),
                        Text('${weather.temperature.toStringAsFixed(1)}°C', style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 12),
                        Text('Humidity: ${weather.humidity}%', style: const TextStyle(fontSize: 14, color: Colors.white70)),
                      ],
                    )
                  else
                    const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Row-style card for list view
  Widget _buildCityRow(CityInfo city, String time) {
    final weather = _cityWeather[city.name];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.03 * 255).round()),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withAlpha((0.06 * 255).round())),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: AssetImage(city.imagePath),
            backgroundColor: Colors.black26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(city.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    if (weather != null) Icon(_weatherIcon(weather.condition), size: 16, color: Colors.white70),
                  ],
                ),
                const SizedBox(height: 6),
                Text(time, style: const TextStyle(fontSize: 16, fontFeatures: [FontFeature.tabularFigures()])),
              ],
            ),
          ),
          if (weather != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${weather.temperature.toStringAsFixed(1)}°C', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 6),
                Text('H ${weather.humidity}%', style: const TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
        ],
      ),
    );
  }
}
