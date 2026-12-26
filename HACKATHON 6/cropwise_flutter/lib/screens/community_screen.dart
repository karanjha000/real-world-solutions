import 'package:flutter/material.dart';

class CommunityPost {
  final String authorName;
  final String authorVillage;
  final String title;
  final String content;
  final String cropTag;
  int likes;
  final bool pinned;
  final String createdAt;
  bool liked;

  CommunityPost({
    required this.authorName,
    required this.authorVillage,
    required this.title,
    required this.content,
    required this.cropTag,
    this.likes = 0,
    this.pinned = false,
    required this.createdAt,
    this.liked = false,
  });

  CommunityPost copyWith({int? likes, bool? liked}) {
    return CommunityPost(
      authorName: authorName,
      authorVillage: authorVillage,
      title: title,
      content: content,
      cropTag: cropTag,
      likes: likes ?? this.likes,
      pinned: pinned,
      createdAt: createdAt,
      liked: liked ?? this.liked,
    );
  }
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final List<CommunityPost> _posts = [
    CommunityPost(authorName: 'Ramesh Kumar', authorVillage: 'Gwalior', title: 'Wheat yield tips for Rabi season', content: 'I increased my wheat yield by 20% last season by applying zinc sulphate at the crown root initiation stage. Highly recommend!', cropTag: 'Wheat', likes: 24, pinned: true, createdAt: '2026-01-10'),
    CommunityPost(authorName: 'Sunita Devi', authorVillage: 'Indore', title: 'Soybean pest management — natural approach', content: 'Used neem oil spray every 15 days. Great results against aphids without chemical pesticides.', cropTag: 'Soybean', likes: 18, pinned: true, createdAt: '2026-01-08'),
    CommunityPost(authorName: 'Mohan Lal', authorVillage: 'Bhopal', title: 'Best mandi for chickpea in MP', content: 'Indore mandi gives 3-5% better rates for chickpea compared to Bhopal. Transport cost is worth it.', cropTag: 'Chickpea', likes: 31, pinned: false, createdAt: '2026-01-12'),
    CommunityPost(authorName: 'Kavita Sharma', authorVillage: 'Gwalior', title: 'Mustard drip irrigation results', content: 'Tried drip for 1 acre of mustard. Water usage down 40%, yield up 15%. ROI in 1 season.', cropTag: 'Mustard', likes: 42, pinned: true, createdAt: '2026-01-05'),
    CommunityPost(authorName: 'Arjun Singh', authorVillage: 'Khandwa', title: 'Cotton picking labor coordination', content: 'Coordinated with 5 neighboring farms for shared labor during picking season. Reduced costs by 25%.', cropTag: 'Cotton', likes: 15, pinned: false, createdAt: '2026-01-14'),
    CommunityPost(authorName: 'Priya Patel', authorVillage: 'Nashik', title: 'Onion storage tips for better prices', content: 'Proper curing before storage doubled my storage life. Got double the price in March vs January.', cropTag: 'Onion', likes: 27, pinned: false, createdAt: '2026-01-11'),
    CommunityPost(authorName: 'Dinesh Yadav', authorVillage: 'Agra', title: 'Potato seed selection guide', content: 'Always buy certified seeds from authorized dealers. Saved me from a devastating viral infection last year.', cropTag: 'Potato', likes: 19, pinned: false, createdAt: '2026-01-09'),
    CommunityPost(authorName: 'Geeta Bai', authorVillage: 'Gwalior', title: 'Sugarcane variety recommendation', content: 'Co 86032 has given consistent yields of 350+ quintal/acre in our area. Disease resistant too.', cropTag: 'Sugarcane', likes: 33, pinned: true, createdAt: '2026-01-07'),
    CommunityPost(authorName: 'Vijay Singh', authorVillage: 'Indore', title: 'Kharif planning for 2026', content: 'Based on weather forecasts, planning soybean this season. Shared my full field preparation plan.', cropTag: 'Soybean', likes: 12, pinned: false, createdAt: '2026-01-15'),
    CommunityPost(authorName: 'Meera Kushwah', authorVillage: 'Bhopal', title: 'Rice nursery management tips', content: 'Key is to maintain proper water level (2-3cm) and use recommended seed rate of 20kg/acre.', cropTag: 'Rice', likes: 21, pinned: false, createdAt: '2026-01-13'),
  ];
  String? _selectedCropTag;
  final List<String> _cropTags = ['Wheat', 'Soybean', 'Chickpea', 'Mustard', 'Cotton', 'Onion', 'Potato', 'Sugarcane', 'Rice'];

  List<CommunityPost> get filtered {
    return _selectedCropTag == null
        ? _posts
        : _posts.where((p) => p.cropTag == _selectedCropTag).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Farmer Community'), elevation: 0),
      body: Column(children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            Expanded(child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                const Icon(Icons.search, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(child: TextField(decoration: const InputDecoration(hintText: 'Search posts...', border: InputBorder.none, isDense: true), onChanged: (v) {})),
              ]),
            )),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: _selectedCropTag,
              hint: const Text('Crop', style: TextStyle(fontSize: 12)),
              underline: Container(),
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                ..._cropTags.map((c) => DropdownMenuItem(value: c, child: Text(c))),
              ],
              onChanged: (v) => setState(() => _selectedCropTag = v),
            ),
          ]),
        ),
        if (_cropTags.isNotEmpty) SizedBox(
          height: 40,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: _cropTags.length,
            itemBuilder: (context, i) {
              final tag = _cropTags[i];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(tag, style: TextStyle(fontSize: 11)),
                  selected: _selectedCropTag == tag,
                  onSelected: (v) => setState(() => _selectedCropTag = v ? tag : null),
                  selectedColor: const Color(0xFF2E7D32),
                  labelStyle: TextStyle(color: _selectedCropTag == tag ? Colors.white : null),
                ),
              );
            },
          ),
        ),
        Expanded(child: filtered.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('No posts found', style: TextStyle(color: Colors.grey[600]))))
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final post = filtered[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          CircleAvatar(radius: 16, backgroundColor: const Color(0xFFE8F5E9), child: Text(post.authorName[0], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)))),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                            Text('${post.authorVillage} · ${post.createdAt}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                          ])),
                          if (post.pinned) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12)), child: const Text('PINNED', style: TextStyle(color: Color(0xFFFF8F00), fontSize: 10, fontWeight: FontWeight.bold))),
                        ]),
                        const SizedBox(height: 10),
                        Chip(label: Text(post.cropTag), labelStyle: const TextStyle(fontSize: 11), visualDensity: VisualDensity.compact, backgroundColor: const Color(0xFFE8F5E9)),
                        const SizedBox(height: 8),
                        Text(post.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text(post.content, style: TextStyle(color: Colors.grey[700], fontSize: 13), maxLines: 3, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 10),
                        Row(children: [
                          InkWell(onTap: () { setState(() { final newLiked = !post.liked; post.liked = newLiked; post.likes = newLiked ? post.likes + 1 : (post.likes - 1).clamp(0, 99999); }); }, borderRadius: BorderRadius.circular(20), child: Row(children: [Icon(post.liked ? Icons.favorite : Icons.favorite_border, size: 18, color: post.liked ? Colors.red : Colors.grey[600]), const SizedBox(width: 4), Text('${post.likes}', style: TextStyle(color: Colors.grey[700], fontSize: 13))])),
                          const SizedBox(width: 20),
                          Icon(Icons.comment_outlined, size: 18, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text('Reply', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                          const Spacer(),
                          Icon(Icons.share_outlined, size: 18, color: Colors.grey[600]),
                        ]),
                      ]),
                    ),
                  );
                },
              )),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreatePostDialog,
        backgroundColor: const Color(0xFF2E7D32),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Post', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _showCreatePostDialog() {
    final nameCtrl = TextEditingController();
    final villageCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    final cropCtrl = TextEditingController();

    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('New Community Post'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Your Name')),
        const SizedBox(height: 8),
        TextField(controller: villageCtrl, decoration: const InputDecoration(labelText: 'Village / City')),
        const SizedBox(height: 8),
        TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
        const SizedBox(height: 8),
        TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: 'Content'), maxLines: 3),
        const SizedBox(height: 8),
        TextField(controller: cropCtrl, decoration: const InputDecoration(labelText: 'Crop Tag (e.g., Wheat)')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ElevatedButton(onPressed: () {
          if (nameCtrl.text.isNotEmpty && titleCtrl.text.isNotEmpty) {
            setState(() {
              _posts.insert(0, CommunityPost(
                authorName: nameCtrl.text,
                authorVillage: villageCtrl.text,
                title: titleCtrl.text,
                content: contentCtrl.text,
                cropTag: cropCtrl.text.isEmpty ? 'General' : cropCtrl.text,
                likes: 0,
                createdAt: 'Just now',
              ));
            });
            Navigator.pop(ctx);
          }
        }, child: const Text('Post')),
      ],
    ));
  }
}
