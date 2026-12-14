
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/ticket.dart';

class TicketService {
  final CollectionReference tickets =
  FirebaseFirestore.instance.collection('tickets');

  // CREATE: Registrar ticket
  Future<void> crearTicket(String titulo, String descripcion) async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      throw Exception('Debes iniciar sesión');
    }

    await tickets.add({
      'titulo': titulo,
      'descripcion': descripcion,
      'estado': 'Pendiente',
      'usuarioId': usuario.uid,
      'fechaCreacion': DateTime.now().toIso8601String(),
    });
  }

  // READ: Consultar tickets del usuario
  Stream<List<Ticket>> obtenerTickets() {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      throw Exception('Debes iniciar sesión');
    }

    return tickets
        .where('usuarioId', isEqualTo: usuario.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Ticket.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  // UPDATE: Actualizar ticket
  Future<void> actualizarTicket(
      String id,
      String titulo,
      String descripcion,
      ) async {
    await tickets.doc(id).update({
      'titulo': titulo,
      'descripcion': descripcion,
      'fechaActualizacion': DateTime.now().toIso8601String(),
    });
  }

  // DELETE: Eliminar ticket
  Future<void> eliminarTicket(String id) async {
    await tickets.doc(id).delete();
  }
}

