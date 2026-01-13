import 'package:flutter/material.dart';
import '../service/sos_service.dart';

class SOSButton extends StatelessWidget {
  const SOSButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: Colors.red,
      child: const Icon(Icons.sos, color: Colors.white),
      onPressed: () async {
        await SOSService.sendSOS();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SOS Alert Sent!')),
        );
      },
    );
  }
}
