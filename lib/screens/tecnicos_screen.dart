import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/tecnico.dart';
import '../models/usuario.dart';

class TecnicosScreen extends StatelessWidget {
  const TecnicosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Pantalla(
        sup: 'Administración',
        titulo: 'Técnicos',
        hijos: [
          if (app.tecnicos.isEmpty)
            const Vacio('No hay técnicos registrados', icono: Icons.engineering_outlined),
          for (final t in app.tecnicos)
            Tarjeta(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => TecnicoFormScreen(tecnico: t))),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.nombre,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    Text('${t.especialidad} · ${app.asignadas(t)} reparaciones asignadas',
                        style: const TextStyle(color: C.tenue)),
                  ]),
                ),
                ChipEstado(t.activo ? 'Activo' : 'Inactivo'),
              ]),
            ),
        ],
        abajo: Boton('+ Nuevo técnico', () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TecnicoFormScreen()))),
      ),
    );
  }
}

class TecnicoFormScreen extends StatefulWidget {
  final Tecnico? tecnico;
  const TecnicoFormScreen({super.key, this.tecnico});
  @override
  State<TecnicoFormScreen> createState() => _TecnicoFormScreenState();
}

class _TecnicoFormScreenState extends State<TecnicoFormScreen> {
  late final _nombre = TextEditingController(text: widget.tecnico?.nombre ?? '');
  late final _esp = TextEditingController(text: widget.tecnico?.especialidad ?? '');
  final _correo = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  String? _eN, _eE, _eC, _eU, _eP;
  static final _rxMail = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _rxUser = RegExp(r'^[A-Za-z0-9_.]{4,20}$');

  bool get _editando => widget.tecnico != null;

  void _guardar() {
    setState(() {
      _eN = _nombre.text.trim().length < 3 ? 'Escribe el nombre (mín. 3 letras)' : null;
      _eE = _esp.text.trim().length < 3 ? 'Escribe la especialidad' : null;
      if (!_editando) {
        _eC = !_rxMail.hasMatch(_correo.text.trim()) ? 'Correo no válido' : null;
        _eU = !_rxUser.hasMatch(_user.text.trim())
            ? 'De 4 a 20 caracteres: letras, números, punto o guion bajo'
            : null;
        _eP = AppState.validarContrasena(_pass.text);
      }
    });
    if ([_eN, _eE, _eC, _eU, _eP].any((e) => e != null)) return;

    if (_editando) {
      app.editarTecnico(widget.tecnico!, _nombre.text, _esp.text);
      aviso(context, 'Técnico actualizado');
      Navigator.pop(context);
      return;
    }
    final err = app.crearTecnico(
      nombre: _nombre.text,
      especialidad: _esp.text,
      correo: _correo.text,
      usuarioNombre: _user.text,
      contrasena: _pass.text,
    );
    if (err != null) {
      setState(() {
        if (err.contains('correo')) {
          _eC = err;
        } else {
          _eU = err;
        }
      });
      return;
    }
    aviso(context, 'Técnico creado');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tecnico;
    Usuario? cuenta;
    if (t != null) {
      for (final u in app.usuarios) {
        if (u.tecnico == t) cuenta = u;
      }
    }
    return Pantalla(
      sup: _editando ? 'Editar' : 'Nuevo',
      titulo: 'Técnico',
      hijos: [
        Campo('Nombre', _nombre, hint: 'Carlos Méndez', error: _eN),
        Campo('Especialidad', _esp, hint: 'Celulares y laptops', error: _eE),
        if (!_editando) ...[
          Campo('Correo de acceso', _correo,
              hint: 'tecnico@tecnoline.com', tipo: TextInputType.emailAddress, error: _eC),
          Campo('Nombre de usuario', _user, hint: 'tecnico1', error: _eU),
          Campo('Contraseña inicial', _pass,
              obscure: true, hint: 'Mín. 8, con letras y números', error: _eP),
        ] else if (cuenta != null)
          Tarjeta(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Credenciales', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Correo: ${cuenta.correo}', style: const TextStyle(color: C.tenue)),
              Text('Usuario: ${cuenta.nombreUsuario}', style: const TextStyle(color: C.tenue)),
            ]),
          ),
      ],
      abajo: Column(mainAxisSize: MainAxisSize.min, children: [
        Boton(_editando ? 'Guardar cambios' : 'Crear técnico', _guardar),
        if (t != null)
          Boton(t.activo ? 'Desactivar técnico' : 'Activar técnico', () {
            app.alternarTecnico(t);
            aviso(context, t.activo ? 'Técnico activado' : 'Técnico desactivado');
            Navigator.pop(context);
          }, peligro: t.activo),
      ]),
    );
  }
}