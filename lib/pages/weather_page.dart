import 'package:weather/widget/card_widget_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _searchController = TextEditingController();
  Weather? _weather;

  @override
  void initState() {
    super.initState();
    _fetchWeather('Bogor');
  }

  Future<void> _fetchWeather(String cityName) async {
    try {
      final weather = await _weatherService.getWeather(cityName);
      if (mounted) {
        setState(() {
          _weather = weather;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load weather: $e')),
        );
      }
    }
  }

  String _getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) return 'assets/icon/storm.json';
    
    switch (mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'assets/icon/cloudy.json';
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'assets/icon/rainy.json';
      case 'thunderstorm':
        return 'assets/icon/storm.json';
      case 'clear':
        return 'assets/icon/sunny.json';
      case 'snow':
        return 'assets/icon/snowy.json';
      default:
        return 'assets/icon/sunny.json';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        _fetchWeather(value);
                      }
                    },
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.search, color: Colors.blue),
                        onPressed: () {
                          if (_searchController.text.isNotEmpty) {
                            _fetchWeather(_searchController.text);
                          }
                        },
                      ),
                      hintText: "Input Location...",
                      hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                SizedBox(height: 50),

                _weather == null
                    ? SizedBox(height: 400, child: Center(child: CircularProgressIndicator()))
                    : Column(
                            children: [
                              //Nama Kota
                              Text(
                                _weather!.cityName,
                                style: GoogleFonts.poppins(
                                  fontSize: 35,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  wordSpacing: 0.25,
                                ),
                              ),
                              SizedBox(height: 20),

                              //Animasi cuaca dan temperature
                              SizedBox(
                                height: 220,
                                width: 220,
                                child: Lottie.asset(
                                  _getWeatherAnimation(_weather!.mainCondition),
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                "${(_weather!.temperature - 273.15).toStringAsFixed(1)}°C",
                                style: GoogleFonts.poppins(
                                  fontSize: 60,
                                  fontWeight: FontWeight.w600,
                                  wordSpacing: 0.3,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                _weather!.mainCondition,
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 30),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  InfoCard(
                                    icon: Icons.water_drop,
                                    iconColor: Colors.blue,
                                    value: "${_weather!.humidity}%",
                                    label: "Humidity",
                                    valueSize: 16,
                                    lebelSize: 16,
                                  ),
                                  InfoCard(
                                    icon: Icons.air,
                                    iconColor: Colors.green,
                                    value: "${_weather!.windSpeed} m/s",
                                    label: "Wind",
                                    valueSize: 16,
                                    lebelSize: 16,
                                  ),
                                  InfoCard(
                                    icon: Icons.thermostat,
                                    iconColor: Colors.red,
                                    value: "${(_weather!.feelsLike - 273.15).toStringAsFixed(1)}°C",
                                    label: "Feels Like",
                                    valueSize: 16,
                                    lebelSize: 16,
                                  ),
                                ],
                              ),
                            ],
                          ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}