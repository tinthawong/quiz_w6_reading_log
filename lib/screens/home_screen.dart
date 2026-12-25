import 'package:flutter/material.dart';

import '../config.dart';
import '../models/book.dart';
import 'add_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Book> _books = [];

  Future<void> _addBook() async {
    final book = await Navigator.push<Book>(
      context,
      MaterialPageRoute(builder: (_) => const AddScreen()),
    );
    if (!mounted || book == null) return;
    setState(() => _books.add(book));
  }

  Future<void> _openBook(Book book) async {
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(book: book)),
    );
    if (!mounted || done != true) return;
    setState(() => book.finished = true);
  }

  Widget _buildRow(Book book) {
    return InkWell(
      onTap: () => _openBook(book),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(child: Text('${book.pages}')),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                book.title,
                style: TextStyle(
                  decoration: book.finished ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Icon(book.finished ? Icons.check_circle : Icons.menu_book),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finishedCount = _books.where((b) => b.finished).length;
    return Scaffold(
      appBar: AppBar(title: const Text('บันทึกการอ่าน · $studentId')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('อ่านจบ $finishedCount/${_books.length} เล่ม'),
          ),
          Expanded(
            child: _books.isEmpty
                ? const Center(child: Text('ยังไม่มีหนังสือ กด + เพื่อเพิ่ม'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: _books.length,
                    itemBuilder: (_, i) => _buildRow(_books[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBook,
        child: const Icon(Icons.add),
      ),
    );
  }
}
