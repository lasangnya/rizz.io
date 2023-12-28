import 'package:flutter/material.dart';

/// CounterSelect is a custom widget for selecting an option from a given list.
/// It displays a label and a row of controls consisting of minus and plus buttons
/// to decrease or increase the current selection respectively.
class CounterSelect extends StatefulWidget {
  // Text label to display above the selection row.
  final String label;
  // A list of string options that the user can select from.
  final List<String> options;
  // Callback function that's called when a new option is selected.
  final Function(String) onSelected;

  const CounterSelect({
    Key? key,
    required this.label,
    required this.options,
    required this.onSelected,
  }) : super(key: key);

  @override
  _CounterSelectState createState() => _CounterSelectState();
}

class _CounterSelectState extends State<CounterSelect> {
  // Index to keep track of the currently selected option.
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Fixed width for the option display area.
    const double optionWidth = 200.0;

    return Column(
      children: [
        // Displaying the label above the selection controls.
        Text(
          widget.label,
          style: const TextStyle(
            color: Color(0xFF445069),
            fontWeight: FontWeight.bold,
            fontSize: 16.0,
          ),
        ),
        const SizedBox(height: 30),
        // Row of selection controls.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Minus button to decrease the current selection.
            IconButton(
              icon: const Icon(
                Icons.remove,
                color: Color(0xFF756AB6),
              ),
              onPressed: _currentIndex > 0
                  ? () => _updateIndex(_currentIndex - 1)
                  : null,
            ),
            // Display area for the current selection.
            SizedBox(
              width: optionWidth,
              child: Text(
                widget.options[_currentIndex],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24.0,
                  color: Color(0xFF756AB6),
                ),
              ),
            ),
            // Plus button to increase the current selection.
            IconButton(
              icon: const Icon(
                Icons.add,
                color: Color(0xFF756AB6),
              ),
              onPressed: _currentIndex < widget.options.length - 1
                  ? () => _updateIndex(_currentIndex + 1)
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  // Function to handle the index update and notify the parent widget.
  void _updateIndex(int newIndex) {
    setState(() {
      _currentIndex = newIndex;
    });
    // Call the onSelected callback with the newly selected option.
    widget.onSelected(widget.options[_currentIndex]);
  }
}
