import 'package:flutter/material.dart';

class DialPad extends StatefulWidget {
  const DialPad({super.key});

  @override
  State<DialPad> createState() => _DialPadState();
}

class _DialPadState extends State<DialPad> {
  final TextEditingController _phoneNumberController = TextEditingController();

  void _onNumberPressed(String number) {
    setState(() {
      _phoneNumberController.text += number;
    });
  }

  void _onBackspacePressed() {
    if (_phoneNumberController.text.isNotEmpty) {
      setState(() {
        _phoneNumberController.text = _phoneNumberController.text.substring(
          0,
          _phoneNumberController.text.length - 1,
        );
      });
    }
  }

  @override
  void dispose() {
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _phoneNumberController,
            readOnly: true,
            showCursor: true,
            decoration: const InputDecoration(
              hintText: 'Enter phone number',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16.0),
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18.0),
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            childAspectRatio: 1.5,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _DialButton(
                number: '1',
                letters: '',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '2',
                letters: 'ABC',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '3',
                letters: 'DEF',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '4',
                letters: 'GHI',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '5',
                letters: 'JKL',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '6',
                letters: 'MNO',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '7',
                letters: 'PQRS',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '8',
                letters: 'TUV',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '9',
                letters: 'WXYZ',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '*',
                letters: '',
                onPressed: _onNumberPressed,
              ),
              _DialButton(
                number: '0',
                letters: '+',
                onPressed: _onNumberPressed,
              ),
              // Backspace button
              IconButton(
                icon: const Icon(Icons.backspace, size: 30),
                onPressed: _onBackspacePressed,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.videocam, size: 30),
                onPressed: () {},
              ),
              FloatingActionButton(
                onPressed: _phoneNumberController.text.isEmpty
                    ? null
                    : () {
                        // Return the phone number when call is pressed
                        Navigator.pop(context, _phoneNumberController.text);
                      },
                backgroundColor: _phoneNumberController.text.isEmpty
                    ? Colors.grey
                    : Colors.green,
                child: const Icon(Icons.call, size: 30),
              ),
              const SizedBox(width: 48), // To balance the row
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _DialButton extends StatelessWidget {
  final String number;
  final String letters;
  final Function(String) onPressed;

  const _DialButton({
    required this.number,
    required this.letters,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onPressed(number),
        borderRadius: BorderRadius.circular(50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              number,
              style: const TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (letters.isNotEmpty)
              Text(
                letters,
                style: const TextStyle(fontSize: 10.0, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}


