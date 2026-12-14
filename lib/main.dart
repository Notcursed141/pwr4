import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    title: 'Заметки',
    debugShowCheckedModeBanner: false,
    home: NotesPage(),
  ));
}

// Одна заметка: текст и флаг важности
class Note {
  Note(this.text);

  String text;
  bool important = false;
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  _NotesPageState createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController controller = TextEditingController();
  final List<Note> notes = []; // список всех заметок

  int? editingIndex; // какая заметка сейчас редактируется (null = ничего)
  Timer? tapTimer;   // таймер, чтобы отличить одинарное нажатие от двойного

  // ---- Сохранить новую заметку или обновить отредактированную ----
  void saveNote() {
    final text = controller.text.trim();
    if (text.isEmpty) {
      return; // пустую не сохраняем
    }

    setState(() {
      if (editingIndex == null) {
        notes.add(Note(text)); // добавляем в конец списка
      } else {
        notes[editingIndex!].text = text; // обновляем текст существующей
        editingIndex = null;
      }
      controller.clear();
    });
  }

  // ---- Отменить редактирование ----
  void cancelEdit() {
    setState(() {
      editingIndex = null;
      controller.clear();
    });
  }

  // ---- Обычное нажатие — открыть полный текст заметки ----
  void onTapNote(Note note) {
    tapTimer?.cancel();
    tapTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Заметка'),
          content: SingleChildScrollView(child: Text(note.text)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      );
    });
  }

  // ---- Двойное нажатие — отметить важной ----
  void makeImportant(Note note) {
    tapTimer?.cancel();
    setState(() {
      note.important = true;
    });
  }

  // ---- Долгое нажатие — открыть редактирование ----
  void startEdit(Note note) {
    tapTimer?.cancel();
    setState(() {
      editingIndex = notes.indexOf(note);
      controller.text = note.text;
    });
  }

  // ---- Свайп вправо — вернуть обычный статус (снять важность) ----
  void makeNormal(Note note) {
    setState(() {
      note.important = false;
    });
  }

  // ---- Свайп влево — удалить заметку ----
  void deleteNote(Note note) {
    final index = notes.indexOf(note);
    if (index < 0) return;

    setState(() {
      notes.removeAt(index);

      // поправляем индекс редактирования, если удаляли текущую или выше неё
      if (editingIndex == null) return;
      if (editingIndex == index) {
        editingIndex = null;
        controller.clear();
      } else if (index < editingIndex!) {
        editingIndex = editingIndex! - 1;
      }
    });
  }

  @override
  void dispose() {
    tapTimer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Заметки')),
      body: Column(
        children: [
          // Поле ввода и кнопки
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Текст заметки',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                if (editingIndex != null)
                  Text('Редактируется заметка ${editingIndex! + 1}'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton(onPressed: saveNote, child: const Text('Сохранить')),
                    if (editingIndex != null) ...[
                      const SizedBox(width: 8),
                      TextButton(onPressed: cancelEdit, child: const Text('Отмена')),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Заголовок списка
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text('Список заметок', style: TextStyle(fontSize: 18)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Нажатие — просмотр, двойное — важная, удержание — изменить.'
              ' Свайп влево удаляет, вправо снимает отметку.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ),

          // Сами заметки
          Expanded(
            child: notes.isEmpty
                ? const Center(child: Text('Заметок пока нет'))
                : ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];

                      return Dismissible(
                        key: ObjectKey(note),
                        direction: DismissDirection.horizontal,

                        // фон при свайпе вправо — сделать обычной
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 16),
                          color: Colors.green,
                          child: const Text('Обычная', style: TextStyle(color: Colors.white)),
                        ),

                        // фон при свайпе влево — удалить
                        secondaryBackground: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          color: Colors.red,
                          child: const Text('Удалить', style: TextStyle(color: Colors.white)),
                        ),

                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            // свайп вправо — убираем отметку важности, не удаляем
                            makeNormal(note);
                            return false;
                          }
                          // свайп влево — удаляем
                          return true;
                        },
                        onDismissed: (_) => deleteNote(note),

                        child: GestureDetector(
                          onTap: () => onTapNote(note),
                          onDoubleTap: () => makeImportant(note),
                          onLongPress: () => startEdit(note),
                          child: Card(
                            color: note.important
                                ? const Color(0xFFFFF3C4) // жёлтый для важных
                                : null,
                            child: ListTile(
                              leading: Text('${index + 1}'),
                              title: Text(
                                note.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: note.important
                                  ? const Text('⭐', style: TextStyle(fontSize: 20))
                                  : null,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
