import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'src/providers/weather_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WeatherProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Weather App',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
        home: const WeatherHomePage(),
      ),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<WeatherProvider>().loadLastCached();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<WeatherProvider>();

    const bgColor = Color(0xFF132232);
    const cardColor = Color(0xFF233345);
    const textColor = Colors.white;

    return Scaffold(
      backgroundColor: bgColor,

      appBar: AppBar(
        backgroundColor: bgColor,
        title: const Text(
          'Weather Pulse',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor,
            letterSpacing: 1.2,
          ),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          _controller.clear();
          await prov.reset();
        },

        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            /// SEARCH BAR
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: textColor),
                    onChanged: (_) {
                      if (prov.error != null) {
                        prov.clearError();
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'City name',
                      labelStyle: const TextStyle(color: textColor),
                      filled: true,
                      fillColor: cardColor,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white),
                      ),
                    ),
                    onSubmitted: (v) => prov.search(v.trim()),
                  ),
                ),
                const SizedBox(width: 8),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cardColor,
                    foregroundColor: textColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: prov.isLoading
                      ? null
                      : () => prov.search(_controller.text.trim()),
                  child: const Text('Search'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// RECENT SEARCHES
           if (prov.recentSearches.isNotEmpty) ...[
  const Text(
    "Recent Searches",
    style: TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  ),
  const SizedBox(height: 8),
  SizedBox(
    height: 45,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: prov.recentSearches.map((c) {
        return Container(
          margin: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () async {
              _controller.text = c;
              FocusScope.of(context).unfocus();
              await prov.fetchWeather(c);
            },
            child: Chip(
              backgroundColor: cardColor,
              label: Text(
                c,
                style: const TextStyle(color: textColor),
              ),
            ),
          ),
        );
      }).toList(),
    ),
  ),
],

            const SizedBox(height: 12),

            /// LOADING
            if (prov.isLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),

            /// ERROR 
            if (prov.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  prov.error!,
                  style: const TextStyle(color: Colors.white),
                ),
              ),

            /// WEATHER CARD
            if (prov.weather != null)
              Card(
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        prov.weather!.cityName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Temperature: ${prov.weather!.temperature} °C',
                        style: const TextStyle(color: textColor),
                      ),
                      Text(
                        'Condition: ${prov.weather!.condition}',
                        style: const TextStyle(color: textColor),
                      ),
                      Text(
                        'Humidity: ${prov.weather!.humidity}%',
                        style: const TextStyle(color: textColor),
                      ),
                      Text(
                        'Wind Speed: ${prov.weather!.windSpeed} m/s',
                        style: const TextStyle(color: textColor),
                      ),
                    ],
                  ),
                ),
              )

            /// DEFAULT STATE
            else
              const Card(
                color: Color(0xFF233345),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    "Find the city weather",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 20),

          ],
        ),
      ),
    );
  }
}