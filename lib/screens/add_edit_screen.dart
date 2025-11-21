import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';

class AddEditScreen extends StatefulWidget {
  final Note? note;
  const AddEditScreen({super.key, this.note});
  @override State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final titleCtrl = TextEditingController();
  final contentCtrl = TextEditingController();
  final storage = StorageService();
  String? selectedColor;

  final colors = [ null, '#8b00ff', '#FF0000' , '#ffd966', '#6fa8dc'];
  //фиолетовый, красный, желтый и синий

  @override void initState() {
    super.initState();
    if (widget.note != null) {
      titleCtrl.text = widget.note!.title;
      contentCtrl.text = widget.note!.content;
      selectedColor = widget.note!.color;
    }
  }

  Future<void> _saveNote() async {
    if (titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заголовок заметки')),
      );
      return;
    }

    final notes = await storage.getNotes();
    
    if (widget.note == null) {
      final newNote = Note(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: titleCtrl.text.trim(),
        content: contentCtrl.text.trim(),
        createdAt: DateTime.now(),
        color: selectedColor,
      );
      notes.add(newNote);
    } else {
      final index = notes.indexWhere((n) => n.id == widget.note!.id);
      if (index != -1) {
        notes[index] = Note(
          id: widget.note!.id,
          title: titleCtrl.text.trim(),
          content: contentCtrl.text.trim(),
          createdAt: widget.note!.createdAt,
          color: selectedColor,
        );
      }
    }

    await storage.saveNotes(notes);
    Navigator.pop(context);
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? "Создать заметку" : " Редактировать заметку"),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveNote,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                hintText: "О чем заметка?",
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: colors.length,
                itemBuilder: (context, index) {
                  final color = colors[index];
                  final isSelected = color == selectedColor;
                  return GestureDetector(
                    onTap: () => setState(() => selectedColor = color),
                    child: Container(
                      width: 40,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: color != null ? Color(int.parse('0xFF${color!.substring(1)}')) : Colors.grey.shade200,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.blue : Colors.grey,
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                      child: isSelected ? const Icon(Icons.check, size: 20) : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: contentCtrl,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  hintText: "Что?",
                  border: InputBorder.none,
                ),
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
