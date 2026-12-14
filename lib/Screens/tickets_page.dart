
import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/ticket_service.dart';
import 'chat_page.dart';

class TicketsPage extends StatefulWidget {
  const TicketsPage({super.key});

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  final TicketService servicio = TicketService();
  final tituloController = TextEditingController();
  final descripcionController = TextEditingController();

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _ticketsKey = GlobalKey();

  Future<void> mostrarFormulario({Ticket? ticket}) async {
    tituloController.text = ticket?.titulo ?? '';
    descripcionController.text = ticket?.descripcion ?? '';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(ticket == null ? 'Nuevo ticket' : 'Editar ticket'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (tituloController.text.trim().isEmpty ||
                    descripcionController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Completa todos los campos'),
                    ),
                  );
                  return;
                }

                try {
                  if (ticket == null) {
                    await servicio.crearTicket(
                      tituloController.text.trim(),
                      descripcionController.text.trim(),
                    );
                  } else {
                    await servicio.actualizarTicket(
                      ticket.id,
                      tituloController.text.trim(),
                      descripcionController.text.trim(),
                    );
                  }

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                } catch (e) {
                  if (!dialogContext.mounted) return;
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> eliminarTicket(String id) async {
    try {
      await servicio.eliminarTicket(id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar: $e')),
      );
    }
  }

  void abrirTickets() {
    final posicion = _ticketsKey.currentContext;
    if (posicion != null) {
      Scrollable.ensureVisible(
        posicion,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void abrirAsistente() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChatPage()),
    );
  }

  Widget tarjetaAcceso({
    required IconData icono,
    required String titulo,
    required String descripcion,
    required VoidCallback accion,
    bool principal = false,
  }) {
    return Card(
      color: principal ? Colors.deepPurple : Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: accion,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: principal
                      ? Colors.white.withValues(alpha: 0.18)
                      : const Color(0xFFEDE7F6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icono,
                  size: 29,
                  color: principal ? Colors.white : Colors.deepPurple,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        color: principal ? Colors.white : Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      descripcion,
                      style: TextStyle(
                        color: principal ? Colors.white70 : Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: principal ? Colors.white : Colors.deepPurple,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget tarjetaPequena({
    required IconData icono,
    required String titulo,
    required String descripcion,
    required VoidCallback accion,
  }) {
    return Expanded(
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: InkWell(
          onTap: accion,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 20,
              horizontal: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icono, color: Colors.deepPurple, size: 32),
                const SizedBox(height: 12),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  descripcion,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget construirListaTickets() {
    return StreamBuilder<List<Ticket>>(
      stream: servicio.obtenerTickets(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('No se pudieron cargar los tickets');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final lista = snapshot.data ?? [];

        if (lista.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  color: Colors.deepPurple,
                  size: 45,
                ),
                SizedBox(height: 10),
                Text(
                  'Todavía no tienes tickets registrados',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 5),
                Text(
                  'Tus solicitudes aparecerán aquí.',
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
          );
        }

        return Column(
          children: lista.map((ticket) {
            return Card(
              color: Colors.white,
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEDE7F6),
                  child: Icon(
                    Icons.support_agent,
                    color: Colors.deepPurple,
                  ),
                ),
                title: Text(
                  ticket.titulo,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${ticket.descripcion}\nEstado: ${ticket.estado}',
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (opcion) {
                    if (opcion == 'editar') {
                      mostrarFormulario(ticket: ticket);
                    } else if (opcion == 'eliminar') {
                      eliminarTicket(ticket.id);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'editar',
                      child: Text('Editar'),
                    ),
                    const PopupMenuItem(
                      value: 'eliminar',
                      child: Text('Eliminar'),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  void dispose() {
    tituloController.dispose();
    descripcionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FA),
      appBar: AppBar(
        title: const Text(
          'Soporte UVM',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Asistente IA',
            onPressed: abrirAsistente,
            icon: const Icon(Icons.smart_toy_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF673AB7),
                    Color(0xFF4527A0),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.support_agent,
                    color: Colors.white,
                    size: 45,
                  ),
                  SizedBox(height: 12),
                  Text(
                    '¡Hola!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '¿En qué podemos ayudarte hoy?',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            tarjetaAcceso(
              icono: Icons.confirmation_number_outlined,
              titulo: 'Mis tickets',
              descripcion: 'Consulta y administra tus solicitudes.',
              principal: true,
              accion: abrirTickets,
            ),

            const SizedBox(height: 4),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                tarjetaPequena(
                  icono: Icons.add_circle_outline,
                  titulo: 'Nuevo ticket',
                  descripcion: 'Reporta un problema.',
                  accion: () => mostrarFormulario(),
                ),
                const SizedBox(width: 10),
                tarjetaPequena(
                  icono: Icons.smart_toy_outlined,
                  titulo: 'Asistente IA',
                  descripcion: 'Resuelve tus dudas.',
                  accion: abrirAsistente,
                ),
              ],
            ),

            const SizedBox(height: 28),

            Container(
              key: _ticketsKey,
              child: const Text(
                'Mis tickets recientes',
                style: TextStyle(
                  color: Colors.deepPurple,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            construirListaTickets(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
