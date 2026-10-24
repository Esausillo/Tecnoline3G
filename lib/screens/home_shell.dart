import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../data/app_state.dart';
import '../models/rol.dart';
import 'clientes_screen.dart';
import 'consulta_folio_screen.dart';
import 'equipos_screen.dart';
import 'inicio_screen.dart';
import 'perfil_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;

  // Las pestañas dependen del rol.
  late final List<(String, Widget)> _tabs = switch (app.rol) {
    Rol.admin => const [
        ('Inicio', InicioScreen()),
        ('Equipos', EquiposScreen()),
        ('Clientes', ClientesScreen()),
        ('Perfil', PerfilScreen()),
      ],
    Rol.tecnico => const [
        ('Inicio', InicioScreen()),
        ('Equipos', EquiposScreen()),
        ('Perfil', PerfilScreen()),
      ],
    Rol.cliente => const [
        ('Mis equipos', EquiposScreen()),
        ('Consultar', ConsultaFolioScreen()),
        ('Perfil', PerfilScreen()),
      ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _i, children: [for (final t in _tabs) t.$2]),
      bottomNavigationBar: Container(
        color: C.tarjeta,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              for (var i = 0; i < _tabs.length; i++)
                InkWell(
                  onTap: () => setState(() => _i = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                    child: Text(_tabs[i].$1,
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _i == i ? C.navSel : C.tenue)),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}