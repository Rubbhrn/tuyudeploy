import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import 'registration_controller.dart';
import '../../core/models/pet.dart';
import '../../core/models/school_stage.dart';
import '../../core/models/user.dart';
import '../../core/models/game_state.dart';
import '../../core/repositories/player_repository.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/supabase_session_service.dart';
import '../home/home_view.dart';

class TuYuApp extends StatelessWidget {
  const TuYuApp({super.key, this.repository});

  final PlayerRepository? repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TuYu',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Fredoka',
      scaffoldBackgroundColor: const Color(0xFF171333),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFAAA4E8),
        brightness: Brightness.dark,
      ),
    ),
    home: _TuYuEntryPoint(repository: repository ?? StorageService()),
  );
}

class _TuYuEntryPoint extends StatefulWidget {
  const _TuYuEntryPoint({required this.repository});

  final PlayerRepository repository;

  @override
  State<_TuYuEntryPoint> createState() => _TuYuEntryPointState();
}

class _TuYuEntryPointState extends State<_TuYuEntryPoint> {
  User? _user;
  GameState? _savedGame;
  Object? _restoreError;
  bool _loading = true;
  bool _saving = false;
  PlayerRepository get _storage => widget.repository;

  @override
  void initState() {
    super.initState();
    _restorePlayer();
  }

  Future<void> _restorePlayer() async {
    setState(() {
      _loading = true;
      _restoreError = null;
    });
    try {
      final game = await _storage.loadPlayer();
      if (!mounted) return;
      if (game == null) {
        setState(() => _loading = false);
        return;
      }
      final pet =
          availablePets[game.avatarIdx
              .clamp(0, availablePets.length - 1)
              .toInt()];
      setState(() {
        _savedGame = game;
        _user = User(
          name: game.playerName,
          pet: pet,
          petName: game.mascotName,
          schoolStage: game.grade == 'upper'
              ? availableSchoolStages.last
              : availableSchoolStages.first,
          teacherEmail: game.teacherEmail,
        );
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _restoreError = error;
        _loading = false;
      });
    }
  }

  Future<void> _enterGame(User user) async {
    if (_saving) return;
    final game = GameState(
      playerName: user.name,
      avatarIdx: availablePets.indexOf(user.pet),
      mascotName: user.mascotName,
      grade: user.schoolStage == availableSchoolStages.first
          ? 'lower'
          : 'upper',
      teacherEmail: user.teacherEmail,
    );
    setState(() => _saving = true);
    try {
      await _storage.savePlayer(game);
      if (!mounted) return;
      setState(() {
        _user = user;
        _savedGame = game;
        _restoreError = null;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_restoreError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'No se pudo recuperar tu sesión. Comprueba el almacenamiento e inténtalo de nuevo.',
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _restorePlayer,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return _user == null
        ? RegistrationView(onRegistered: _enterGame, saving: _saving)
        : HomeView(user: _user!, initialGameState: _savedGame);
  }
}

@Preview(name: 'Pantalla de inicio', group: 'TuYu', size: Size(390, 844))
Widget previewRegistrationView() => const TuYuApp();

class RegistrationView extends StatefulWidget {
  const RegistrationView({super.key, this.onRegistered, this.saving = false});

  final Future<void> Function(User)? onRegistered;
  final bool saving;

  @override
  State<RegistrationView> createState() => _RegistrationViewState();
}

class _RegistrationViewState extends State<RegistrationView> {
  bool _submitting = false;
  final _controlador = RegistrationController();
  final _nombreController = TextEditingController();
  final _nombreMascotaController = TextEditingController();
  final _codigoController = TextEditingController();

  @override
  void dispose() {
    _controlador.dispose();
    _nombreController.dispose();
    _nombreMascotaController.dispose();
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _confirmarEntrada() async {
    if (_submitting || widget.saving) return;
    final messenger = ScaffoldMessenger.of(context);
    final User? user = _controlador.confirmRegistration();
    if (user == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(_controlador.errorMessage!)),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      var linkedWithTeacher = false;
      if (SupabaseSessionService.isConfigured) {
        try {
          final sessions = SupabaseSessionService.instance;
          await TeacherCodeRedemptionService(sessions).redeem(
            code: _controlador.teacherCode.trim(),
            studentName: user.name,
            schoolStage: user.schoolStage == availableSchoolStages.first
                ? 'lower'
                : 'upper',
          );
          linkedWithTeacher = true;
        } on TeacherCodeRejectedException {
          if (mounted) {
            messenger.showSnackBar(
              const SnackBar(
                content: Text('No se pudo validar el código docente.'),
              ),
            );
          }
          return;
        } catch (_) {
          // Offline registration remains available, but this attempt creates
          // no teacher link and intentionally retains no teacher code.
        }
      }

      if (widget.onRegistered != null) {
        try {
          await widget.onRegistered!(user);
          if (!linkedWithTeacher) {
            messenger.showSnackBar(
              const SnackBar(
                content: Text(
                  'No se pudo validar el código. El perfil se guardará solo en este dispositivo.',
                ),
              ),
            );
          }
        } catch (_) {
          if (mounted) {
            messenger.showSnackBar(
              const SnackBar(
                content: Text(
                  'No se pudo guardar el alumno. Comprueba el almacenamiento e inténtalo de nuevo.',
                ),
              ),
            );
          }
        }
        return;
      }

      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF302D65),
          title: Text('¡Hola, ${user.name}!'),
          content: Text(
            'Tu compañero será ${user.mascotName}. '
            '¡Ya puedes empezar tu aventura!',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('¡Vamos!'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controlador,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 480,
                  maxHeight: viewport.maxHeight - 16,
                ),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF302858), Color(0xFF202B5B)],
                    ),
                    border: Border.all(
                      color: const Color(0xFF55527B),
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _TituloSeccion('\u00BFC\u00F3mo te llamas?'),
                        const SizedBox(height: 8),
                        _CampoTexto(
                          controller: _nombreController,
                          hint: 'Escribe tu nombre',
                          textCapitalization: TextCapitalization.words,
                          onChanged: _controlador.updateName,
                        ),
                        const SizedBox(height: 18),
                        const _TituloSeccion('Elige tu compa\u00F1ero animal'),
                        const SizedBox(height: 8),
                        const Text(
                          'Desliza a la derecha para ver mas animales.',
                          style: TextStyle(
                            color: Color(0xFFB4B0D0),
                            fontSize: 13,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 236,
                          child: GridView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.zero,
                            itemCount: availablePets.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisExtent: 130,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                ),
                            itemBuilder: (context, index) {
                              final companero = availablePets[index];
                              return _TarjetaAnimal(
                                companero: companero,
                                seleccionado:
                                    _controlador.selectedPet == companero,
                                onTap: () {
                                  _controlador.selectPet(companero);
                                  _nombreMascotaController.text =
                                      _controlador.petName;
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        _CampoTexto(
                          controller: _nombreMascotaController,
                          hint: 'Nombre de tu mascota',
                          textCapitalization: TextCapitalization.words,
                          onChanged: _controlador.updatePetName,
                        ),
                        const SizedBox(height: 8),
                        const _TituloSeccion(
                          '\u00BFEn qu\u00E9 etapa est\u00E1s?',
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 72,
                          child: Row(
                            children: availableSchoolStages
                                .map(
                                  (etapa) => Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right:
                                            etapa == availableSchoolStages.first
                                            ? 6
                                            : 0,
                                        left:
                                            etapa == availableSchoolStages.last
                                            ? 6
                                            : 0,
                                      ),
                                      child: _TarjetaEtapa(
                                        etapa: etapa,
                                        seleccionada:
                                            _controlador.selectedSchoolStage ==
                                            etapa,
                                        onTap: () => _controlador
                                            .selectSchoolStage(etapa),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _TituloSeccion('C\u00F3digo de tu profesor/a'),
                        const SizedBox(height: 8),
                        _CampoTexto(
                          controller: _codigoController,
                          hint: 'Código de tu profesor/a',
                          textCapitalization: TextCapitalization.characters,
                          onChanged: _controlador.updateTeacherCode,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Introduce el código de clase que te ha dado tu profesor/a.',
                          style: TextStyle(
                            color: Color(0xFF9996BC),
                            fontSize: 12,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFD4CE78), Color(0xFFC8A7A6)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ElevatedButton(
                              onPressed: widget.saving || _submitting
                                  ? null
                                  : _confirmarEntrada,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: const Color(0xFF283466),
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: widget.saving || _submitting
                                  ? const CircularProgressIndicator()
                                  : const Text(
                                      'Confirmar y entrar',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: const TextStyle(
      color: Color(0xFFE0DDF2),
      fontSize: 17,
      fontFamily: 'Fredoka',
      fontWeight: FontWeight.w800,
    ),
  );
}

class _CampoTexto extends StatelessWidget {
  const _CampoTexto({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: TextField(
      controller: controller,
      onChanged: onChanged,
      textCapitalization: textCapitalization,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFFAAA6C5),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: const Color(0xFF41456F),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFF56587D)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFF56587D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFB4B0F0), width: 1.5),
        ),
      ),
    ),
  );
}

class _TarjetaAnimal extends StatelessWidget {
  const _TarjetaAnimal({
    required this.companero,
    required this.seleccionado,
    required this.onTap,
  });

  final Pet companero;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: seleccionado
              ? const Color(0xFF514C86)
              : const Color(0xFF393664),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: seleccionado
                ? const Color(0xFFD6D0FF)
                : const Color(0xFF4B4779),
            width: seleccionado ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (companero.imageAsset case final imageAsset?)
              Image(
                image: ExactAssetImage(imageAsset),
                width: 72,
                height: 66,
                fit: BoxFit.contain,
                semanticLabel: companero.name,
                errorBuilder: (context, error, stackTrace) => Text(
                  companero.emoji,
                  style: const TextStyle(fontSize: 36, height: 1),
                ),
              )
            else
              Text(
                companero.emoji,
                style: const TextStyle(fontSize: 36, height: 1),
              ),
            Text(
              companero.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                companero.description,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFB3AFCE),
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _TarjetaEtapa extends StatelessWidget {
  const _TarjetaEtapa({
    required this.etapa,
    required this.seleccionada,
    required this.onTap,
  });

  final SchoolStage etapa;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: seleccionada
              ? const Color(0xFF514C86)
              : const Color(0xFF303465),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: seleccionada
                ? const Color(0xFFD6D0FF)
                : const Color(0xFF4B4E7D),
            width: seleccionada ? 2 : 1,
          ),
        ),
        child: Text(
          etapa.label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            height: 1.25,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );
}
