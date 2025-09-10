import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class QuotesPage extends StatefulWidget {
  final String baseUrl;
  const QuotesPage({Key? key, required this.baseUrl}) : super(key: key);

  @override
  State<QuotesPage> createState() => _QuotesPageState();
}

class _QuotesPageState extends State<QuotesPage> {
  List<Map<String, dynamic>> quotes = [];
  bool isLoading = true;

  // Warna tema biru
  final Color primaryBlue = const Color(0xFF1976D2); // AppBar & FAB
  final Color darkBlue = const Color(0xFF0D47A1); // Text utama
  final Color lightBlueBg = const Color(0xFFE3F2FD); // Background

  @override
  void initState() {
    super.initState();
    fetchQuotes();
  }

  Future<void> fetchQuotes() async {
    setState(() => isLoading = true);
    final response = await http.get(Uri.parse("${widget.baseUrl}/quotes"));
    if (response.statusCode == 200) {
      setState(() {
        quotes = List<Map<String, dynamic>>.from(json.decode(response.body));
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
      throw Exception('Failed to load quotes');
    }
  }

  Future<void> addQuote(String author, String content) async {
    final response = await http.post(
      Uri.parse("${widget.baseUrl}/quotes"),
      body: {"author": author, "content": content},
    );
    if (response.statusCode == 201) {
      fetchQuotes();
    }
  }

  Future<void> updateQuote(int id, String author, String content) async {
    final response = await http.put(
      Uri.parse("${widget.baseUrl}/quotes/$id"),
      body: {"author": author, "content": content},
    );
    if (response.statusCode == 200) {
      fetchQuotes();
    }
  }

  Future<void> deleteQuote(int id) async {
    final response = await http.delete(
      Uri.parse("${widget.baseUrl}/quotes/$id"),
    );
    if (response.statusCode == 200) {
      fetchQuotes();
    }
  }

  void showQuoteDialog({Map<String, dynamic>? quote}) {
    final authorController = TextEditingController(text: quote?['author']);
    final contentController = TextEditingController(text: quote?['content']);
    final isEdit = quote != null;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(isEdit ? "Edit Quote" : "Add Quote"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: authorController,
              decoration: const InputDecoration(
                labelText: "Author",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(
                labelText: "Content",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(isEdit ? "Update" : "Save"),
            onPressed: () {
              if (isEdit) {
                updateQuote(
                  quote!['id'],
                  authorController.text,
                  contentController.text,
                );
              } else {
                addQuote(
                  authorController.text,
                  contentController.text,
                );
              }
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void showQuoteDetail(Map<String, dynamic> quote) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(quote['author'] ?? "Unknown"),
        content: Text(
          quote['content'],
          style: TextStyle(fontSize: 16, color: darkBlue, fontStyle: FontStyle.italic),
        ),
        actions: [
          TextButton(
            child: const Text("Close"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBlueBg,
      appBar: AppBar(
        title: const Text("Quotes"),
        centerTitle: true,
        backgroundColor: primaryBlue,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : quotes.isEmpty
              ? const Center(
                  child: Text("No quotes found",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: quotes.length,
                  itemBuilder: (context, index) {
                    final quote = quotes[index];

                    return Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          '"${quote['content']}"',
                          style: TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: darkBlue,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            "- ${quote['author'] ?? 'Unknown'}",
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        onTap: () => showQuoteDetail(quote),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: primaryBlue),
                              onPressed: () => showQuoteDialog(quote: quote),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteQuote(quote['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showQuoteDialog(),
        backgroundColor: primaryBlue,
        icon: const Icon(Icons.add),
        label: const Text("Add Quote"),
        extendedTextStyle: const TextStyle(color: Colors.white),
      ),
    );
  }
}
