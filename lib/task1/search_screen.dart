import 'package:flutter/material.dart';
import 'search_history_service.dart';

class SearchScreen extends StatefulWidget {
  final SearchHistoryService? service;

  const SearchScreen({super.key, this.service});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  SearchHistoryService? _service;
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    final service = widget.service ?? await SearchHistoryService.create();
    if (!mounted) return;
    setState(() {
      _service = service;
      _history = service.getAll();
    });
  }

  Future<void> _submitSearch([String? value]) async {
    final query = (value ?? _controller.text).trim();
    if (query.isEmpty || _service == null) return;

    await _service!.add(query);
    _controller.clear();
    if (!mounted) return;
    setState(() {
      _history = _service!.getAll();
    });
  }

  Future<void> _removeItem(String item) async {
    if (_service == null) return;
    await _service!.remove(item);
    if (!mounted) return;
    setState(() {
      _history = _service!.getAll();
    });
  }

  Future<void> _clearAll() async {
    if (_service == null) return;
    await _service!.clear();
    if (!mounted) return;
    setState(() {
      _history = [];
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
      appBar: AppBar(
        title: const Text('Історія пошуку'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Очистити історію',
              onPressed: _clearAll,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('search_input'),
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Пошуковий запит',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: _submitSearch,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  key: const Key('search_button'),
                  onPressed: _submitSearch,
                  child: const Text('Пошук'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _history.isEmpty
                  ? const Center(child: Text('Історія пошуку порожня'))
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        final item = _history[index];
                        return ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(item),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => _removeItem(item),
                          ),
                          onTap: () => _submitSearch(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
