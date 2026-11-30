import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    await FirebaseAuth.instance.signInAnonymously();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  runApp(const VegaDropApp());
}

class VegaDropApp extends StatelessWidget {
  const VegaDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VEGA DROP Partner',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const PartnerHomePage(),
    );
  }
}

class PartnerHomePage extends StatefulWidget {
  const PartnerHomePage({super.key});

  @override
  State<PartnerHomePage> createState() => _PartnerHomePageState();
}

class _PartnerHomePageState extends State<PartnerHomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  User? _user;
  bool _isLoading = false;
  String _statusMessage = '';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _vehicleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _signInAnonymously();
  }

  Future<void> _signInAnonymously() async {
    try {
      UserCredential credential = await _auth.signInAnonymously();
      setState(() {
        _user = credential.user;
        _statusMessage = 'Signed in anonymously: ${_user?.uid}';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Auth Error: $e';
      });
    }
  }

  Future<void> _uploadDocument(String docType) async {
    if (_user == null) return;
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() {
      _isLoading = true;
      _statusMessage = 'Uploading $docType...';
    });

    try {
      File file = File(image.path);
      Reference ref = _storage.ref().child('partners/${_user!.uid}/$docType.jpg');
      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('partners').doc(_user!.uid).set({
        'documents.$docType': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      setState(() {
        _statusMessage = '$docType uploaded successfully!';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Upload Error ($docType): $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _savePartnerProfile() async {
    if (_user == null) return;
    setState(() {
      _isLoading = true;
      _statusMessage = 'Saving profile...';
    });

    try {
      await _firestore.collection('partners').doc(_user!.uid).set({
        'uid': _user!.uid,
        'name': _nameController.text,
        'phone': _phoneController.text,
        'vehicleNumber': _vehicleController.text,
        'isOnline': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      setState(() {
        _statusMessage = 'Partner profile saved successfully!';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Save Profile Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    if (_user == null) return;
    try {
      await _firestore.collection('orders').doc(orderId).set({
        'orderId': orderId,
        'partnerId': _user!.uid,
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      setState(() {
        _statusMessage = 'Order $orderId status updated to $status';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Update Order Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VEGA DROP Partner Portal'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_statusMessage, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 16),
                  const Text('Partner Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name')),
                  TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number')),
                  TextField(controller: _vehicleController, decoration: const InputDecoration(labelText: 'Vehicle Number')),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _savePartnerProfile,
                    child: const Text('Save Profile to Firestore'),
                  ),
                  const Divider(height: 32),
                  const Text('Document Uploads (Firebase Storage)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _uploadDocument('profile_photo'),
                        icon: const Icon(Icons.person),
                        label: const Text('Profile Photo'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _uploadDocument('aadhaar'),
                        icon: const Icon(Icons.badge),
                        label: const Text('Aadhaar Card'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _uploadDocument('driving_license'),
                        icon: const Icon(Icons.drive_eta),
                        label: const Text('Driving License'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _uploadDocument('vehicle_rc'),
                        icon: const Icon(Icons.description),
                        label: const Text('Vehicle RC'),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  const Text('Order Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => _updateOrderStatus('ORDER_101', 'ACCEPTED'),
                        child: const Text('Accept Order'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _updateOrderStatus('ORDER_101', 'DELIVERED'),
                        child: const Text('Deliver Order'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
