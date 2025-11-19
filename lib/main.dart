import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Studio des Parfums',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFD4AF37),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A1A),
          foregroundColor: Color(0xFFD4AF37),
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: const Color(0xFF1A1A1A),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD4AF37)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 2),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                ),
              ),
            );
          }
          if (snapshot.hasData) {
            return const HomePage();
          }
          return const LoginPage();
        },
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isLogin = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _authenticate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Une erreur s\'est produite';
      if (e.code == 'user-not-found') message = 'Aucun utilisateur trouvé';
      else if (e.code == 'wrong-password') message = 'Mot de passe incorrect';
      else if (e.code == 'email-already-in-use') message = 'Email déjà utilisé';
      else if (e.code == 'weak-password') message = 'Mot de passe trop faible';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: const Color(0xFF8B0000)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF000000), Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 450),
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withOpacity(0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFD4AF37),
                              const Color(0xFFD4AF37).withOpacity(0.7),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD4AF37).withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.card_giftcard, size: 50, color: Color(0xFF8B0000)),
                      ),
                      const SizedBox(height: 24),
                      const Text('BON CADEAU', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A), letterSpacing: 2)),
                      const SizedBox(height: 8),
                      Container(height: 3, width: 60, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFF8B0000)]), borderRadius: BorderRadius.circular(2))),
                      const SizedBox(height: 8),
                      Text(_isLogin ? 'CONNEXION' : 'INSCRIPTION', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey[600], letterSpacing: 1)),
                      const SizedBox(height: 40),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined, color: Color(0xFFD4AF37))),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Email requis';
                          if (!value.contains('@')) return 'Email invalide';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _passwordController,
                        decoration: const InputDecoration(labelText: 'Mot de passe', prefixIcon: Icon(Icons.lock_outline, color: Color(0xFFD4AF37))),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Mot de passe requis';
                          if (value.length < 6) return 'Minimum 6 caractères';
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _authenticate,
                          child: _isLoading
                              ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A1A1A))))
                              : Text(_isLogin ? 'SE CONNECTER' : 'S\'INSCRIRE', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => setState(() => _isLogin = !_isLogin),
                        child: Text(_isLogin ? 'Pas de compte ? S\'inscrire' : 'Déjà un compte ? Se connecter', style: const TextStyle(color: Color(0xFF8B0000), fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, Color(0xFF2D2D2D)])),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: const Color(0xFFD4AF37).withOpacity(0.3), width: 1))),
                child: Row(
                  children: [
                    Container(padding: const EdgeInsets.all(12), decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFFFD700)])), child: const Icon(Icons.card_giftcard, color: Color(0xFF1A1A1A), size: 28)),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('BON CADEAU', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)), Text(user?.email ?? 'Utilisateur', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12))])),
                    IconButton(onPressed: () async => await FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout, color: Color(0xFF8B0000))),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildMenuCard(context, icon: Icons.people, title: 'CLIENTS', subtitle: 'Gérer mes clients', gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFFFD700)]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ClientsListPage()))),
                      const SizedBox(height: 20),
                      _buildMenuCard(context, icon: Icons.card_giftcard, title: 'CRÉER UN BON', subtitle: 'Nouveau bon cadeau', gradient: const LinearGradient(colors: [Color(0xFF8B0000), Color(0xFFB22222)]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BonCadeauFormPage()))),
                      const SizedBox(height: 20),
                      _buildMenuCard(context, icon: Icons.history, title: 'HISTORIQUE', subtitle: 'Voir les bons créés', gradient: const LinearGradient(colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)]), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RecordsPage()))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {required IconData icon, required String title, required String subtitle, required Gradient gradient, required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: gradient, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))]),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)), child: Icon(icon, size: 36, color: Colors.white)),
                const SizedBox(width: 20),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)), const SizedBox(height: 4), Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13))])),
                Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.7), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ClientsListPage extends StatelessWidget {
  const ClientsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('MES CLIENTS', style: TextStyle(letterSpacing: 1, fontWeight: FontWeight.bold))),
      floatingActionButton: Container(
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFFFD700)]), borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: const Color(0xFFD4AF37).withOpacity(0.5), blurRadius: 15, offset: const Offset(0, 8))]),
        child: FloatingActionButton.extended(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ClientFormPage())), backgroundColor: Colors.transparent, elevation: 0, icon: const Icon(Icons.add, color: Color(0xFF1A1A1A)), label: const Text('NOUVEAU CLIENT', style: TextStyle(color: Color(0xFF1A1A1A), fontWeight: FontWeight.bold, letterSpacing: 0.5))),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFFFFDF7), Colors.grey[100]!])),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('clients').where('userId', isEqualTo: user?.uid).orderBy('nom').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37))));
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.people_outline, size: 100, color: Colors.grey[300]), const SizedBox(height: 24), Text('Aucun client enregistré', style: TextStyle(fontSize: 20, color: Colors.grey[600], fontWeight: FontWeight.w500)), const SizedBox(height: 32), ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ClientFormPage())), icon: const Icon(Icons.add), label: const Text('AJOUTER UN CLIENT'))]));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final doc = snapshot.data!.docs[index];
                final data = doc.data() as Map<String, dynamic>;
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3), width: 1), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(width: 50, height: 50, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8B0000), Color(0xFFB22222)]), borderRadius: BorderRadius.circular(12)), child: Center(child: Text((data['nom'] ?? 'C').toString().substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)))),
                    title: Text('${data['nom']} ${data['prenom']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const SizedBox(height: 4), if (data['email'] != null && data['email'].toString().isNotEmpty) Text('📧 ${data['email']}', style: const TextStyle(fontSize: 12)), if (data['gsm'] != null && data['gsm'].toString().isNotEmpty) Text('📱 ${data['gsm']}', style: const TextStyle(fontSize: 12))]),
                    trailing: Container(
                      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFFFD700)]), borderRadius: BorderRadius.circular(8)),
                      child: Material(color: Colors.transparent, child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => BonCadeauFormPage(clientId: doc.id, clientName: '${data['nom']} ${data['prenom']}'))), borderRadius: BorderRadius.circular(8), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.card_giftcard, size: 16, color: Color(0xFF1A1A1A)), SizedBox(width: 4), Text('BON', style: TextStyle(color: Color(0xFF1A1A1A), fontWeight: FontWeight.bold, fontSize: 12))])))),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class ClientFormPage extends StatefulWidget {
  const ClientFormPage({super.key});

  @override
  State<ClientFormPage> createState() => _ClientFormPageState();
}

class _ClientFormPageState extends State<ClientFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _gsmController = TextEditingController();

  String _civilite = 'M.';
  bool _isLoading = false;

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _gsmController.dispose();
    super.dispose();
  }

  Future<void> _saveClient() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final user = FirebaseAuth.instance.currentUser;
        await FirebaseFirestore.instance.collection('clients').add({'civilite': _civilite, 'nom': _nomController.text, 'prenom': _prenomController.text, 'email': _emailController.text, 'gsm': _gsmController.text, 'userId': user?.uid, 'dateCreation': FieldValue.serverTimestamp()});
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('✓ Client enregistré'), backgroundColor: Colors.green[700]));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: const Color(0xFF8B0000)));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NOUVEAU CLIENT'), actions: [IconButton(icon: const Icon(Icons.save), onPressed: _isLoading ? null : _saveClient)]),
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFFFFDF7), Colors.grey[100]!])),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3), width: 2), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))]),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [const Text('Civilité *'), const SizedBox(width: 24), _buildRadio('M.'), _buildRadio('Mme'), _buildRadio('Mlle')]),
                  const SizedBox(height: 24),
                  TextFormField(controller: _nomController, decoration: const InputDecoration(labelText: 'Nom *', prefixIcon: Icon(Icons.person, color: Color(0xFFD4AF37))), validator: (v) => v == null || v.isEmpty ? 'Requis' : null),
                  const SizedBox(height: 20),
                  TextFormField(controller: _prenomController, decoration: const InputDecoration(labelText: 'Prénom *', prefixIcon: Icon(Icons.person_outline, color: Color(0xFFD4AF37))), validator: (v) => v == null || v.isEmpty ? 'Requis' : null),
                  const SizedBox(height: 20),
                  TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email, color: Color(0xFFD4AF37))), keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 20),
                  TextFormField(controller: _gsmController, decoration: const InputDecoration(labelText: 'GSM', prefixIcon: Icon(Icons.phone, color: Color(0xFFD4AF37))), keyboardType: TextInputType.phone),
                  const SizedBox(height: 32),
                  SizedBox(height: 56, child: ElevatedButton(onPressed: _isLoading ? null : _saveClient, child: _isLoading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('ENREGISTRER'))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRadio(String value) {
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _civilite = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _civilite == value ? const Color(0xFFD4AF37).withOpacity(0.2) : Colors.grey[100],
            border: Border.all(color: _civilite == value ? const Color(0xFFD4AF37) : Colors.grey[300]!, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(value, textAlign: TextAlign.center, style: TextStyle(fontWeight: _civilite == value ? FontWeight.bold : FontWeight.normal)),
        ),
      ),
    );
  }
}

class BonCadeauFormPage extends StatefulWidget {
  final String? clientId;
  final String? clientName;

  const BonCadeauFormPage({super.key, this.clientId, this.clientName});

  @override
  State<BonCadeauFormPage> createState() => _BonCadeauFormPageState();
}

class _BonCadeauFormPageState extends State<BonCadeauFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _prenomController = TextEditingController();
  final _listePlaisirController = TextEditingController();
  final _typeCreationController = TextEditingController();
  final _delaPartDeController = TextEditingController();
  final _texteInvitationController = TextEditingController();

  String _creationRecommande = 'Création';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.clientName != null) {
      final parts = widget.clientName!.split(' ');
      if (parts.length > 1) _prenomController.text = parts[1];
    }
  }

  @override
  void dispose() {
    _prenomController.dispose();
    _listePlaisirController.dispose();
    _typeCreationController.dispose();
    _delaPartDeController.dispose();
    _texteInvitationController.dispose();
    super.dispose();
  }

  Future<void> _saveAndPrint() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final user = FirebaseAuth.instance.currentUser;
        await FirebaseFirestore.instance.collection('bons_cadeaux').add({'prenom': _prenomController.text, 'listePlaisir': _listePlaisirController.text, 'creationRecommande': _creationRecommande, 'typeCreation': _typeCreationController.text, 'delaPartDe': _delaPartDeController.text, 'texteInvitation': _texteInvitationController.text, 'clientId': widget.clientId, 'clientName': widget.clientName, 'userId': user?.uid, 'dateCreation': FieldValue.serverTimestamp()});
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => PrintPage(prenom: _prenomController.text, listePlaisir: _listePlaisirController.text, creationRecommande: _creationRecommande, typeCreation: _typeCreationController.text, delaPartDe: _delaPartDeController.text, texteInvitation: _texteInvitationController.text)));
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: const Color(0xFF8B0000)));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('CRÉER UN BON CADEAU'), actions: [IconButton(icon: const Icon(Icons.print), onPressed: _isLoading ? null : _saveAndPrint)]),
        body: Container(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFFFFDF7), Colors.grey[100]!])),
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3), width: 2)),
                    child: Form(
                      key: _formKey,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                          TextFormField(controller: _prenomController, decoration: const InputDecoration(labelText: 'Prénom *', prefixIcon: Icon(Icons.person, color: Color(0xFFD4AF37))), validator: (v) => v == null || v.isEmpty ? 'Requis' : null),
                      const SizedBox(height: 20),
                      TextFormField(controller: _listePlaisirController, decoration: const InputDecoration(labelText: 'Liste Plaisir', prefixIcon: Icon(Icons.favorite, color: Color(0xFFD4AF37))), maxLines: 3),const SizedBox(height: 20),
                            Row(children: [_buildCreationType('Création'), const SizedBox(width: 12), _buildCreationType('Recommandé')]),
                            const SizedBox(height: 20),
                            TextFormField(controller: _typeCreationController, decoration: const InputDecoration(labelText: 'Type de Création *', prefixIcon: Icon(Icons.palette, color: Color(0xFFD4AF37))), validator: (v) => v?.isEmpty ?? true ? 'Requis' : null),
                            const SizedBox(height: 20),
                            TextFormField(controller: _delaPartDeController, decoration: const InputDecoration(labelText: 'De la part de', prefixIcon: Icon(Icons.card_giftcard, color: Color(0xFFD4AF37)))),
                            const SizedBox(height: 20),
                            TextFormField(controller: _texteInvitationController, decoration: const InputDecoration(labelText: 'Message personnalisé', prefixIcon: Icon(Icons.message, color: Color(0xFFD4AF37))), maxLines: 5),
                            const SizedBox(height: 32),
                            SizedBox(height: 56, child: ElevatedButton.icon(onPressed: _isLoading ? null : _saveAndPrint, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B0000), foregroundColor: Colors.white), icon: _isLoading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))) : const Icon(Icons.print), label: Text(_isLoading ? 'CRÉATION...' : 'CRÉER ET IMPRIMER'))),
                          ],
                      ),
                    ),
                ),
            ),
        ),
    );
  }

  Widget _buildCreationType(String type) {
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _creationRecommande = type),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _creationRecommande == type ? const Color(0xFFD4AF37).withOpacity(0.2) : Colors.grey[100],
            border: Border.all(color: _creationRecommande == type ? const Color(0xFFD4AF37) : Colors.grey[300]!, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(type, textAlign: TextAlign.center, style: TextStyle(fontWeight: _creationRecommande == type ? FontWeight.bold : FontWeight.normal)),
        ),
      ),
    );
  }
}

class PrintPage extends StatelessWidget {
  final String prenom;
  final String listePlaisir;
  final String creationRecommande;
  final String typeCreation;
  final String delaPartDe;
  final String texteInvitation;

  const PrintPage({super.key, required this.prenom, required this.listePlaisir, required this.creationRecommande, required this.typeCreation, required this.delaPartDe, required this.texteInvitation});

  Future<pw.Document> _generatePdf() async {
    final pdf = pw.Document();

    final goldColor = PdfColor.fromHex('#D4AF37');
    final darkGoldColor = PdfColor.fromHex('#B8941E');
    final redColor = PdfColor.fromHex('#8B0000');
    final creamColor = PdfColor.fromHex('#FFFEF9');

    pw.ImageProvider? logoImage;
    try {
      final logoData = await rootBundle.load('assets/LogoStudioDesParfum-10cm-2-1.png');
      logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
    } catch (e) {
      logoImage = null;
    }

    final customFormat = PdfPageFormat(110 * PdfPageFormat.mm, 220 * PdfPageFormat.mm, marginAll: 10 * PdfPageFormat.mm);

    pdf.addPage(
      pw.Page(
        pageFormat: customFormat,
        build: (context) {
          return pw.Container(
            decoration: pw.BoxDecoration(color: creamColor, border: pw.Border.all(color: goldColor, width: 2), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
            padding: const pw.EdgeInsets.all(8),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 1,
                  child: pw.Container(
                    decoration: pw.BoxDecoration(border: pw.Border(right: pw.BorderSide(color: goldColor, width: 1))),
                    padding: const pw.EdgeInsets.only(right: 6),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        if (logoImage != null)
                          pw.Container(padding: const pw.EdgeInsets.all(4), decoration: pw.BoxDecoration(border: pw.Border.all(color: goldColor, width: 1), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))), child: pw.Image(logoImage, width: 50, height: 50))
                        else
                          pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            decoration: pw.BoxDecoration(border: pw.Border.all(color: goldColor, width: 1), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
                            child: pw.Column(children: [pw.Text('Le Studio', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: goldColor), textAlign: pw.TextAlign.center), pw.Text('des Parfums', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: goldColor), textAlign: pw.TextAlign.center), pw.SizedBox(height: 2), pw.Text('Paris', style: pw.TextStyle(fontSize: 7, fontStyle: pw.FontStyle.italic, color: darkGoldColor), textAlign: pw.TextAlign.center)]),
                          ),
                        pw.SizedBox(height: 10),
                        pw.Container(height: 2, width: 50, decoration: pw.BoxDecoration(gradient: pw.LinearGradient(colors: [creamColor, goldColor, darkGoldColor, goldColor, creamColor]))),
                        pw.SizedBox(height: 10),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                          decoration: pw.BoxDecoration(color: PdfColors.white, border: pw.Border.all(color: goldColor, width: 0.5), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3))),
                          child: pw.Column(children: [pw.Text('COORDONNÉES', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold, color: goldColor, letterSpacing: 0.5)), pw.SizedBox(height: 3), _buildStaticText('21 rue des Écouffes', goldColor), _buildStaticText('75004 Paris', goldColor), pw.SizedBox(height: 2), _buildStaticText('01 40 29 90 84', goldColor), _buildStaticText('info@sdp-paris.com', goldColor)]),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                          decoration: pw.BoxDecoration(color: PdfColors.white, border: pw.Border.all(color: goldColor, width: 0.5), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3))),
                          child: pw.Column(children: [pw.Text('HORAIRES', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold, color: goldColor, letterSpacing: 0.5)), pw.SizedBox(height: 2), _buildStaticText('Mar - Sam', goldColor), _buildStaticText('11h - 19h', goldColor)]),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  flex: 2,
                  child: pw.Container(
                    decoration: pw.BoxDecoration(color: PdfColors.white, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)), boxShadow: [pw.BoxShadow(color: PdfColor.fromHex('#00000020'), offset: const PdfPoint(0, 2), blurRadius: 4)]),
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        pw.Container(
                          width: double.infinity,
                          padding: const pw.EdgeInsets.symmetric(vertical: 6),
                          decoration: pw.BoxDecoration(gradient: pw.LinearGradient(colors: [goldColor, darkGoldColor]), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
                          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [pw.Container(padding: const pw.EdgeInsets.all(3), decoration: pw.BoxDecoration(color: redColor, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3))), child: pw.Text('🎁', style: const pw.TextStyle(fontSize: 10))), pw.SizedBox(width: 6), pw.Text('BON CADEAU', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 1.5))]),
                        ),
                        pw.SizedBox(height: 8),
                        _buildDynamicField('PRÉNOM', prenom, goldColor),
                        pw.SizedBox(height: 5),
                        _buildGoldDivider(goldColor),
                        pw.SizedBox(height: 5),
                        if (listePlaisir.isNotEmpty) ...[_buildDynamicField('LISTE PLAISIR', listePlaisir, goldColor), pw.SizedBox(height: 5), _buildGoldDivider(goldColor), pw.SizedBox(height: 5)],
                        _buildDynamicField('PRESTATION', creationRecommande, goldColor),
                        pw.SizedBox(height: 5),
                        _buildGoldDivider(goldColor),
                        pw.SizedBox(height: 5),
                        _buildDynamicField('TYPE', typeCreation, goldColor),
                        pw.SizedBox(height: 5),
                        _buildGoldDivider(goldColor),
                        pw.SizedBox(height: 5),
                        if (delaPartDe.isNotEmpty) ...[_buildDynamicField('DE LA PART DE', delaPartDe, goldColor), pw.SizedBox(height: 5), _buildGoldDivider(goldColor), pw.SizedBox(height: 5)],
                        if (texteInvitation.isNotEmpty) ...[pw.Text('MESSAGE', style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold, color: goldColor, letterSpacing: 0.5)), pw.SizedBox(height: 3), pw.Container(padding: const pw.EdgeInsets.all(4), decoration: pw.BoxDecoration(color: creamColor, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3))), child: pw.Text(texteInvitation, style: pw.TextStyle(fontSize: 7, lineSpacing: 1.4, color: PdfColors.grey800), maxLines: 3, overflow: pw.TextOverflow.clip)), pw.SizedBox(height: 5)],
                        pw.Spacer(),
                        pw.Column(children: [pw.Container(height: 1, decoration: pw.BoxDecoration(gradient: pw.LinearGradient(colors: [PdfColors.white, goldColor, PdfColors.white]))), pw.SizedBox(height: 3), pw.Text('Émis le ${DateFormat('dd/MM/yyyy').format(DateTime.now())}', style: pw.TextStyle(fontSize: 5, color: darkGoldColor, fontStyle: pw.FontStyle.italic), textAlign: pw.TextAlign.center)]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    return pdf;
  }

  pw.Widget _buildStaticText(String text, PdfColor color) {
    return pw.Padding(padding: const pw.EdgeInsets.only(bottom: 2), child: pw.Text(text, style: pw.TextStyle(fontSize: 5.5, color: color), textAlign: pw.TextAlign.center));
  }

  pw.Widget _buildGoldDivider(PdfColor goldColor) {
    return pw.Container(height: 1, decoration: pw.BoxDecoration(gradient: pw.LinearGradient(colors: [PdfColors.white, goldColor, goldColor, PdfColors.white])));
  }

  pw.Widget _buildDynamicField(String label, String value, PdfColor goldColor) {
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [pw.Text(label, style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold, color: goldColor, letterSpacing: 0.5)), pw.SizedBox(height: 2), pw.Text(value, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900))]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('APERÇU ET IMPRESSION'), actions: [IconButton(icon: const Icon(Icons.share), onPressed: () async {final doc = await _generatePdf(); await Printing.sharePdf(bytes: await doc.save(), filename: 'bon_cadeau_${prenom}_${DateTime.now().millisecondsSinceEpoch}.pdf');})]),
      body: PdfPreview(build: (format) async => (await _generatePdf()).save(), canChangePageFormat: false, canChangeOrientation: false, canDebug: false, pdfFileName: 'bon_cadeau_${prenom}_${DateTime.now().millisecondsSinceEpoch}.pdf'),
    );
  }
}

class RecordsPage extends StatelessWidget {
  const RecordsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('HISTORIQUE')),
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFFFFDF7), Colors.grey[100]!])),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('bons_cadeaux').where('userId', isEqualTo: user?.uid).orderBy('dateCreation', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.inbox, size: 100, color: Colors.grey[300]), const SizedBox(height: 24), Text('Aucun bon cadeau créé', style: TextStyle(fontSize: 20, color: Colors.grey, fontWeight: FontWeight.w500))]));
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                final timestamp = data['dateCreation'] as Timestamp?;
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3), width: 1.5), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(width: 50, height: 50, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFFFD700)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.card_giftcard, color: Color(0xFF1A1A1A), size: 28)),
                    title: Text(data['prenom'] ?? 'Sans nom', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const SizedBox(height: 8), if (data['typeCreation'] != null) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF8B0000).withOpacity(0.1), borderRadius: BorderRadius.circular(4)), child: Text('${data['creationRecommande'] ?? ''} - ${data['typeCreation']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B0000), fontSize: 12))), if (data['listePlaisir'] != null && data['listePlaisir'].toString().isNotEmpty) ...[const SizedBox(height: 6), Text('💐 ${data['listePlaisir']}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: Colors.grey[700]))], if (data['delaPartDe'] != null && data['delaPartDe'].toString().isNotEmpty) ...[const SizedBox(height: 6), Text('🎁 De: ${data['delaPartDe']}', style: TextStyle(fontSize: 12, color: Colors.grey[600]))], const SizedBox(height: 6), Text(timestamp != null ? '📅 ${DateFormat('dd/MM/yyyy HH:mm').format(timestamp.toDate())}' : '📅 Date: N/A', style: TextStyle(fontSize: 11, color: Colors.grey[500], fontStyle: FontStyle.italic))]),
                    trailing: Container(decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8B0000), Color(0xFFB22222)]), borderRadius: BorderRadius.circular(8)), child: Material(color: Colors.transparent, child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PrintPage(prenom: data['prenom'] ?? '', listePlaisir: data['listePlaisir'] ?? '', creationRecommande: data['creationRecommande'] ?? '', typeCreation: data['typeCreation'] ?? '', delaPartDe: data['delaPartDe'] ?? '', texteInvitation: data['texteInvitation'] ?? ''))), borderRadius: BorderRadius.circular(8), child: const Padding(padding: EdgeInsets.all(12), child: Icon(Icons.print, color: Colors.white, size: 24))))),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}