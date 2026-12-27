import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MaterialApp(home: HavaEkrani()));

// İstanbul için anlık durum ve 24 saatlik tahmin
Future<Map<String, dynamic>> havaGetir() async {
  final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '41.0082',
    'longitude': '28.9784',
    'current': 'temperature_2m,wind_speed_10m',
    'hourly': 'temperature_2m,precipitation_probability',
    'forecast_hours': '24',
    'timezone': 'Europe/Istanbul',
  });
  final cevap = await http.get(url).timeout(const Duration(seconds: 15));
  if (cevap.statusCode != 200) {
    throw Exception('Sunucu hatası: ${cevap.statusCode}');
  }
  return jsonDecode(cevap.body) as Map<String, dynamic>;
}

class HavaEkrani extends StatefulWidget {
  const HavaEkrani({super.key});

  @override
  State<HavaEkrani> createState() => _HavaEkraniState();
}

class _HavaEkraniState extends State<HavaEkrani> {
  late Future<Map<String, dynamic>> _veri = havaGetir();

  void _yenile() {
    setState(() {
      _veri = havaGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İstanbul Hava Durumu'),
        actions: [
          IconButton(onPressed: _yenile, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _veri,
        builder: (context, sonuc) {
          if (sonuc.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (sonuc.hasError) {
            return Center(child: Text('Veri alınamadı: ${sonuc.error}'));
          }

          final anlik = sonuc.data!['current'];
          final saatlik = sonuc.data!['hourly'];
          final saatler = saatlik['time'] as List;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  '${anlik['temperature_2m']} °C\n'
                  'Rüzgâr: ${anlik['wind_speed_10m']} km/sa',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: saatler.length,
                  itemBuilder: (context, i) => ListTile(
                    leading: Text((saatler[i] as String).substring(11)),
                    title: Text('${saatlik['temperature_2m'][i]} °C'),
                    trailing: Text(
                      'Yağış %${saatlik['precipitation_probability'][i]}',
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
