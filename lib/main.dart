import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Заметки',
      debugShowCheckedModeBanner: false,
      home: NotesPage(),
    );
  }
}

class Note {
  Note(this.text);

  String text;
  bool isImportant = false;
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _controller = TextEditingController();
  final _notes = <Note>[];

  void _addNote() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _notes.add(Note(text));
    });
    _controller.clear();
  }

  void _showNote(Note note) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Заметка'),
        content: Text(note.text),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  Future<void> _editNote(Note note) async {
    var editedText = note.text;
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать заметку'),
        scrollable: true,
        content: TextFormField(
          initialValue: note.text,
          minLines: 1,
          maxLines: 5,
          decoration: const InputDecoration(labelText: 'Текст заметки'),
          onChanged: (value) => editedText = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              final text = editedText.trim();
              if (text.isNotEmpty) Navigator.pop(context, text);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (!mounted || text == null) return;
    setState(() {
      note.text = text;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Заметки')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Текст новой заметки',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _addNote,
                child: const Text('Сохранить'),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _notes.length,
                  itemBuilder: (context, index) {
                    final note = _notes[index];

                    return Card(
                      key: ObjectKey(note),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _showNote(note),
                              onDoubleTap: () {
                                setState(() {
                                  note.isImportant = !note.isImportant;
                                });
                              },
                              child: ListTile(
                                leading: note.isImportant
                                    ? const Icon(
                                        Icons.star,
                                        semanticLabel: 'Важная',
                                      )
                                    : null,
                                title: Text(
                                  note.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Редактировать',
                            onPressed: () => _editNote(note),
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            tooltip: 'Удалить',
                            onPressed: () {
                              setState(() {
                                _notes.remove(note);
                              });
                            },
                            icon: const Icon(Icons.delete),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
