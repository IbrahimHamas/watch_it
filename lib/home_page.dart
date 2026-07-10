/*import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:watch_it/noInternetConnection.dart';
import 'package:watch_it/videoItem.dart';
import 'package:watch_it/videos.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool? hasInternet;

  @override
  void initState() {
    checkInternet();
    super.initState();
  }

  Future<void> checkInternet() async {
    final result = await InternetConnection().hasInternetAccess;

    setState(() {
      hasInternet = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (hasInternet == null) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "WatchIt",
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: Icon(Icons.notifications),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: Icon(Icons.search),
          ),
        ],
      ),
      body: hasInternet == true
          ? ListView.builder(
              itemCount: videosList.length,
              itemBuilder: (context, index) {
                final video = videosList[index];

                return InkWell(
                  onTap: () async {
                    await checkInternet();
                    if (hasInternet == false) {
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            margin: EdgeInsets.all(15),
                            backgroundColor: Colors.red,
                            content: Text(
                              "No Internet Connection",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      setState(() {
                        hasInternet = true;
                      });
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VideoPlayerPage(
                          videoId: video["id"],
                          title: video["title"],
                        ),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.network(
                              //عرض صورة الفيديو من اليوتيوب
                              "https://img.youtube.com/vi/${video["id"]}/0.jpg",
                              width: double.infinity,
                              height: 220,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: double.infinity,
                                  height: 220,
                                  color: Colors.grey.shade300,
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.broken_image,
                                        size: 60,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 8),
                                      Text("Unable to load image"),
                                    ],
                                  ),
                                );
                              },
                            ),

                            const CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.red,
                              child: Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            video["title"],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          : NoInternetConnectionPage(
              onPressed: () {
                setState(() {
                  hasInternet = null;
                });
                checkInternet();
              },
            ),
    );
  }
}
*/
import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:watch_it/noInternetConnection.dart';
import 'package:watch_it/videoItem.dart';
import 'package:watch_it/videos.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool? hasInternet;

  // للتحكم في ظهور مربع البحث
  bool isSearching = false;

  // Controller الخاص بالبحث
  final TextEditingController searchController = TextEditingController();

  // القائمة التي سيتم عرضها
  List<Map<String, dynamic>> filteredVideos = [];

  @override
  void initState() {
    super.initState();

    // في البداية اعرض جميع الفيديوهات
    filteredVideos = List.from(videosList);

    checkInternet();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> checkInternet() async {
    final result = await InternetConnection().hasInternetAccess;

    setState(() {
      hasInternet = result;
    });
  }

  // البحث
  void searchVideo(String value) {
    setState(() {
      filteredVideos = videosList.where((video) {
        return video["title"].toString().toLowerCase().contains(
          value.toLowerCase(),
        );
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (hasInternet == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,

        title: isSearching
            ? TextField(
                controller: searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: "Search...",
                  border: InputBorder.none,
                ),
                onChanged: searchVideo,
              )
            : const Text(
                "WatchIt",
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),

        leading: isSearching
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    isSearching = false;
                    searchController.clear();
                    filteredVideos = List.from(videosList);
                  });
                },
              )
            : const Icon(Icons.notifications),

        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchController.clear();
                  filteredVideos = List.from(videosList);
                } else {
                  isSearching = true;
                }
              });
            },
          ),
        ],
      ),

      body: hasInternet == true
          ? filteredVideos.isEmpty
                ? const Center(
                    child: Text(
                      "No videos found",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredVideos.length,
                    itemBuilder: (context, index) {
                      final video = filteredVideos[index];

                      return InkWell(
                        onTap: () async {
                          await checkInternet();

                          if (hasInternet == false) {
                            ScaffoldMessenger.of(context)
                              ..clearSnackBars()
                              ..showSnackBar(
                                const SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  margin: EdgeInsets.all(15),
                                  backgroundColor: Colors.red,
                                  content: Text(
                                    "No Internet Connection",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );

                            setState(() {
                              hasInternet = true;
                            });

                            return;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VideoPlayerPage(
                                videoId: video["id"],
                                title: video["title"],
                              ),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Image.network(
                                    "https://img.youtube.com/vi/${video["id"]}/0.jpg",
                                    width: double.infinity,
                                    height: 220,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: double.infinity,
                                        height: 220,
                                        color: Colors.grey.shade300,
                                        child: const Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.broken_image,
                                              size: 60,
                                              color: Colors.grey,
                                            ),
                                            SizedBox(height: 8),
                                            Text("Unable to load image"),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  const CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Colors.red,
                                    child: Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  video["title"],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
          : NoInternetConnectionPage(
              onPressed: () {
                setState(() {
                  hasInternet = null;
                });

                checkInternet();
              },
            ),
    );
  }
}
