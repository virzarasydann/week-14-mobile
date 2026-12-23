import 'package:flutter/material.dart';
import 'package:praktikum_map_osm/location.dart';
import 'package:praktikum_map_osm/map_page.dart';

class ListPage extends StatefulWidget {
  const new({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  List<CustomLocation> savedLocations = [];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: savedLocations.isEmpty
          ? Center(child: Text("Belum ada alamat"))
          : ListView.builder(
              itemCount: savedLocations.length,
              itemBuilder: (context, index) {
                final customLocation = savedLocations[index];
                return ListTile(
                  title: Text(customLocation.alamat),
                  subtitle: Text(
                    "Lat: ${customLocation.lat}; Long: ${customLocation.lng}",
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final CustomLocation alamat = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MapPage(savedLocation: savedLocations),
            ),
          );

          if (alamat != null) {
            setState(() {
              savedLocations.add(alamat);
            });
          }
        },
      ),
    );
  }
}
