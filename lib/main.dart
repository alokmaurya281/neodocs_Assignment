import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/range_provider.dart';
import 'widgets/range_bar_widget.dart';

void main() {
  runApp(ChangeNotifierProvider(create: (_) => RangeProvider(), child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RangeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Dynamic Range Bar (API Driven)')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Error: ${provider.error}'),
                          const SizedBox(height: 12),
                          ElevatedButton(onPressed: provider.loadRanges, child: const Text('Retry'))
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Range bar
                        RangeBarWidget(ranges: provider.ranges, value: provider.inputValue),
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(color: Colors.grey.shade400, width: 2),
                                ),
                                child: TextField(
                                  keyboardType: TextInputType.number,
                                  controller: provider.inputController,
                                
                                  decoration: const InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12), hintText: 'Enter value', border: InputBorder.none),

                                  // child: Text(provider.inputValue.toInt().toString(), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () {
                                provider.updateInput(provider.inputController.text);
                              },
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.grey.shade700, width: 2),
                                ),
                                child: const Icon(Icons.arrow_forward),
                              ),
                            )
                          ],
                        ),

                        const SizedBox(height: 16),

                        // // TextField below for entering number
                        // TextField(
                        //   keyboardType: TextInputType.number,
                        //   decoration: const InputDecoration(labelText: 'Enter value', border: OutlineInputBorder()),
                        //   onChanged: provider.updateInput,
                        // ),
                      ],
                    ),
        ),
      ),
    );
  }
}
