import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/note.dart';
import 'add_edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final storage = StorageService();
  List<Note> notes = [];
  List<Note> filteredNotes = [];
  final searchCtrl = TextEditingController();
  bool isSearching = false;
  String sortOption = 'date';

  @override void initState() { super.initState(); _loadNotes(); }

  Future<void> _loadNotes() async {
    final list = await storage.getNotes();
    setState(() {
      notes = list;
      filteredNotes = list;
      _applyFilters();
    });
  }

  void _applyFilters() {
    filteredNotes = List.from(notes);
    
    if (searchCtrl.text.trim().isNotEmpty) {
      final query = searchCtrl.text.toLowerCase().trim();
      filteredNotes = filteredNotes.where((note) =>
        note.title.toLowerCase().contains(query) ||
        note.content.toLowerCase().contains(query)
      ).toList();
    }
    
    switch (sortOption) {
      case 'date':
        filteredNotes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'title':
        filteredNotes.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case 'content':
        filteredNotes.sort((a, b) => a.content.toLowerCase().compareTo(b.content.toLowerCase()));
        break;
    }
  }

  Future<void> _deleteNote(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить заметку?'),
        content: const Text('Вы точно хотите удалить заметку? '),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Оставить'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => notes.removeWhere((n) => n.id == note.id));
      await storage.saveNotes(notes);
      _loadNotes();
    }
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: isSearching 
          ? TextField(
              controller: searchCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Введите заголовок заметки',
                border: InputBorder.none,
              ),
              onChanged: (value) {
                setState(() {
                  _applyFilters();
                });
              },
            )
          : const Text("JustNotes"),
        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                isSearching = !isSearching;
                if (!isSearching) {
                  searchCtrl.clear();
                  _applyFilters();
                }
              });
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                sortOption = value;
                _applyFilters();
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'date', child: Text('Сортировать по дате')),
              const PopupMenuItem(value: 'title', child: Text('Сортировать по заголовку')),
              const PopupMenuItem(value: 'content', child: Text('Сортировать по содержимому')),
            ],
          ),
        ],
      ),
      body: notes.isEmpty
          ? const Center(child: Text("Еще нет заметок. Нажмите на + чтобы начать."))
          : filteredNotes.isEmpty
              ? const Center(child: Text("Проверьте корректность данных."))
              : ListView.builder(
                  itemCount: filteredNotes.length,
                  itemBuilder: (context, index) {
                    final note = filteredNotes[index];
                    final firstLine = note.content.split('\n').first;
                    final color = _getNoteColor(note);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ListTile(
                        title: Text(note.title),
                        subtitle: Text(
                          '$firstLine\n${_formatDate(note.createdAt)}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddEditScreen(note: note)),
                          );
                          _loadNotes();
                        },
                        onLongPress: () => _deleteNote(note),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditScreen()),
          );
          _loadNotes();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Сегодня, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Вчера, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return '${date.day}/${date.month}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Color _getNoteColor(Note note) {
    if (note.color != null) {
      return Color(int.parse('0xFF${note.color!.substring(1)}'));
    }
    
    final colors = [
      Colors.yellow.shade50,
      Colors.blue.shade50,
      Colors.green.shade50,
      Colors.pink.shade50,
      Colors.purple.shade50,
      Colors.orange.shade50,
    ];
    
    final hash = note.id.hashCode.abs();
    return colors[hash % colors.length];
  }
}
